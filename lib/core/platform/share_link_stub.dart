/// Result of asking the platform's share sheet.
enum NativeShareResult { shared, cancelled, unavailable }

/// No system share sheet outside the browser: the caller copies the link.
Future<NativeShareResult> nativeShare({required String url, required String title}) async =>
    NativeShareResult.unavailable;
