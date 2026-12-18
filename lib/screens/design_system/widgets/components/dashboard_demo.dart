import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_theme.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../widgets/glass/glass_dashboard_card.dart';
import 'component_layout.dart';

/// The glass widgets of the design system: every public widget class whose
/// name starts with "Glass" in `lib/widgets/glass` and `lib/widgets/three_d`.
///
/// Painters, the 3D viewer controller and helpers without the prefix
/// (`FocusRing`) are not counted. A test compares this list with the source
/// files, so the dashboard figure below cannot drift from the code.
const List<String> designSystemGlassComponents = [
  'GlassAppBar',
  'GlassAudioPlayer',
  'GlassBottomSheet',
  'GlassButton',
  'GlassCard',
  'GlassChip',
  'GlassConfirmDialog',
  'GlassContainer',
  'GlassDashboardCard',
  'GlassDialog',
  'GlassDropdown',
  'GlassEmptyState',
  'GlassErrorState',
  'GlassIconButton',
  'GlassLoadingIndicator',
  'GlassNavigationBar',
  'GlassNavigationRail',
  'GlassPageList',
  'GlassScaffold',
  'GlassSearchField',
  'GlassSectionHeader',
  'GlassSegmentedControl',
  'GlassSettingsTile',
  'GlassSkeleton',
  'GlassSkeletonGroup',
  'GlassSuccessState',
  'GlassTextFormField',
];

/// Three [GlassDashboardCard]s whose figures are counted from this design
/// system itself — no invented statistics.
class DashboardDemo extends StatelessWidget {
  const DashboardDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return ComponentGrid(
      maxColumns: 3,
      minChildWidth: 170,
      children: [
        GlassDashboardCard(
          key: const ValueKey('metric-themes'),
          icon: Icons.palette_outlined,
          label: l10n.metricThemes,
          value: AppThemeVariant.values.length.toString(),
          caption: l10n.metricCaption,
        ),
        GlassDashboardCard(
          key: const ValueKey('metric-components'),
          icon: Icons.widgets_outlined,
          label: l10n.metricComponents,
          value: designSystemGlassComponents.length.toString(),
          caption: l10n.metricCaption,
        ),
        GlassDashboardCard(
          key: const ValueKey('metric-breakpoints'),
          icon: Icons.devices_outlined,
          label: l10n.metricBreakpoints,
          value: WindowClass.values.length.toString(),
          caption: l10n.metricCaption,
        ),
      ],
    );
  }
}
