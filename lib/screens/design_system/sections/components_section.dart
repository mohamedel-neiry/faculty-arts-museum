import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/glass_theme.dart';
import '../../../theme/museum_colors.dart';
import '../../../widgets/common/section_card.dart';
import '../../../widgets/glass/glass_container.dart';
import '../widgets/components/buttons_demo.dart';
import '../widgets/components/cards_demo.dart';
import '../widgets/components/component_layout.dart';
import '../widgets/components/dashboard_demo.dart';
import '../widgets/components/demo_badge.dart';
import '../widgets/components/form_demo.dart';
import '../widgets/components/header_demo.dart';
import '../widgets/components/inputs_demo.dart';
import '../widgets/components/navigation_demo.dart';
import '../widgets/components/overlays_demo.dart';
import '../widgets/components/settings_tiles_demo.dart';
import '../widgets/components/states_demo.dart';
import '../widgets/ds_page.dart';

/// "02 Components": every glass component of the design system as a live
/// specimen. Nothing here is a picture: each control works with mouse,
/// touch and keyboard, and the settings specimens change the real settings.
///
/// Each block's eyebrow names the component classes it shows, so a
/// reviewer can find them in `lib/widgets/glass`.
class ComponentsSection extends StatefulWidget {
  const ComponentsSection({super.key});

  @override
  State<ComponentsSection> createState() => _ComponentsSectionState();
}

class _ComponentsSectionState extends State<ComponentsSection> {
  // Turning "reduce transparency" on or off changes the widget tree inside
  // every top-level glass surface (its blur layer comes and goes), which
  // would rebuild the specimens from scratch and lose what the visitor
  // typed or chose. Global keys let each specimen keep its state when that
  // happens, e.g. the confirmation that has just reset the setting.
  final GlobalKey _buttons = GlobalKey(debugLabel: 'ButtonsDemo');
  final GlobalKey _inputs = GlobalKey(debugLabel: 'InputsDemo');
  final GlobalKey _dashboard = GlobalKey(debugLabel: 'DashboardDemo');
  final GlobalKey _cards = GlobalKey(debugLabel: 'CardsDemo');
  final GlobalKey _navigation = GlobalKey(debugLabel: 'NavigationDemo');
  final GlobalKey _form = GlobalKey(debugLabel: 'FormDemo');
  final GlobalKey _settings = GlobalKey(debugLabel: 'SettingsTilesDemo');
  final GlobalKey _overlays = GlobalKey(debugLabel: 'OverlaysDemo');
  final GlobalKey _header = GlobalKey(debugLabel: 'HeaderDemo');
  final GlobalKey _states = GlobalKey(debugLabel: 'StatesDemo');

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return DsPage(
      index: '02',
      eyebrow: l10n.dsComponentsEyebrow,
      title: l10n.dsComponentsTitle,
      intro: l10n.dsComponentsIntro,
      children: [
        const _DemoNotice(),
        ComponentColumns(
          start: SectionCard(
            key: const ValueKey('components-buttons'),
            eyebrow: 'GlassButton · GlassIconButton',
            title: l10n.compButtons,
            trailing: const _DemoTrailing(Icons.smart_button_outlined),
            child: ButtonsDemo(key: _buttons),
          ),
          end: SectionCard(
            key: const ValueKey('components-inputs'),
            eyebrow: 'GlassSearchField · GlassDropdown · GlassSegmentedControl',
            title: l10n.compInputs,
            trailing: const _DemoTrailing(Icons.manage_search),
            child: InputsDemo(key: _inputs),
          ),
        ),
        SectionCard(
          key: const ValueKey('components-dashboard'),
          eyebrow: 'GlassDashboardCard',
          title: l10n.compDashboard,
          trailing: const _DemoTrailing(Icons.space_dashboard_outlined),
          child: DashboardDemo(key: _dashboard),
        ),
        ComponentColumns(
          start: SectionCard(
            key: const ValueKey('components-cards'),
            eyebrow: 'GlassCard',
            title: l10n.compCards,
            trailing: const _DemoTrailing(Icons.crop_square),
            child: CardsDemo(key: _cards),
          ),
          end: SectionCard(
            key: const ValueKey('components-navigation'),
            eyebrow: 'GlassNavigationBar',
            title: l10n.compNavigation,
            subtitle: l10n.navigationNote,
            trailing: const _DemoTrailing(Icons.explore_outlined),
            child: NavigationDemo(key: _navigation),
          ),
        ),
        ComponentColumns(
          start: SectionCard(
            key: const ValueKey('components-form'),
            eyebrow: 'GlassTextFormField · GlassDropdown',
            title: l10n.compForm,
            subtitle: l10n.formDemoNote,
            trailing: const _DemoTrailing(Icons.edit_note),
            child: FormDemo(key: _form),
          ),
          end: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionCard(
                key: const ValueKey('components-settings'),
                eyebrow: 'GlassSettingsTile',
                title: l10n.compSettings,
                subtitle: l10n.settingsTilesNote,
                trailing: const _BlockIcon(Icons.tune),
                child: SettingsTilesDemo(key: _settings),
              ),
              const SizedBox(height: AppSpacing.xl),
              SectionCard(
                key: const ValueKey('components-overlays'),
                eyebrow: 'GlassDialog · GlassConfirmDialog · GlassBottomSheet',
                title: l10n.compOverlays,
                trailing: const _DemoTrailing(Icons.layers_outlined),
                child: OverlaysDemo(key: _overlays),
              ),
            ],
          ),
        ),
        SectionCard(
          key: const ValueKey('components-headers'),
          eyebrow: 'GlassSectionHeader',
          title: l10n.compHeaders,
          trailing: const _DemoTrailing(Icons.title),
          child: HeaderDemo(key: _header),
        ),
        SectionCard(
          key: const ValueKey('components-states'),
          eyebrow: 'GlassLoadingIndicator · GlassSkeleton · GlassEmptyState · GlassErrorState · GlassSuccessState',
          title: l10n.compStates,
          trailing: const _DemoTrailing(Icons.notifications_none),
          child: StatesDemo(key: _states),
        ),
      ],
    );
  }
}

/// The end of the title of a block whose controls only demonstrate
/// behaviour: a quiet "Demo" badge before the block icon. The settings block
/// changes real settings, so it shows the icon alone.
class _DemoTrailing extends StatelessWidget {
  const _DemoTrailing(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const DemoBadge(),
        const SizedBox(width: AppSpacing.sm),
        _BlockIcon(icon),
      ],
    );
  }
}

/// A quiet, decorative icon on the end side of a block's title.
class _BlockIcon extends StatelessWidget {
  const _BlockIcon(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(child: Icon(icon, size: 22, color: MuseumColors.of(context).mutedText));
  }
}

/// States plainly that the specimens on this page only demonstrate
/// behaviour, so no sample button is mistaken for a working feature.
class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      key: const ValueKey('components-demo-notice'),
      level: GlassLevel.subtle,
      showShadow: false,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: Icon(Icons.info_outline, size: 20, color: MuseumColors.of(context).accentGold),
          ),
          const SizedBox(width: AppSpacing.smd),
          Expanded(
            child: Text(
              AppLocalizations.of(context).componentsDemoNotice,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
