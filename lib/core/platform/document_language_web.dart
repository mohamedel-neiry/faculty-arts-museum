import 'dart:js_interop';

@JS('document.documentElement')
external _HtmlElement? get _documentElement;

/// The two attributes of the root `<html>` element the app updates.
extension type _HtmlElement._(JSObject _) implements JSObject {
  external set lang(String value);
  external set dir(String value);
}

/// Sets `<html lang dir>` (e.g. `lang="ar" dir="rtl"`). The startup script in
/// web/index.html sets the saved language before Flutter starts; this keeps it
/// right when the visitor switches language afterwards.
void applyDocumentLanguage({required String languageCode, required bool rightToLeft}) {
  final _HtmlElement? root = _documentElement;
  if (root == null) return;
  root
    ..lang = languageCode
    ..dir = rightToLeft ? 'rtl' : 'ltr';
}
