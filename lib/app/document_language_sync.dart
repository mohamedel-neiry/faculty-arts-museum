import 'package:material_ui/material_ui.dart';

import '../core/platform/document_language.dart';

/// Applies a language to the host document (see [applyDocumentLanguage]).
typedef DocumentLanguageSetter = void Function({required String languageCode, required bool rightToLeft});

/// Keeps the web page's `<html lang dir>` in step with the app's locale and
/// direction, so screen readers switch pronunciation when the visitor
/// switches language. Place it below [Localizations] (it is part of the
/// `MaterialApp.builder` in `MuseumApp`).
class DocumentLanguageSync extends StatefulWidget {
  const DocumentLanguageSync({super.key, required this.child, this.apply = applyDocumentLanguage});

  final Widget child;

  /// Replaced in tests to observe the calls.
  final DocumentLanguageSetter apply;

  @override
  State<DocumentLanguageSync> createState() => _DocumentLanguageSyncState();
}

class _DocumentLanguageSyncState extends State<DocumentLanguageSync> {
  String? _languageCode;
  bool? _rightToLeft;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final String languageCode = Localizations.localeOf(context).languageCode;
    final bool rightToLeft = Directionality.of(context) == TextDirection.rtl;
    if (languageCode == _languageCode && rightToLeft == _rightToLeft) return;
    _languageCode = languageCode;
    _rightToLeft = rightToLeft;
    widget.apply(languageCode: languageCode, rightToLeft: rightToLeft);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
