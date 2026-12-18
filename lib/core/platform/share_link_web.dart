import 'dart:js_interop';

/// Result of asking the platform's share sheet.
enum NativeShareResult { shared, cancelled, unavailable }

@JS('navigator')
external _Navigator get _navigator;

extension type _Navigator._(JSObject _) implements JSObject {
  /// Undefined in browsers without the Web Share API.
  @JS('share')
  external JSFunction? get shareFunction;

  external JSPromise<JSAny?> share(_ShareData data);
}

@JS('matchMedia')
external _MediaQueryList _matchMedia(String query);

extension type _MediaQueryList._(JSObject _) implements JSObject {
  external bool get matches;
}

extension type _ShareData._(JSObject _) implements JSObject {
  external factory _ShareData({String title, String url});
}

/// Opens the browser's share sheet (`navigator.share`) when it exists and
/// the visitor is on a touch device (coarse pointer).
///
/// Desktop browsers copy the link instead: a share sheet is a phone pattern,
/// and on some desktops (headless or without share targets) the request
/// waits without ever showing anything, which would leave the visitor with
/// no feedback.
Future<NativeShareResult> nativeShare({required String url, required String title}) async {
  if (_navigator.shareFunction == null) return NativeShareResult.unavailable;
  if (!_matchMedia('(pointer: coarse)').matches) return NativeShareResult.unavailable;
  try {
    await _navigator.share(_ShareData(title: title, url: url)).toDart;
    return NativeShareResult.shared;
  } on Object catch (error) {
    // AbortError: the visitor closed the sheet. Anything else (not allowed,
    // no share target): the caller falls back to copying the link.
    return error.toString().contains('AbortError') ? NativeShareResult.cancelled : NativeShareResult.unavailable;
  }
}
