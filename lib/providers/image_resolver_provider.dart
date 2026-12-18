import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Turns an artifact image source (a URL or a bundled asset path, as stored
/// in `ArtifactMedia.images`) into an [ImageProvider].
///
/// The collection has no photographs yet, so in the app this is only used
/// once real photographs are supplied. Tests override
/// [artifactImageResolverProvider] to inject in-memory images (e.g. to test
/// the gallery's zoom and navigation) without network or assets.
abstract class ArtifactImageResolver {
  const ArtifactImageResolver();

  ImageProvider resolve(String source);
}

/// Network URLs (`http`, `https`, `blob:`, `data:`) load from the network;
/// everything else is a bundled asset.
class DefaultArtifactImageResolver extends ArtifactImageResolver {
  const DefaultArtifactImageResolver();

  static bool isNetwork(String source) {
    final String lower = source.toLowerCase();
    return lower.startsWith('http://') ||
        lower.startsWith('https://') ||
        lower.startsWith('blob:') ||
        lower.startsWith('data:');
  }

  @override
  ImageProvider resolve(String source) => isNetwork(source) ? NetworkImage(source) : AssetImage(source);
}

/// Resolves every source from a map (tests). Unknown sources fail to load,
/// so the honest error state is shown.
class MapArtifactImageResolver extends ArtifactImageResolver {
  const MapArtifactImageResolver(this.images);

  final Map<String, ImageProvider> images;

  @override
  ImageProvider resolve(String source) => images[source] ?? AssetImage('missing/$source');
}

final artifactImageResolverProvider = Provider<ArtifactImageResolver>((ref) => const DefaultArtifactImageResolver());
