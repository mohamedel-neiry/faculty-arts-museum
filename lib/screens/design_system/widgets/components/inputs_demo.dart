import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../localization/generated/app_localizations.dart';
import '../../../../models/app_settings.dart';
import '../../../../providers/settings_provider.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/glass/glass_dropdown.dart';
import '../../../../widgets/glass/glass_search_field.dart';
import '../../../../widgets/glass/glass_segmented_control.dart';
import '../ds_page.dart';

/// Sort orders offered by the dropdown specimen.
enum DemoSortOrder { newest, oldest, alphabetical }

/// [GlassSearchField] with a live echo of what was typed, a
/// [GlassDropdown] that shows the chosen order, and a
/// [GlassSegmentedControl] that changes the real theme.
class InputsDemo extends StatefulWidget {
  const InputsDemo({super.key});

  @override
  State<InputsDemo> createState() => _InputsDemoState();
}

class _InputsDemoState extends State<InputsDemo> {
  String _query = '';
  DemoSortOrder _sort = DemoSortOrder.newest;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final String query = _query.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassSearchField(
          key: const ValueKey('demo-search'),
          hintText: l10n.searchHint,
          onChanged: (value) => setState(() => _query = value),
        ),
        if (query.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: AppSpacing.md, top: AppSpacing.sm),
            child: Semantics(
              liveRegion: true,
              child: Text(
                l10n.searchEcho(query),
                key: const ValueKey('demo-search-echo'),
                style: theme.textTheme.bodyMedium?.copyWith(color: MuseumColors.of(context).mutedText),
              ),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        GlassDropdown<DemoSortOrder>(
          key: const ValueKey('demo-sort'),
          label: l10n.sortLabel,
          value: _sort,
          onChanged: (value) => setState(() => _sort = value),
          items: [
            GlassDropdownItem(value: DemoSortOrder.newest, label: l10n.sortNewest),
            GlassDropdownItem(value: DemoSortOrder.oldest, label: l10n.sortOldest),
            GlassDropdownItem(value: DemoSortOrder.alphabetical, label: l10n.sortAlphabetical),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        DsLabel(l10n.themeLabel),
        const _ThemeSegments(),
      ],
    );
  }
}

/// The theme choice as a segmented control, bound to the real settings.
///
/// Built here rather than reusing `ThemeSegmentedControl`, whose fixed key
/// would then appear twice on wide screens (it is also in the app bar).
class _ThemeSegments extends ConsumerWidget {
  const _ThemeSegments();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AppThemePreference selected = ref.watch(settingsProvider.select((s) => s.themePreference));
    return GlassSegmentedControl<AppThemePreference>(
      key: const ValueKey('demo-theme-segments'),
      semanticLabel: l10n.themeLabel,
      selected: selected,
      onChanged: (value) => ref.read(settingsProvider.notifier).setThemePreference(value),
      segments: [
        GlassSegment(
          value: AppThemePreference.system,
          label: l10n.themeShortSystem,
          icon: Icons.brightness_auto_outlined,
        ),
        GlassSegment(value: AppThemePreference.light, label: l10n.themeShortLight, icon: Icons.light_mode_outlined),
        GlassSegment(value: AppThemePreference.dark, label: l10n.themeShortDark, icon: Icons.dark_mode_outlined),
        GlassSegment(
          value: AppThemePreference.midnight,
          label: l10n.themeShortMidnight,
          icon: Icons.nights_stay_outlined,
        ),
      ],
    );
  }
}
