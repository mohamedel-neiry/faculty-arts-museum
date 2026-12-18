import 'package:material_ui/material_ui.dart';

import '../../localization/generated/app_localizations.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/motion/entrance.dart';
import '../public/widgets/public_page.dart';
import 'widgets/settings_sections.dart';

/// The one visitor preferences page (spec Part 8.5), grouped logically:
/// experience mode, appearance (summary + the Appearance Studio), theme,
/// language, image presentation, text size, reading preferences and
/// accessibility; then the honest account note, application information
/// and the Phase 2 review tools. Every control changes the real, persisted
/// setting of this browser through [SettingsNotifier] (one preference per
/// setter, so no preference overwrites another). "Restore default
/// preferences" (after a confirmation) keeps the language.
///
/// The developer credit closes the page (and appears nowhere else).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final WindowClass window = WindowClass.of(context);
    const double gap = AppSpacing.lg;
    final double maxWidth = window.isWide ? AppBreakpoints.maxContentWidth : 760;

    const List<Widget> primary = [
      ExperienceSettingsSection(),
      AppearanceSettingsSection(),
      ThemeSettingsSection(),
      LanguageSettingsSection(),
      ImageSettingsSection(),
    ];
    const List<Widget> secondary = [
      TextSizeSettingsSection(),
      ReadingSettingsSection(),
      AccessibilitySettingsSection(),
      AccountSettingsSection(),
      AppInfoSettingsSection(),
      ReviewToolsSection(),
    ];

    Widget column(List<Widget> items, {int offset = 0}) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: gap),
          Entrance(index: offset + i + 1, child: items[i]),
        ],
      ],
    );

    final Widget body = window.isWide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 7, child: column(primary)),
              const SizedBox(width: AppSpacing.xl),
              Expanded(flex: 5, child: column(secondary, offset: primary.length)),
            ],
          )
        : column([...primary, ...secondary]);

    return PublicPage(
      spacing: AppSpacing.xxl,
      sections: [
        PageSection(
          maxWidth: maxWidth,
          child: Entrance(
            child: EditorialHeading(
              large: true,
              eyebrow: l10n.settingsEyebrow,
              title: l10n.pageSettings,
              lead: l10n.settingsLead,
              trailing: const RestoreDefaultsButton(),
            ),
          ),
        ),
        PageSection(maxWidth: maxWidth, child: body),
      ],
      // The credit closes the page: below everything, footer included.
      footerTrailing: const DeveloperCredit(),
    );
  }
}
