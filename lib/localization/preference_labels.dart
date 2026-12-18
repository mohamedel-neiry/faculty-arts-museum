import '../models/app_settings.dart';
import 'generated/app_localizations.dart';

/// Localised names of the visitor preferences (appearance, experience,
/// display and reading). Shared by Settings, the Appearance Studio and the
/// experience mode selector.
extension PreferenceLabels on AppLocalizations {
  String appearanceStyleName(AppearanceStyle style) => switch (style) {
        AppearanceStyle.naturalCalm => appearanceStyleNaturalCalm,
        AppearanceStyle.softMinimal => appearanceStyleSoftMinimal,
        AppearanceStyle.botanical => appearanceStyleBotanical,
        AppearanceStyle.warmHeritage => appearanceStyleWarmHeritage,
        AppearanceStyle.midnightCalm => appearanceStyleMidnightCalm,
      };

  String appearanceStyleHint(AppearanceStyle style) => switch (style) {
        AppearanceStyle.naturalCalm => appearanceStyleNaturalCalmHint,
        AppearanceStyle.softMinimal => appearanceStyleSoftMinimalHint,
        AppearanceStyle.botanical => appearanceStyleBotanicalHint,
        AppearanceStyle.warmHeritage => appearanceStyleWarmHeritageHint,
        AppearanceStyle.midnightCalm => appearanceStyleMidnightCalmHint,
      };

  String colorDirectionName(ColorDirection direction) => switch (direction) {
        ColorDirection.natural => appearanceDirectionNatural,
        ColorDirection.classic => appearanceDirectionClassic,
      };

  String accentPresetName(AccentPreset accent) => switch (accent) {
        AccentPreset.auto => accentAuto,
        AccentPreset.sage => accentSage,
        AccentPreset.forest => accentForest,
        AccentPreset.gold => accentGold,
        AccentPreset.terracotta => accentTerracotta,
        AccentPreset.olive => accentOlive,
        AccentPreset.slate => accentSlate,
      };

  String backgroundToneName(BackgroundTone tone) => switch (tone) {
        BackgroundTone.auto => backgroundToneAuto,
        BackgroundTone.warm => backgroundToneWarm,
        BackgroundTone.neutral => backgroundToneNeutral,
        BackgroundTone.deep => backgroundToneDeep,
      };

  String surfaceToneName(SurfaceTone tone) => switch (tone) {
        SurfaceTone.clear => surfaceToneClear,
        SurfaceTone.pearl => surfaceTonePearl,
        SurfaceTone.tinted => surfaceToneTinted,
      };

  String glassClarityName(GlassClarity clarity) => switch (clarity) {
        GlassClarity.clear => glassClarityClear,
        GlassClarity.balanced => glassClarityBalanced,
        GlassClarity.frosted => glassClarityFrosted,
      };

  String glassIntensityName(GlassIntensity intensity) => switch (intensity) {
        GlassIntensity.soft => glassIntensitySoft,
        GlassIntensity.standard => glassIntensityStandard,
        GlassIntensity.rich => glassIntensityRich,
      };

  String textSizeName(TextSizePreference size) => switch (size) {
        TextSizePreference.small => textSizeSmall,
        TextSizePreference.standard => textSizeStandard,
        TextSizePreference.large => textSizeLarge,
        TextSizePreference.extraLarge => textSizeExtraLarge,
      };

  String imagePresentationName(ImagePresentation presentation) => switch (presentation) {
        ImagePresentation.editorial => imagePresentationEditorial,
        ImagePresentation.dominant => imagePresentationDominant,
      };

  String readingLineSpacingName(ReadingLineSpacing spacing) => switch (spacing) {
        ReadingLineSpacing.compact => readingLineSpacingCompact,
        ReadingLineSpacing.comfortable => readingLineSpacingComfortable,
        ReadingLineSpacing.airy => readingLineSpacingAiry,
      };

  String experienceModeName(ExperienceMode mode) => switch (mode) {
        ExperienceMode.cinematic => modeCinematic,
        ExperienceMode.classic => modeClassic,
        ExperienceMode.gallery => modeGallery,
        ExperienceMode.explore => modeExplore,
      };

  String experienceModeHint(ExperienceMode mode) => switch (mode) {
        ExperienceMode.cinematic => modeCinematicHint,
        ExperienceMode.classic => modeClassicHint,
        ExperienceMode.gallery => modeGalleryHint,
        ExperienceMode.explore => modeExploreHint,
      };
}
