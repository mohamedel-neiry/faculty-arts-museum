import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../routing/app_routes.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/common/content_scaffold.dart';
import '../../widgets/common/runtime_mode_banner.dart';
import '../../widgets/common/section_card.dart';
import '../../widgets/glass/glass_button.dart';
import '../../widgets/glass/glass_icon_button.dart';
import '../../widgets/glass/glass_section_header.dart';
import '../../widgets/motion/entrance.dart';
import '../../widgets/settings/display_options.dart';
import 'widgets/planned_pages_card.dart';
import 'widgets/rendering_samples_card.dart';
import 'widgets/settings_card.dart';

/// Temporary development start screen (Phases 1 and 2). It verifies the
/// foundation (routing, Riverpod, themes, localisation, RTL/LTR) and links to
/// the Phase 2 review tools. The real Home page replaces it in Phase 3.
class FoundationScreen extends ConsumerWidget {
  const FoundationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<Widget> sections = [
      GlassSectionHeader(
        eyebrow: l10n.institutionName,
        title: l10n.foundationHeadline,
        subtitle: l10n.foundationIntro,
        large: true,
      ),
      const RuntimeModeBanner(),
      SectionCard(
        title: l10n.reviewToolsTitle,
        subtitle: l10n.reviewToolsBody,
        child: Wrap(
          spacing: AppSpacing.smd,
          runSpacing: AppSpacing.smd,
          children: [
            GlassButton(
              key: const ValueKey('open-design-system'),
              label: l10n.openDesignSystem,
              icon: Icons.palette_outlined,
              onPressed: () => context.goNamed(AppRoute.designSystem.name),
            ),
            GlassButton(
              key: const ValueKey('replay-introduction'),
              label: l10n.replayIntroduction,
              icon: Icons.replay,
              variant: GlassButtonVariant.secondary,
              onPressed: () => context.goNamed(AppRoute.onboarding.name),
            ),
          ],
        ),
      ),
      const SettingsCard(),
      const RenderingSamplesCard(),
      const PlannedPagesCard(),
    ];
    return ContentScaffold(
      title: l10n.appTitle,
      actions: [
        const LanguageSwitchButton(),
        const SizedBox(width: AppSpacing.sm),
        GlassIconButton(
          icon: Icons.tune,
          tooltip: l10n.displayOptions,
          onPressed: () => showDisplayOptionsSheet(context),
        ),
      ],
      children: [
        for (int i = 0; i < sections.length; i++) Entrance(index: i, child: sections[i]),
      ],
    );
  }
}
