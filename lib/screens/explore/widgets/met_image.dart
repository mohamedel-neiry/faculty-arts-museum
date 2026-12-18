import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/glass/glass_loading_indicator.dart';

/// A photograph from The Met's image server, or an honest placeholder when
/// the object has none or it fails to load.
///
/// images.metmuseum.org sends no CORS header, so on the web the picture is
/// drawn by an HTML `<img>` element ([WebHtmlElementStrategy.prefer]) instead
/// of being decoded by the canvas, which the browser would block.
class MetImage extends StatelessWidget {
  const MetImage({super.key, required this.url, this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const _NoImage();
    return Image.network(
      url,
      fit: fit,
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : const Center(child: GlassLoadingIndicator(size: 28)),
      errorBuilder: (context, error, stackTrace) => const _NoImage(),
    );
  }
}

class _NoImage extends StatelessWidget {
  const _NoImage();

  @override
  Widget build(BuildContext context) {
    final MuseumColors colors = MuseumColors.of(context);
    return Semantics(
      label: AppLocalizations.of(context).exploreNoImage,
      child: ColoredBox(
        color: colors.skeletonBase,
        child: Center(
          child: Icon(Icons.image_not_supported_outlined, color: colors.mutedText, size: AppSpacing.xl),
        ),
      ),
    );
  }
}
