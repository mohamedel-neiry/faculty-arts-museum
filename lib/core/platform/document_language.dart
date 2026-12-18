/// Keeps the web page's `<html lang dir>` in step with the app's language,
/// so screen readers pronounce the page in the right language and the
/// browser knows its direction.
///
/// On the web this sets `document.documentElement.lang` and `.dir`; on every
/// other platform (and in VM tests) it does nothing.
library;

export 'document_language_stub.dart' if (dart.library.js_interop) 'document_language_web.dart';
