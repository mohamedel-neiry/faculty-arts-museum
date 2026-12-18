import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/bidi.dart';
import '../../../../localization/generated/app_localizations.dart';
import '../../../../theme/app_tokens.dart';
import '../../../../theme/app_typography.dart';
import '../../../../theme/museum_colors.dart';
import '../../../../widgets/common/section_card.dart';
import '../ds_page.dart';

/// Spacing scale, corner radii and breakpoints, read from the tokens in
/// `app_tokens.dart` (nothing here is a copy of their values).
class LayoutTokensBlock extends StatelessWidget {
  const LayoutTokensBlock({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return SectionCard(
      eyebrow: l10n.dsSpaceEyebrow,
      title: l10n.dsSpaceTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DsGrid(
            minChildWidth: 300,
            spacing: AppSpacing.xl,
            children: [_SpacingScale(), _RadiusScale()],
          ),
          Divider(height: AppSpacing.xxl, color: MuseumColors.of(context).hairline),
          const _Breakpoints(),
        ],
      ),
    );
  }
}

/// Name of a window class in the interface language.
String windowClassName(AppLocalizations l10n, WindowClass window) => switch (window) {
      WindowClass.mobile => l10n.windowMobile,
      WindowClass.tablet => l10n.windowTablet,
      WindowClass.laptop => l10n.windowLaptop,
      WindowClass.desktop => l10n.windowDesktop,
    };

class _SpacingScale extends StatelessWidget {
  const _SpacingScale();

  static const List<(String, double)> _tokens = [
    ('xxs', AppSpacing.xxs),
    ('xs', AppSpacing.xs),
    ('sm', AppSpacing.sm),
    ('smd', AppSpacing.smd),
    ('md', AppSpacing.md),
    ('lg', AppSpacing.lg),
    ('xl', AppSpacing.xl),
    ('xxl', AppSpacing.xxl),
    ('xxxl', AppSpacing.xxxl),
    ('section', AppSpacing.section),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors museum = MuseumColors.of(context);
    final TextStyle caption = theme.textTheme.labelMedium!.copyWith(color: museum.mutedText);
    final TextStyle value = AppTypography.tabular(theme.textTheme.labelMedium!);
    final Color bar = theme.colorScheme.onSurface.withValues(alpha: 0.72);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DsLabel(l10n.spacingScale),
        for (final (String name, double size) in _tokens)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(width: 60, child: Text(Bidi.isolateLtr(name), style: caption)),
                SizedBox(
                  width: 32,
                  child: Text('${size.round()}', style: value, textAlign: TextAlign.end),
                ),
                const SizedBox(width: AppSpacing.smd),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    // Drawn at true size: the bar is as long as the token.
                    child: Container(
                      width: size,
                      height: AppSpacing.sm,
                      decoration: BoxDecoration(color: bar, borderRadius: BorderRadius.circular(AppRadii.pill)),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _RadiusScale extends StatelessWidget {
  const _RadiusScale();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<(String, double, String)> tokens = [
      ('sm', AppRadii.sm, l10n.radiusUse8),
      ('smd', AppRadii.smd, l10n.radiusUse12),
      ('md', AppRadii.md, l10n.radiusUse16),
      ('lg', AppRadii.lg, l10n.radiusUse24),
      ('xl', AppRadii.xl, l10n.radiusUse32),
      ('pill', AppRadii.pill, l10n.radiusUseFull),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DsLabel(l10n.radiusScale),
        Wrap(
          spacing: AppSpacing.smd,
          runSpacing: AppSpacing.md,
          children: [
            for (final (String name, double radius, String use) in tokens)
              _RadiusSample(name: name, radius: radius, use: use),
          ],
        ),
      ],
    );
  }
}

class _RadiusSample extends StatelessWidget {
  const _RadiusSample({required this.name, required this.radius, required this.use});

  final String name;
  final double radius;
  final String use;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final MuseumColors museum = MuseumColors.of(context);
    final bool pill = radius >= AppRadii.pill;
    return SizedBox(
      width: 112,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: Text(
              Bidi.isolateLtr(pill ? name : '$name · ${radius.round()}'),
              style: AppTypography.tabular(AppTypography.withWeight(theme.textTheme.labelLarge!, FontWeight.w600)),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(use, style: theme.textTheme.bodySmall?.copyWith(color: museum.mutedText)),
        ],
      ),
    );
  }
}

class _Breakpoints extends StatelessWidget {
  const _Breakpoints();

  static const List<(WindowClass, double, IconData)> _classes = [
    (WindowClass.mobile, 0, Icons.smartphone_outlined),
    (WindowClass.tablet, AppBreakpoints.tablet, Icons.tablet_mac_outlined),
    (WindowClass.laptop, AppBreakpoints.laptop, Icons.laptop_outlined),
    (WindowClass.desktop, AppBreakpoints.desktop, Icons.desktop_windows_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final double width = MediaQuery.sizeOf(context).width;
    final WindowClass current = WindowClass.fromWidth(width);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        DsLabel(l10n.breakpointsTitle),
        Text(
          l10n.currentWindow(windowClassName(l10n, current), width.round()),
          key: const ValueKey('current-window'),
          style: AppTypography.tabular(AppTypography.withWeight(theme.textTheme.titleSmall!, FontWeight.w600)),
        ),
        const SizedBox(height: AppSpacing.md),
        _BreakpointRuler(width: width, current: current, starts: [for (final c in _classes) c.$2]),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          spacing: AppSpacing.smd,
          runSpacing: AppSpacing.smd,
          children: [
            for (final (WindowClass window, double start, IconData icon) in _classes)
              _BreakpointTile(
                key: ValueKey('breakpoint-${window.name}'),
                name: windowClassName(l10n, window),
                from: start.round(),
                icon: icon,
                current: window == current,
              ),
          ],
        ),
      ],
    );
  }
}

/// A proportional ruler of the four ranges with a marker at the current
/// window width. Decorative: the same facts are given as text.
class _BreakpointRuler extends StatelessWidget {
  const _BreakpointRuler({required this.width, required this.current, required this.starts});

  final double width;
  final WindowClass current;

  /// Start width of each window class, in [WindowClass] order.
  final List<double> starts;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double scale = math.max(1920, width);
    final List<double> bounds = [...starts, scale];

    return ExcludeSemantics(
      child: SizedBox(
        height: 20,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double total = constraints.maxWidth;
            final double marker = (width / scale * total).clamp(0.0, math.max(0.0, total - 2));
            return Stack(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    children: [
                      for (int i = 0; i < starts.length; i++)
                        Expanded(
                          flex: math.max(1, (bounds[i + 1] - bounds[i]).round()),
                          child: Container(
                            height: 6,
                            margin: const EdgeInsets.symmetric(horizontal: 1),
                            decoration: BoxDecoration(
                              color: WindowClass.values[i] == current
                                  ? scheme.primary
                                  : scheme.onSurface.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(AppRadii.pill),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  start: marker,
                  top: 0,
                  bottom: 0,
                  child: SizedBox(width: 2, child: ColoredBox(color: scheme.onSurface)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BreakpointTile extends StatelessWidget {
  const _BreakpointTile({
    super.key,
    required this.name,
    required this.from,
    required this.icon,
    required this.current,
  });

  final String name;
  final int from;
  final IconData icon;
  final bool current;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final MuseumColors museum = MuseumColors.of(context);
    return Semantics(
      container: true,
      selected: current,
      child: Container(
        constraints: const BoxConstraints(minWidth: 136),
        padding: const EdgeInsets.all(AppSpacing.smd),
        decoration: BoxDecoration(
          color: current ? scheme.primary.withValues(alpha: 0.08) : null,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(color: current ? scheme.primary : scheme.outlineVariant, width: current ? 1.5 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: current ? scheme.primary : museum.mutedText),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(name, style: AppTypography.withWeight(theme.textTheme.titleSmall!, FontWeight.w600)),
                ),
              ],
            ),
            Text(
              l10n.breakpointFrom(from),
              style: AppTypography.tabular(theme.textTheme.labelMedium!.copyWith(color: museum.mutedText)),
            ),
            if (current)
              Text(
                l10n.windowCurrent,
                style: AppTypography.withWeight(theme.textTheme.labelMedium!, FontWeight.w600).copyWith(
                  color: scheme.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
