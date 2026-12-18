import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/audio_playback.dart';
import '../../core/platform/share_link.dart';

/// Plays audio-guide recordings (the browser's audio element). Tests
/// override it with a fake.
final audioPlaybackServiceProvider = Provider<AudioPlaybackService>((ref) => PlatformAudioPlaybackService());

/// Shares or copies permanent links. Tests override it with a fake.
final shareLinkServiceProvider = Provider<ShareLinkService>((ref) => const PlatformShareLinkService());

/// The site's origin (`https://example.org`), from the page address.
/// Empty outside a browser, where the address has no web origin.
final siteOriginProvider = Provider<String>((ref) {
  final Uri base = Uri.base;
  return base.scheme == 'http' || base.scheme == 'https' ? base.origin : '';
});

/// The permanent address of an artifact page (the QR code target).
final artifactPermanentUrlProvider = Provider.family<String, String>(
  (ref, id) => '${ref.watch(siteOriginProvider)}/artifacts/$id',
);
