import 'package:material_ui/material_ui.dart';

import '../../../localization/generated/app_localizations.dart';
import '../../../theme/app_tokens.dart';
import '../../../theme/app_typography.dart';
import '../../../theme/museum_colors.dart';
import 'onboarding_step.dart';

/// Eyebrow index ("01 / 03" and a hairline), title and body of one step.
///
/// The index is hidden from assistive technology: the page indicator
/// already announces "Step 1 of 3".
class OnboardingStepText extends StatelessWidget {
  const OnboardingStepText({super.key, required this.step, required this.windowClass});

  final OnboardingStep step;
  final WindowClass windowClass;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final MuseumColors museum = MuseumColors.of(context);
    final bool wide = windowClass.isWide;
    final TextStyle? titleStyle = switch (windowClass) {
      WindowClass.mobile => theme.textTheme.headlineMedium,
      WindowClass.tablet || WindowClass.laptop => theme.textTheme.displaySmall,
      WindowClass.desktop => theme.textTheme.displayMedium,
    };
    final Widget hairline = SizedBox(height: 1, child: ColoredBox(color: museum.hairline));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Row(
            children: [
              // Left to right in both languages ("01 / 03"); in a right-to-left
              // paragraph the bidi algorithm would show "03 / 01".
              Text(
                step.indexLabel,
                textDirection: TextDirection.ltr,
                style: AppTypography.tabular(AppTypography.eyebrow(context)),
              ),
              const SizedBox(width: AppSpacing.smd),
              if (wide) SizedBox(width: AppSpacing.xxl, child: hairline) else Expanded(child: hairline),
            ],
          ),
        ),
        SizedBox(height: wide ? AppSpacing.lg : AppSpacing.md),
        Semantics(
          header: true,
          child: Text(step.title(l10n), style: titleStyle?.copyWith(color: theme.colorScheme.onSurface)),
        ),
        SizedBox(height: wide ? AppSpacing.md : AppSpacing.smd),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppBreakpoints.readableWidth),
          child: Text(
            step.body(l10n),
            style: theme.textTheme.bodyLarge?.copyWith(color: museum.mutedText),
          ),
        ),
      ],
    );
  }
}
