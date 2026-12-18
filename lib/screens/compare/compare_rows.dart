import 'package:flutter/foundation.dart' show immutable;

import '../../core/utils/arabic_normalizer.dart';
import '../../localization/collection_labels.dart';
import '../../localization/generated/app_localizations.dart';
import '../../models/artifact.dart';
import '../../models/museum_collection.dart';

/// What one row of the comparison shows.
enum CompareRowKind { name, category, field }

/// One aligned row of the comparison: a label and, for each artifact, the
/// value exactly as recorded (rendered by the table).
@immutable
class CompareRow {
  const CompareRow({required this.id, required this.kind, required this.label, this.field, required this.differs});

  /// Stable name used in widget keys (`name`, `category`, `museum`, `description`...).
  final String id;
  final CompareRowKind kind;
  final String label;

  /// The catalogue field of a [CompareRowKind.field] row.
  final ArtifactField? field;

  /// Whether the artifacts' values differ (false with fewer than two artifacts).
  final bool differs;
}

/// The rows of the comparison, in the catalogue's order: name, proposed
/// category, every detail field of the PDF template and the description.
///
/// Values are compared only to decide what to highlight; they are never
/// rewritten. Two values are the same when they match after search
/// normalisation (diacritics, hamza forms and spacing ignored) or, for the
/// museum and city, when they refer to the same museum or city (the PDF
/// spells some of them in more than one way). A missing value differs from
/// any recorded one; all missing counts as the same.
abstract final class CompareRows {
  static List<CompareRow> of(List<Artifact> artifacts, MuseumCollection collection, AppLocalizations l10n) {
    bool differs(Object? Function(Artifact) key) =>
        artifacts.length > 1 && {for (final Artifact a in artifacts) key(a)}.length > 1;

    return [
      CompareRow(
        id: 'name',
        kind: CompareRowKind.name,
        label: l10n.fieldLabel(ArtifactField.name),
        field: ArtifactField.name,
        differs: differs((a) => _text(a, ArtifactField.name)),
      ),
      CompareRow(
        id: 'category',
        kind: CompareRowKind.category,
        label: l10n.srchFieldCategory,
        differs: differs((a) => collection.categoryById(a.categoryId)?.id),
      ),
      for (final ArtifactField field in [...ArtifactField.detailFields, ArtifactField.description])
        CompareRow(
          id: field.key,
          kind: CompareRowKind.field,
          label: l10n.fieldLabel(field),
          field: field,
          differs: differs(
            (a) => switch (field) {
              ArtifactField.museum => a.museumId ?? _text(a, field),
              ArtifactField.currentCity => a.cityId ?? _text(a, field),
              _ => _text(a, field),
            },
          ),
        ),
    ];
  }

  static String? _text(Artifact artifact, ArtifactField field) {
    final String? value = artifact.source[field];
    return value == null ? null : ArabicNormalizer.normalize(value);
  }
}
