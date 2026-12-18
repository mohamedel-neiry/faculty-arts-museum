import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../routing/app_routes.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/glass/glass_button.dart';
import '../../../widgets/glass/glass_container.dart';
import 'home_ornaments.dart';

/// Closing call to action: an arched vitrine panel inviting the visitor
/// into the collection or the categories.
class HomeClosing extends StatelessWidget {
  const HomeClosing({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors colors = MuseumColors.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool mobile = WindowClass.of(context).isMobile;

    final List<Widget> buttons = [
      GlassButton(
        key: const ValueKey('home-closing-explore'),
        label: l10n.exploreCollection,
        trailingIcon: Icons.arrow_forward,
        large: true,
        expand: mobile,
        onPressed: () => context.goNamed(AppRoute.collection.name),
      ),
      GlassButton(
        key: const ValueKey('home-closing-categories'),
        label: l10n.pageCategories,
        icon: Icons.category_outlined,
        variant: GlassButtonVariant.secondary,
        large: true,
        expand: mobile,
        onPressed: () => context.goNamed(AppRoute.categories.name),
      ),
    ];

    return GlassContainer(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadii.xl * 4),
        bottom: Radius.circular(AppRadii.xl),
      ),
      padding: EdgeInsets.fromLTRB(
        mobile ? AppSpacing.lg : AppSpacing.xxl,
        mobile ? AppSpacing.xxl : AppSpacing.xxxl,
        mobile ? AppSpacing.lg : AppSpacing.xxl,
        mobile ? AppSpacing.xl : AppSpacing.xxl,
      ),
      child: Column(
        children: [
          ArchOutline(width: 40, height: 56, color: colors.accentGold.withValues(alpha: 0.5), steps: 2),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.homeClosingEyebrow, textAlign: TextAlign.center, style: AppTypography.eyebrow(context)),
          const SizedBox(height: AppSpacing.smd),
          Semantics(
            header: true,
            child: Text(
              l10n.homeClosingTitle,
              textAlign: TextAlign.center,
              style: mobile ? theme.textTheme.headlineMedium : theme.textTheme.displaySmall,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              l10n.homeClosingBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(color: colors.mutedText),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (mobile)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                buttons[0],
                const SizedBox(height: AppSpacing.smd),
                buttons[1],
              ],
            )
          else
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.smd,
              children: buttons,
            ),
        ],
      ),
    );
  }
}
