// Merges localisation fragments into the ARB files.
//
// Usage (from the project root):
//   dart tool/merge_l10n.dart && flutter gen-l10n
//
// Each fragment in lib/localization/fragments/*.json maps a message key to
//   {"en": "...", "ar": "...", "description": "...", "placeholders": {...}}
// The tool inserts or replaces those keys in app_en.arb (with @metadata) and
// app_ar.arb. Running it again gives the same result (idempotent), so pages
// can keep their strings in their own fragment without editing the shared
// ARB files by hand.
import 'dart:convert';
import 'dart:io';

void main() {
  final Directory fragments = Directory('lib/localization/fragments');
  final File enFile = File('lib/localization/arb/app_en.arb');
  final File arFile = File('lib/localization/arb/app_ar.arb');
  final Map<String, dynamic> en = jsonDecode(enFile.readAsStringSync()) as Map<String, dynamic>;
  final Map<String, dynamic> ar = jsonDecode(arFile.readAsStringSync()) as Map<String, dynamic>;

  final List<File> files = fragments.existsSync()
      ? (fragments.listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()
        ..sort((a, b) => a.path.compareTo(b.path)))
      : <File>[];

  final Map<String, String> owner = {};
  int count = 0;
  for (final File file in files) {
    final Map<String, dynamic> entries = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    for (final MapEntry<String, dynamic> entry in entries.entries) {
      final String key = entry.key;
      if (owner.containsKey(key)) {
        stderr.writeln('Duplicate key "$key" in ${file.path} (already in ${owner[key]})');
        exitCode = 1;
        continue;
      }
      owner[key] = file.path;
      final Map<String, dynamic> value = entry.value as Map<String, dynamic>;
      final Object? enText = value['en'];
      final Object? arText = value['ar'];
      if (enText is! String || arText is! String) {
        stderr.writeln('Key "$key" in ${file.path} needs both "en" and "ar" strings');
        exitCode = 1;
        continue;
      }
      en[key] = enText;
      en['@$key'] = {
        'description': value['description'] ?? 'Phase 3 public site.',
        if (value['placeholders'] != null) 'placeholders': value['placeholders'],
      };
      ar[key] = arText;
      count++;
    }
  }

  const JsonEncoder encoder = JsonEncoder.withIndent('  ');
  _writeAtomically(enFile, '${encoder.convert(en)}\n');
  _writeAtomically(arFile, '${encoder.convert(ar)}\n');
  stdout.writeln('Merged $count keys from ${files.length} fragment(s).');
}

void _writeAtomically(File target, String content) {
  final File temp = File('${target.path}.tmp');
  temp.writeAsStringSync(content);
  temp.renameSync(target.path);
}
