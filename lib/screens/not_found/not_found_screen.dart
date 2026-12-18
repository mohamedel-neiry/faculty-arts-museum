import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/bidi.dart';
import '../../localization/generated/app_localizations.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_tokens.dart';
import '../../theme/app_typography.dart';
import '../../theme/glass_theme.dart';
import '../../theme/museum_colors.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_card.dart';
import '../../widgets/glass/glass_container.dart';
import '../../widgets/glass/glass_scaffold.dart';
import '../../widgets/motion/entrance.dart';
import '../about/widgets/editorial_widgets.dart';

/// Shown for unknown addresses and invalid artifact IDs.
///
/// A single liquid-glass panel, centred in the window: an empty arched
/// niche (decorative, never an object), the title, the address that was not
/// found (isolated so its slashes keep their order in Arabic) and three ways
/// back into the museum: the start page, the collection and search.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return GlassScaffold(
      title: Text(l10n.notFoundTitle),
      body: Builder(
        builder: (context) {
          final EdgeInsets safe = MediaQuery.paddingOf(context);
          final double horizontal = AppSpacing.pagePadding(WindowClass.of(context));
          return LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                horizontal,
                safe.top + AppSpacing.lg,
                horizontal,
                safe.bottom + AppSpacing.xl,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - safe.vertical - AppSpacing.lg - AppSpacing.xl).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Entrance(child: _NotFoundPanel(path: path)),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _NotFoundPanel extends StatelessWidget {
  const _NotFoundPanel({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final bool mobile = WindowClass.of(context).isMobile;

    return GlassCard(
      key: const ValueKey('not-found-panel'),
      padding: EdgeInsets.symmetric(
        vertical: mobile ? AppSpacing.xl : AppSpacing.xxl,
        horizontal: mobile ? AppSpacing.lg : AppSpacing.xxl,
      ),
      child: Semantics(
        container: true,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: mobile ? 120 : 150),
              child: ArchedNiche(
                child: GlassContainer(
                  material: GlassMaterial.crystal,
                  borderRadius: BorderRadius.circular(AppRadii.pill),
                  showShadow: false,
                  blurBackdrop: false,
                  child: SizedBox.square(
                    dimension: mobile ? 48 : 56,
                    child: Icon(Icons.search_off_outlined, size: mobile ? 22 : 26, color: colors.accentGold),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(l10n.glassNotFoundEyebrow, style: AppTypography.eyebrow(context), textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              header: true,
              child: Text(
                l10n.notFoundTitle,
                textAlign: TextAlign.center,
                style: mobile ? theme.textTheme.headlineSmall : theme.textTheme.headlineMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.smd),
            Text(
              // Isolate the path so its slashes keep their order inside Arabic text.
              l10n.notFoundBody(Bidi.isolateLtr(path)),
              key: const ValueKey('not-found-path'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.glassNotFoundLead,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: colors.mutedText),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                GlassButton(
                  key: const ValueKey('not-found-home'),
                  label: l10n.backToStart,
                  icon: Icons.home_outlined,
                  onPressed: () => context.goNamed(AppRoute.home.name),
                ),
                GlassButton(
                  key: const ValueKey('not-found-collection'),
                  label: l10n.exploreCollection,
                  icon: Icons.grid_view_rounded,
                  variant: GlassButtonVariant.secondary,
                  onPressed: () => context.goNamed(AppRoute.collection.name),
                ),
                GlassButton(
                  key: const ValueKey('not-found-search'),
                  label: l10n.glassNotFoundSearch,
                  icon: Icons.search,
                  variant: GlassButtonVariant.quiet,
                  onPressed: () => context.goNamed(AppRoute.search.name),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
