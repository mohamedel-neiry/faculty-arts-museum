/// Sharing a page's permanent link.
///
/// On the web, touch devices use the browser's share sheet when it exists
/// (`navigator.share`); desktops, and any device where the sheet fails, copy
/// the link to the clipboard. On other platforms the link is copied.
library;

import 'dart:async';

import 'package:flutter/services.dart';

import 'share_link_stub.dart' if (dart.library.js_interop) 'share_link_web.dart';

/// What happened when a link was shared.
enum ShareOutcome {
  /// Handed to the system share sheet.
  shared,

  /// Copied to the clipboard.
  copied,

  /// The visitor closed the share sheet.
  cancelled,

  /// Neither sharing nor copying worked.
  failed,
}

/// Shares links. Tests replace it with a fake.
abstract class ShareLinkService {
  const ShareLinkService();

  Future<ShareOutcome> share({required String url, required String title});
}

class PlatformShareLinkService extends ShareLinkService {
  const PlatformShareLinkService();

  /// How long copying may take before it is reported as failed.
  static const Duration clipboardTimeout = Duration(seconds: 4);

  @override
  Future<ShareOutcome> share({required String url, required String title}) async {
    final NativeShareResult result = await nativeShare(url: url, title: title);
    switch (result) {
      case NativeShareResult.shared:
        return ShareOutcome.shared;
      case NativeShareResult.cancelled:
        return ShareOutcome.cancelled;
      case NativeShareResult.unavailable:
        break;
    }
    try {
      // A clipboard request that never settles (a pending permission prompt)
      // still ends with visible feedback.
      await Clipboard.setData(ClipboardData(text: url)).timeout(clipboardTimeout);
      return ShareOutcome.copied;
    } on Object {
      return ShareOutcome.failed;
    }
  }
}
