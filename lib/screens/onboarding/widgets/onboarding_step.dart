import '../../../localization/generated/app_localizations.dart';

/// The pages of the first-visit introduction, in reading order.
enum OnboardingStep {
  /// Egyptian heritage: an abstract architectural scene.
  heritage,

  /// The collection: fanned glass cards with category glyphs.
  vitrine;

  /// The step at [index], clamped to the valid range.
  static OnboardingStep at(int index) => values[index.clamp(0, values.length - 1)];

  bool get isFirst => this == values.first;

  bool get isLast => this == values.last;

  String title(AppLocalizations l10n) => switch (this) {
        OnboardingStep.heritage => l10n.onboarding1Title,
        OnboardingStep.vitrine => l10n.onboarding2Title,
      };

  String body(AppLocalizations l10n) => switch (this) {
        OnboardingStep.heritage => l10n.onboarding1Body,
        OnboardingStep.vitrine => l10n.onboarding2Body,
      };

  /// The eyebrow index, e.g. "01 / 03".
  String get indexLabel => '${_twoDigits(index + 1)} / ${_twoDigits(values.length)}';

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
