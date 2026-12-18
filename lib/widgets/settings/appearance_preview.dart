import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/collection_labels.dart';
import '../../localization/generated/app_localizations.dart';
import '../../localization/preference_labels.dart';
import '../../localization/route_labels.dart';
import '../../models/app_settings.dart';
import '../../models/museum_collection.dart';
import '../../providers/collection_providers.dart';
import '../../providers/settings_provider.dart';
import '../../routing/app_routes.dart';
import '../../screens/collection/widgets/choice_pill.dart';
import '../../theme/app_motion.dart';
import '../../theme/app_theme.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../brand/museum_backdrop.dart';
import '../collection/artifact_card.dart';
import '../glass/glass_button.dart';
import '../glass/glass_container.dart';
import '../glass/glass_navigation.dart';
import '../glass/glass_search_field.dart';

/// The theme request of a live preview: [appearance] in [variant], with the
/// visitor's real language, reduce-transparency and text-size settings (so
/// the preview matches what Apply will show).
AppThemeRequest previewThemeRequest(AppSettings settings, AppearanceSettings appearance, AppThemeVariant variant) {
  return AppThemeRequest(
    variant: variant,
    language: settings.language,
    appearance: appearance,
    reduceTransparency: settings.reduceTransparency,
    textSize: settings.textSize,
  );
}

/// The live appearance preview (spec Part 4.5): REAL museum components (a
/// glass search field, an [ArtifactCard] of the first catalogue artifact
/// with its honest placeholder niche, a crystal text panel, [GlassButton]s,
/// [ChoicePill] chips and a [GlassNavigationBar]) on the real
/// [MuseumBackdrop], all under a theme built by [AppTheme.build] from the
/// draft [appearance]. Nothing in the app changes until the draft is applied.
///
/// It is a picture of the components, not a second app: pointer, focus and
/// semantics are excluded (screen readers hear one label naming the style
/// and colour direction). Painting is isolated in a [RepaintBoundary].
class AppearancePreview extends ConsumerWidget {
  const AppearancePreview({super.key, required this.appearance, required this.variant});

  final AppearanceSettings appearance;
  final AppThemeVariant variant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppSettings settings = ref.watch(settingsProvider);
    final ThemeData theme = AppTheme.build(previewThemeRequest(settings, appearance, variant));
    final BorderRadius radius = BorderRadius.circular(AppRadii.lg);
    return Semantics(
      key: const ValueKey('appearance-preview'),
      container: true,
      image: true,
      label: l10n.apStudioPreviewSemantics(
        l10n.appearanceStyleName(appearance.style),
        l10n.colorDirectionName(appearance.direction),
      ),
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: ExcludeFocus(
            child: RepaintBoundary(
              child: ClipRRect(
                borderRadius: radius,
                child: AnimatedTheme(
                  key: const ValueKey('appearance-preview-theme'),
                  data: theme,
                  duration: AppMotion.reduced(context) ? Duration.zero : AppMotion.medium,
                  curve: AppMotion.standard,
                  child: const _PreviewCanvas(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewCanvas extends ConsumerWidget {
  const _PreviewCanvas();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final MuseumCollection? collection = ref.watch(collectionProvider).value;
    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          const Positioned.fill(child: MuseumBackdrop()),
          BackdropGroup(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlassSearchField(hintText: l10n.collectionSearchHint),
                  const SizedBox(height: AppSpacing.smd),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final bool row = constraints.maxWidth >= 400;
                      final Widget card = _PreviewCard(collection: collection, aspectRatio: row ? 4 / 5 : 16 / 10);
                      final Widget side = Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const _SamplePanel(),
                          const SizedBox(height: AppSpacing.smd),
                          _SampleButtons(stacked: row || constraints.maxWidth < 440),
                        ],
                      );
                      if (!row) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            card,
                            const SizedBox(height: AppSpacing.smd),
                            side,
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 5, child: card),
                          const SizedBox(width: AppSpacing.smd),
                          Expanded(flex: 6, child: side),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.smd),
                  _SampleChips(collection: collection),
                  const SizedBox(height: AppSpacing.xs),
                  MediaQuery.removePadding(
                    context: context,
                    removeBottom: true,
                    removeLeft: true,
                    removeRight: true,
                    child: GlassNavigationBar(
                      destinations: [
                        GlassNavigationDestination(
                          icon: Icons.home_outlined,
                          selectedIcon: Icons.home,
                          label: l10n.navHomePublic,
                        ),
                        GlassNavigationDestination(
                          icon: Icons.museum_outlined,
                          selectedIcon: Icons.museum,
                          label: l10n.pageTitle(AppRoute.collection),
                        ),
                        GlassNavigationDestination(
                          icon: Icons.favorite_border,
                          selectedIcon: Icons.favorite,
                          label: l10n.pageTitle(AppRoute.favorites),
                        ),
                      ],
                      selectedIndex: 0,
                      onDestinationSelected: (_) {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A real [ArtifactCard] of the first catalogue artifact (its image area is
/// the labelled placeholder niche: no photographs exist). While the
/// catalogue loads, a plain glass block of the same shape stands in.
class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.collection, required this.aspectRatio});

  final MuseumCollection? collection;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) {
    final MuseumCollection? data = collection;
    if (data == null || data.artifacts.isEmpty) {
      return AspectRatio(
        aspectRatio: aspectRatio,
        child: GlassContainer(
          material: GlassMaterial.crystal,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          child: const SizedBox.expand(),
        ),
      );
    }
    return ArtifactCard(
      key: const ValueKey('appearance-preview-card'),
      artifact: data.artifacts.first,
      collection: data,
      imageAspectRatio: aspectRatio,
    );
  }
}

/// Heading, body and muted text on crystal glass: the readability sample.
class _SamplePanel extends StatelessWidget {
  const _SamplePanel();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    return GlassContainer(
      key: const ValueKey('appearance-preview-sample'),
      material: GlassMaterial.crystal,
      borderRadius: BorderRadius.circular(AppRadii.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(width: 20, height: 1, color: colors.accentGold),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  l10n.apStudioPreviewTitle,
                  key: const ValueKey('appearance-preview-eyebrow'),
                  style: AppTypography.eyebrow(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.apStudioSampleTitle,
            key: const ValueKey('appearance-preview-title'),
            style: AppTypography.withWeight(theme.textTheme.titleMedium!, FontWeight.w600),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.apStudioSampleBody,
            key: const ValueKey('appearance-preview-body'),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.apStudioSampleMuted,
            key: const ValueKey('appearance-preview-muted'),
            style: theme.textTheme.bodySmall?.copyWith(color: colors.mutedText),
          ),
        ],
      ),
    );
  }
}

class _SampleButtons extends StatelessWidget {
  const _SampleButtons({required this.stacked});

  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final Widget primary = GlassButton(
      key: const ValueKey('appearance-preview-primary'),
      label: l10n.apStudioSamplePrimary,
      icon: Icons.arrow_outward,
      expand: true,
      onPressed: () {},
    );
    final Widget secondary = GlassButton(
      label: l10n.apStudioSampleSecondary,
      icon: Icons.favorite_border,
      variant: GlassButtonVariant.secondary,
      expand: true,
      onPressed: () {},
    );
    if (stacked) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          primary,
          const SizedBox(height: AppSpacing.sm),
          secondary,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: primary),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: secondary),
      ],
    );
  }
}

/// A selected "All" chip and the first two real category names.
class _SampleChips extends StatelessWidget {
  const _SampleChips({required this.collection});

  final MuseumCollection? collection;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<MuseumCategory> categories = collection?.categories.take(2).toList() ?? const [];
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        ChoicePill(label: l10n.apStudioSampleChipAll, selected: true, onTap: () {}),
        for (final MuseumCategory category in categories) ChoicePill(label: l10n.categoryName(category), onTap: () {}),
      ],
    );
  }
}
