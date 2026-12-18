import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Application name shown in the browser tab and headers.
  ///
  /// In en, this message translates to:
  /// **'Archaeology Educational Museum'**
  String get appTitle;

  /// Owning institution.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Arts — Kafr El-Sheikh University'**
  String get institutionName;

  /// Title of the temporary development start screen.
  ///
  /// In en, this message translates to:
  /// **'Development preview — Phases 1 and 2'**
  String get foundationHeadline;

  /// Explains the purpose of the temporary start screen.
  ///
  /// In en, this message translates to:
  /// **'A temporary start screen for reviewing the application foundation and the design system. The public pages are built from Phase 3.'**
  String get foundationIntro;

  /// Banner title when Firebase is not configured.
  ///
  /// In en, this message translates to:
  /// **'Local preview mode'**
  String get previewModeTitle;

  /// Banner body when Firebase is not configured.
  ///
  /// In en, this message translates to:
  /// **'Firebase is not configured yet. Sign-in and the dashboard are built in later phases (4 and 5); they do not exist in this preview.'**
  String get previewModeBody;

  /// Label for the language selector.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageLabel;

  /// Name of the Arabic language, always written in Arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// Name of the English language, always written in English.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// Label for the theme selector.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeLabel;

  /// Theme option that follows the device setting.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// Light theme name.
  ///
  /// In en, this message translates to:
  /// **'Light Museum Glass'**
  String get themeLight;

  /// Dark theme name.
  ///
  /// In en, this message translates to:
  /// **'Dark Museum Glass'**
  String get themeDark;

  /// Midnight theme name.
  ///
  /// In en, this message translates to:
  /// **'Midnight Glass'**
  String get themeMidnight;

  /// Title of the Arabic rendering test card.
  ///
  /// In en, this message translates to:
  /// **'Arabic rendering check'**
  String get renderingSamplesTitle;

  /// Explains the Arabic rendering samples.
  ///
  /// In en, this message translates to:
  /// **'Exact strings from the artifact data: diacritics, shadda, tanween and a mixed-direction date.'**
  String get renderingSamplesNote;

  /// Which artifact record a rendering sample comes from.
  ///
  /// In en, this message translates to:
  /// **'Source: {workingId}'**
  String sampleSource(String workingId);

  /// Title of the list of planned routes.
  ///
  /// In en, this message translates to:
  /// **'Planned pages (route skeleton)'**
  String get plannedPagesTitle;

  /// Collection page name.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get pageCollection;

  /// Artifact details page name.
  ///
  /// In en, this message translates to:
  /// **'Artifact details'**
  String get pageArtifact;

  /// Categories page name.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get pageCategories;

  /// Search page name.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get pageSearch;

  /// Favorites page name.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get pageFavorites;

  /// About page name.
  ///
  /// In en, this message translates to:
  /// **'About the museum'**
  String get pageAbout;

  /// External (Wikimedia) exploration page name.
  ///
  /// In en, this message translates to:
  /// **'Explore more'**
  String get pageExplore;

  /// Settings page name.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get pageSettings;

  /// Subtitle saying in which development phase a page is built.
  ///
  /// In en, this message translates to:
  /// **'Planned for Phase {phase}'**
  String plannedInPhase(int phase);

  /// Body text of a placeholder page.
  ///
  /// In en, this message translates to:
  /// **'This page is not built yet. It is scheduled for Phase {phase} of the development plan.'**
  String placeholderBody(int phase);

  /// Shows the permanent artifact ID received as a route parameter.
  ///
  /// In en, this message translates to:
  /// **'Permanent ID: {artifactId}'**
  String artifactIdValue(String artifactId);

  /// Button that returns to the start screen.
  ///
  /// In en, this message translates to:
  /// **'Back to start'**
  String get backToStart;

  /// Title of the not-found page.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// Body of the not-found page.
  ///
  /// In en, this message translates to:
  /// **'No page exists at {path}.'**
  String notFoundBody(String path);

  /// Accessible label of loading indicators.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingLabel;

  /// Retry action of error states.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// Cancel action of dialogs.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Close action.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Confirms and closes a sheet.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Tooltip of the clear button in search fields.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// Tooltip of the language switch.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get changeLanguage;

  /// Very short name of Arabic for compact switches.
  ///
  /// In en, this message translates to:
  /// **'ع'**
  String get languageShortArabic;

  /// Very short name of English for compact switches.
  ///
  /// In en, this message translates to:
  /// **'EN'**
  String get languageShortEnglish;

  /// Title of the sheet with theme, language and motion settings.
  ///
  /// In en, this message translates to:
  /// **'Display options'**
  String get displayOptions;

  /// Confirmation after copying a value.
  ///
  /// In en, this message translates to:
  /// **'Copied {value}'**
  String copiedValue(String value);

  /// A setting is on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get stateOn;

  /// A setting is off.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get stateOff;

  /// Setting that replaces movement with fades.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get reduceMotionLabel;

  /// Explains the reduce motion setting.
  ///
  /// In en, this message translates to:
  /// **'Replace movement with short fades'**
  String get reduceMotionHint;

  /// Setting that draws glass without blur.
  ///
  /// In en, this message translates to:
  /// **'Reduce transparency'**
  String get reduceTransparencyLabel;

  /// Explains the reduce transparency setting.
  ///
  /// In en, this message translates to:
  /// **'Solid glass without blur — lighter on older devices'**
  String get reduceTransparencyHint;

  /// Shown when the operating system requests reduced motion.
  ///
  /// In en, this message translates to:
  /// **'Your device asks for reduced motion, so movement stays reduced.'**
  String get systemReducedMotion;

  /// Short theme name for segmented controls.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeShortSystem;

  /// Short theme name for segmented controls.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeShortLight;

  /// Short theme name for segmented controls.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeShortDark;

  /// Short theme name for segmented controls.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get themeShortMidnight;

  /// The museum identity in the OTHER language, shown small on the splash screen (the English file holds the Arabic line and vice versa).
  ///
  /// In en, this message translates to:
  /// **'المتحف التعليمي لقسم الآثار · جامعة كفر الشيخ'**
  String get splashSecondaryLine;

  /// Skips the splash animation.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skipIntro;

  /// Skips the introduction.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Next introduction page.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// Previous introduction page.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBack;

  /// Finishes the introduction.
  ///
  /// In en, this message translates to:
  /// **'Begin the tour'**
  String get onboardingStart;

  /// Accessible description of the page indicator.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepLabel(int current, int total);

  /// Introduction page 1 title.
  ///
  /// In en, this message translates to:
  /// **'Discover Egyptian heritage'**
  String get onboarding1Title;

  /// Introduction page 1 text.
  ///
  /// In en, this message translates to:
  /// **'A curated selection of Egyptian artifacts, documented exactly as their sources record them and presented with academic care.'**
  String get onboarding1Body;

  /// Introduction page 2 title.
  ///
  /// In en, this message translates to:
  /// **'Explore archaeological artifacts'**
  String get onboarding2Title;

  /// Introduction page 2 text.
  ///
  /// In en, this message translates to:
  /// **'Browse the collection by category, museum and period, and read each object\'s details as its source documents them.'**
  String get onboarding2Body;

  /// Badge on the illustrative 3D object.
  ///
  /// In en, this message translates to:
  /// **'Preview model'**
  String get onboardingPreviewModel;

  /// Title of the card linking to the review tools.
  ///
  /// In en, this message translates to:
  /// **'Phase 2 review'**
  String get reviewToolsTitle;

  /// Explains the review tools card.
  ///
  /// In en, this message translates to:
  /// **'The design system preview and the introduction screens, for the Phase 2 design review.'**
  String get reviewToolsBody;

  /// Opens the design system preview.
  ///
  /// In en, this message translates to:
  /// **'Open the design system'**
  String get openDesignSystem;

  /// Opens the onboarding introduction again.
  ///
  /// In en, this message translates to:
  /// **'Replay the introduction'**
  String get replayIntroduction;

  /// Title of the design system preview.
  ///
  /// In en, this message translates to:
  /// **'Design system'**
  String get dsTitle;

  /// Design system name and version in the side rail.
  ///
  /// In en, this message translates to:
  /// **'The Vitrine · Phase 2'**
  String get dsVersion;

  /// Design system section.
  ///
  /// In en, this message translates to:
  /// **'Foundations'**
  String get dsSectionFoundations;

  /// Design system section.
  ///
  /// In en, this message translates to:
  /// **'Components'**
  String get dsSectionComponents;

  /// Design system section.
  ///
  /// In en, this message translates to:
  /// **'Motion'**
  String get dsSectionMotion;

  /// Eyebrow of the foundations section.
  ///
  /// In en, this message translates to:
  /// **'Visual foundations'**
  String get dsFoundationsEyebrow;

  /// Title of the foundations section.
  ///
  /// In en, this message translates to:
  /// **'The architecture of the vitrine'**
  String get dsFoundationsTitle;

  /// Intro of the foundations section.
  ///
  /// In en, this message translates to:
  /// **'Colour, type, natural architectural glass and spacing: the visual identity of the Archaeology Educational Museum.'**
  String get dsFoundationsIntro;

  /// Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Colour identity'**
  String get dsPaletteEyebrow;

  /// Title.
  ///
  /// In en, this message translates to:
  /// **'Colour palette'**
  String get dsPaletteTitle;

  /// Explains the palette swatches.
  ///
  /// In en, this message translates to:
  /// **'Select a colour to copy its code. The badge shows the contrast of the best text colour on it.'**
  String get dsPaletteHint;

  /// Palette colour name.
  ///
  /// In en, this message translates to:
  /// **'Deep museum green'**
  String get colorDeepGreen;

  /// Palette colour name.
  ///
  /// In en, this message translates to:
  /// **'Dark green'**
  String get colorDarkGreen;

  /// Palette colour name.
  ///
  /// In en, this message translates to:
  /// **'Muted antique gold'**
  String get colorGold;

  /// Palette colour name.
  ///
  /// In en, this message translates to:
  /// **'Warm sand'**
  String get colorSand;

  /// Palette colour name.
  ///
  /// In en, this message translates to:
  /// **'Museum ivory'**
  String get colorIvory;

  /// Palette colour name.
  ///
  /// In en, this message translates to:
  /// **'Ancient brown'**
  String get colorBrown;

  /// Palette colour role.
  ///
  /// In en, this message translates to:
  /// **'Brand and primary actions'**
  String get colorDeepGreenRole;

  /// Palette colour role.
  ///
  /// In en, this message translates to:
  /// **'Text and the evening gallery'**
  String get colorDarkGreenRole;

  /// Palette colour role.
  ///
  /// In en, this message translates to:
  /// **'Accents, under 5 % of a screen'**
  String get colorGoldRole;

  /// Palette colour role.
  ///
  /// In en, this message translates to:
  /// **'Light pools and warm surfaces'**
  String get colorSandRole;

  /// Palette colour role.
  ///
  /// In en, this message translates to:
  /// **'Daylight gallery, text on dark'**
  String get colorIvoryRole;

  /// Palette colour role.
  ///
  /// In en, this message translates to:
  /// **'Secondary text and warm shadows'**
  String get colorBrownRole;

  /// Contrast rating below WCAG AA.
  ///
  /// In en, this message translates to:
  /// **'Below AA'**
  String get contrastFail;

  /// Contrast passes only for large text.
  ///
  /// In en, this message translates to:
  /// **'AA large'**
  String get contrastLargeOnly;

  /// Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get dsContrastEyebrow;

  /// Title.
  ///
  /// In en, this message translates to:
  /// **'Live contrast checks'**
  String get dsContrastTitle;

  /// Explains the contrast table.
  ///
  /// In en, this message translates to:
  /// **'Computed from the active theme. WCAG 2.2 asks for 4.5:1 for text and 3:1 for large text and icons.'**
  String get dsContrastIntro;

  /// Contrast pair.
  ///
  /// In en, this message translates to:
  /// **'Body text on the page'**
  String get contrastBodyText;

  /// Contrast pair.
  ///
  /// In en, this message translates to:
  /// **'Secondary text on the page'**
  String get contrastMutedText;

  /// Contrast pair.
  ///
  /// In en, this message translates to:
  /// **'Gold eyebrow on the page'**
  String get contrastAccent;

  /// Contrast pair.
  ///
  /// In en, this message translates to:
  /// **'Primary button label'**
  String get contrastPrimaryButton;

  /// Contrast pair.
  ///
  /// In en, this message translates to:
  /// **'Body text on regular glass'**
  String get contrastGlassText;

  /// Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Arabic and Latin type'**
  String get dsTypeEyebrow;

  /// Title.
  ///
  /// In en, this message translates to:
  /// **'Typography'**
  String get dsTypeTitle;

  /// Typography specimen.
  ///
  /// In en, this message translates to:
  /// **'Section title'**
  String get typeSampleHeadline;

  /// Typography specimen.
  ///
  /// In en, this message translates to:
  /// **'A sample paragraph that shows the body size, the line height and the reading measure.'**
  String get typeSampleBody;

  /// Typography specimen.
  ///
  /// In en, this message translates to:
  /// **'Caption'**
  String get typeSampleCaption;

  /// Title of the Arabic rendering samples in the typography section.
  ///
  /// In en, this message translates to:
  /// **'Diacritics and mixed direction — exact strings from the artifact data'**
  String get typeDiacriticsTitle;

  /// Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Depth and translucency'**
  String get dsGlassEyebrow;

  /// Title.
  ///
  /// In en, this message translates to:
  /// **'Glass levels'**
  String get dsGlassTitle;

  /// Glass level.
  ///
  /// In en, this message translates to:
  /// **'Subtle'**
  String get glassSubtle;

  /// Glass level.
  ///
  /// In en, this message translates to:
  /// **'Regular'**
  String get glassRegular;

  /// Glass level.
  ///
  /// In en, this message translates to:
  /// **'Elevated'**
  String get glassElevated;

  /// Glass level use.
  ///
  /// In en, this message translates to:
  /// **'Inline panels and grouped controls'**
  String get glassSubtleUse;

  /// Glass level use.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get glassRegularUse;

  /// Glass level use.
  ///
  /// In en, this message translates to:
  /// **'Navigation, dialogs and sheets'**
  String get glassElevatedUse;

  /// Glass level parameters.
  ///
  /// In en, this message translates to:
  /// **'Fill {fill} % · blur {blur}'**
  String glassSpec(int fill, int blur);

  /// Shown when reduce transparency is on.
  ///
  /// In en, this message translates to:
  /// **'Transparency is reduced: glass is drawn solid, without blur.'**
  String get glassReducedNote;

  /// Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Geometric rhythm'**
  String get dsSpaceEyebrow;

  /// Title.
  ///
  /// In en, this message translates to:
  /// **'Spacing, radii and breakpoints'**
  String get dsSpaceTitle;

  /// Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Spacing scale (px)'**
  String get spacingScale;

  /// Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Corner radii'**
  String get radiusScale;

  /// Radius use.
  ///
  /// In en, this message translates to:
  /// **'Chips, small controls'**
  String get radiusUse8;

  /// Radius use.
  ///
  /// In en, this message translates to:
  /// **'Icon tiles'**
  String get radiusUse12;

  /// Radius use.
  ///
  /// In en, this message translates to:
  /// **'Buttons, fields'**
  String get radiusUse16;

  /// Radius use.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get radiusUse24;

  /// Radius use.
  ///
  /// In en, this message translates to:
  /// **'Panels, sheets, 3D stage'**
  String get radiusUse32;

  /// Radius use.
  ///
  /// In en, this message translates to:
  /// **'Pills, icon buttons'**
  String get radiusUseFull;

  /// Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Breakpoints'**
  String get breakpointsTitle;

  /// Window class.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get windowMobile;

  /// Window class.
  ///
  /// In en, this message translates to:
  /// **'Tablet'**
  String get windowTablet;

  /// Window class.
  ///
  /// In en, this message translates to:
  /// **'Laptop'**
  String get windowLaptop;

  /// Window class.
  ///
  /// In en, this message translates to:
  /// **'Desktop'**
  String get windowDesktop;

  /// Live window class.
  ///
  /// In en, this message translates to:
  /// **'Current window: {name} · {width} px'**
  String currentWindow(String name, int width);

  /// Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Interface components'**
  String get dsComponentsEyebrow;

  /// Title.
  ///
  /// In en, this message translates to:
  /// **'Components'**
  String get dsComponentsTitle;

  /// Intro.
  ///
  /// In en, this message translates to:
  /// **'Every component below is live: try it with the mouse, touch and keyboard.'**
  String get dsComponentsIntro;

  /// Component group.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get compButtons;

  /// Sample primary button.
  ///
  /// In en, this message translates to:
  /// **'Primary action'**
  String get btnPrimary;

  /// Sample secondary button.
  ///
  /// In en, this message translates to:
  /// **'Secondary action'**
  String get btnSecondary;

  /// Sample quiet button.
  ///
  /// In en, this message translates to:
  /// **'Quiet action'**
  String get btnQuiet;

  /// Sample disabled button.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get btnDisabled;

  /// Sample button that shows a loading state.
  ///
  /// In en, this message translates to:
  /// **'Run a demo task'**
  String get btnLoading;

  /// Sample destructive button.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get btnDestructive;

  /// Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Icon buttons'**
  String get iconButtonsLabel;

  /// Feedback after pressing a sample button.
  ///
  /// In en, this message translates to:
  /// **'Demo: “{label}” pressed. This specimen performs no action.'**
  String actionTriggered(String label);

  /// Feedback after the loading button finishes.
  ///
  /// In en, this message translates to:
  /// **'Demo task finished: nothing was saved.'**
  String get savedMessage;

  /// Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get tipZoomIn;

  /// Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get tipZoomOut;

  /// Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Reset view'**
  String get tipResetView;

  /// Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get tipFullscreen;

  /// Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get tipExitFullscreen;

  /// Tooltip.
  ///
  /// In en, this message translates to:
  /// **'Auto-rotate'**
  String get tipAutoRotate;

  /// Component group.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get compCards;

  /// Sample card.
  ///
  /// In en, this message translates to:
  /// **'Interactive card'**
  String get cardInteractiveTitle;

  /// Sample card.
  ///
  /// In en, this message translates to:
  /// **'Hover, focus or press it: the card lifts gently.'**
  String get cardInteractiveBody;

  /// Sample card.
  ///
  /// In en, this message translates to:
  /// **'Static card'**
  String get cardStaticTitle;

  /// Sample card.
  ///
  /// In en, this message translates to:
  /// **'For grouped content without an action.'**
  String get cardStaticBody;

  /// Component group.
  ///
  /// In en, this message translates to:
  /// **'Dashboard cards'**
  String get compDashboard;

  /// Metric label.
  ///
  /// In en, this message translates to:
  /// **'Visual themes'**
  String get metricThemes;

  /// Metric label.
  ///
  /// In en, this message translates to:
  /// **'Glass components'**
  String get metricComponents;

  /// Metric label.
  ///
  /// In en, this message translates to:
  /// **'Layout breakpoints'**
  String get metricBreakpoints;

  /// Explains where the sample metrics come from.
  ///
  /// In en, this message translates to:
  /// **'Counted from this design system'**
  String get metricCaption;

  /// Component group.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get compNavigation;

  /// Explains the navigation demo.
  ///
  /// In en, this message translates to:
  /// **'Demo: the bottom bar is used on mobile; tablets and computers use the side rail of this page.'**
  String get navigationNote;

  /// Navigation destination.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// Component group.
  ///
  /// In en, this message translates to:
  /// **'Search and selection'**
  String get compInputs;

  /// Search field placeholder.
  ///
  /// In en, this message translates to:
  /// **'Search the examples'**
  String get searchHint;

  /// Live echo of the demo search field.
  ///
  /// In en, this message translates to:
  /// **'You typed: {query}'**
  String searchEcho(String query);

  /// Dropdown label.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortLabel;

  /// Sort option.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// Sort option.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortOldest;

  /// Sort option.
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get sortAlphabetical;

  /// Component group.
  ///
  /// In en, this message translates to:
  /// **'Form elements'**
  String get compForm;

  /// Honest note on the demo form.
  ///
  /// In en, this message translates to:
  /// **'Demonstration form — nothing is sent or stored.'**
  String get formDemoNote;

  /// Form field.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get formNameLabel;

  /// Form field hint.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get formNameHint;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name.'**
  String get formNameRequired;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'The name needs at least 2 characters.'**
  String get formNameTooShort;

  /// Form field.
  ///
  /// In en, this message translates to:
  /// **'E-mail'**
  String get formEmailLabel;

  /// Form helper.
  ///
  /// In en, this message translates to:
  /// **'Example helper text: this demo form sends nothing.'**
  String get formEmailHelper;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid e-mail address.'**
  String get formEmailInvalid;

  /// Form field.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get formTopicLabel;

  /// Dropdown hint.
  ///
  /// In en, this message translates to:
  /// **'Choose a topic'**
  String get formTopicHint;

  /// Topic option.
  ///
  /// In en, this message translates to:
  /// **'Example option 1'**
  String get formTopicResearch;

  /// Topic option.
  ///
  /// In en, this message translates to:
  /// **'Example option 2'**
  String get formTopicEducation;

  /// Topic option.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get formTopicOther;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Choose a topic.'**
  String get formTopicRequired;

  /// Switch in the demo form.
  ///
  /// In en, this message translates to:
  /// **'Group visit'**
  String get formGroupVisit;

  /// Checkbox in the demo form.
  ///
  /// In en, this message translates to:
  /// **'I confirm this example checkbox'**
  String get formAgree;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Please confirm that you have read the guidelines.'**
  String get formAgreeRequired;

  /// Submit button of the demo form.
  ///
  /// In en, this message translates to:
  /// **'Check the form'**
  String get formSubmit;

  /// Clears the demo form.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get formReset;

  /// Shown after successful validation.
  ///
  /// In en, this message translates to:
  /// **'The form is valid'**
  String get formSuccessTitle;

  /// Shown after successful validation.
  ///
  /// In en, this message translates to:
  /// **'All fields passed validation. Nothing was sent.'**
  String get formSuccessBody;

  /// Component group.
  ///
  /// In en, this message translates to:
  /// **'Settings tiles'**
  String get compSettings;

  /// Explains the settings tiles demo.
  ///
  /// In en, this message translates to:
  /// **'These tiles change the real settings of this browser.'**
  String get settingsTilesNote;

  /// Component group.
  ///
  /// In en, this message translates to:
  /// **'Dialogs and sheets'**
  String get compOverlays;

  /// Demo button.
  ///
  /// In en, this message translates to:
  /// **'Open dialog'**
  String get openDialog;

  /// Demo button.
  ///
  /// In en, this message translates to:
  /// **'Open confirmation'**
  String get openConfirm;

  /// Demo button.
  ///
  /// In en, this message translates to:
  /// **'Open bottom sheet'**
  String get openSheet;

  /// Demo dialog title.
  ///
  /// In en, this message translates to:
  /// **'About this dialog'**
  String get dialogDemoTitle;

  /// Demo dialog text.
  ///
  /// In en, this message translates to:
  /// **'Dialogs blur and dim the page behind them. Press Escape or select outside the dialog to close it.'**
  String get dialogDemoBody;

  /// Confirm dialog title.
  ///
  /// In en, this message translates to:
  /// **'Reset display settings?'**
  String get confirmDemoTitle;

  /// Confirm dialog text.
  ///
  /// In en, this message translates to:
  /// **'Theme, motion and transparency return to their defaults. The language is kept.'**
  String get confirmDemoBody;

  /// Result of the confirm dialog.
  ///
  /// In en, this message translates to:
  /// **'Display settings were reset.'**
  String get confirmResultYes;

  /// Result of the confirm dialog.
  ///
  /// In en, this message translates to:
  /// **'Nothing was changed.'**
  String get confirmResultNo;

  /// Component group.
  ///
  /// In en, this message translates to:
  /// **'Section header'**
  String get compHeaders;

  /// Sample header eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Eyebrow'**
  String get headerSampleEyebrow;

  /// Sample header subtitle.
  ///
  /// In en, this message translates to:
  /// **'An optional subtitle explains the section in one or two lines.'**
  String get headerSampleSubtitle;

  /// Component group.
  ///
  /// In en, this message translates to:
  /// **'Feedback states'**
  String get compStates;

  /// State demo label.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get stateLoading;

  /// State demo label.
  ///
  /// In en, this message translates to:
  /// **'Skeleton'**
  String get stateSkeleton;

  /// Empty state.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get stateEmptyTitle;

  /// Empty state.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or clear the filters.'**
  String get stateEmptyBody;

  /// Error state.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get stateErrorTitle;

  /// Error state.
  ///
  /// In en, this message translates to:
  /// **'A demonstration error. Try again to see the recovery.'**
  String get stateErrorBody;

  /// Success state.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get stateSuccessTitle;

  /// Success state.
  ///
  /// In en, this message translates to:
  /// **'The action finished successfully.'**
  String get stateSuccessBody;

  /// Eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Movement'**
  String get dsMotionEyebrow;

  /// Title.
  ///
  /// In en, this message translates to:
  /// **'Motion'**
  String get dsMotionTitle;

  /// Intro.
  ///
  /// In en, this message translates to:
  /// **'Calm, purposeful movement. With reduced motion, movement becomes short fades.'**
  String get dsMotionIntro;

  /// Status card title.
  ///
  /// In en, this message translates to:
  /// **'Reduced motion'**
  String get motionStatusTitle;

  /// Operating system reduced motion.
  ///
  /// In en, this message translates to:
  /// **'Device setting: {state}'**
  String motionDeviceSetting(String state);

  /// Effective motion state.
  ///
  /// In en, this message translates to:
  /// **'Movement is reduced now.'**
  String get motionEffectiveOn;

  /// Effective motion state.
  ///
  /// In en, this message translates to:
  /// **'Full motion is active.'**
  String get motionEffectiveOff;

  /// Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Durations and curves'**
  String get motionTokensTitle;

  /// Plays an animation sample.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// Replays an animation sample.
  ///
  /// In en, this message translates to:
  /// **'Replay'**
  String get replay;

  /// Motion token.
  ///
  /// In en, this message translates to:
  /// **'Micro — hover, press'**
  String get tokenMicro;

  /// Motion token.
  ///
  /// In en, this message translates to:
  /// **'Fast — toggles, icons'**
  String get tokenFast;

  /// Motion token.
  ///
  /// In en, this message translates to:
  /// **'Standard — components'**
  String get tokenMedium;

  /// Motion token.
  ///
  /// In en, this message translates to:
  /// **'Emphasis — pages'**
  String get tokenEmphasis;

  /// Motion token.
  ///
  /// In en, this message translates to:
  /// **'Cinematic — entrances'**
  String get tokenCinematic;

  /// Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Staggered entrance'**
  String get motionEntranceTitle;

  /// Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Parallax'**
  String get motionParallaxTitle;

  /// Pointer parallax hint.
  ///
  /// In en, this message translates to:
  /// **'Move the mouse over the scene (computers).'**
  String get motionParallaxPointer;

  /// Scroll parallax hint.
  ///
  /// In en, this message translates to:
  /// **'Scroll the page: the background moves more slowly than the window.'**
  String get motionParallaxScroll;

  /// Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Hover and magnetic interaction'**
  String get motionHoverTitle;

  /// Explains magnetic hover.
  ///
  /// In en, this message translates to:
  /// **'On computers the button leans slightly towards the pointer. Touch is unaffected.'**
  String get motionHoverNote;

  /// Demo button.
  ///
  /// In en, this message translates to:
  /// **'Magnetic button'**
  String get magneticButton;

  /// Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Scroll reveal'**
  String get motionRevealTitle;

  /// Explains scroll reveal.
  ///
  /// In en, this message translates to:
  /// **'These cards appear the first time they scroll into view.'**
  String get motionRevealNote;

  /// Scroll reveal sample.
  ///
  /// In en, this message translates to:
  /// **'Card {number}'**
  String revealCard(int number);

  /// Subtitle.
  ///
  /// In en, this message translates to:
  /// **'Page transition'**
  String get motionTransitionTitle;

  /// Explains the page transition.
  ///
  /// In en, this message translates to:
  /// **'A fade-through with a slight rise. Open another section to see it.'**
  String get motionTransitionNote;

  /// Explains the motion token samples.
  ///
  /// In en, this message translates to:
  /// **'Press play: a marker crosses the track with this duration and curve. With reduced motion it fades in at the end instead.'**
  String get motionTokensNote;

  /// Name of the standard easing curve.
  ///
  /// In en, this message translates to:
  /// **'Standard curve'**
  String get motionCurveStandard;

  /// Name of the emphasized decelerate easing curve.
  ///
  /// In en, this message translates to:
  /// **'Emphasized deceleration curve'**
  String get motionCurveEmphasized;

  /// Screen reader text for a duration shown as 'NNN ms'.
  ///
  /// In en, this message translates to:
  /// **'{ms} milliseconds'**
  String motionDurationSemantics(int ms);

  /// Explains the staggered entrance sample; values come from the motion tokens.
  ///
  /// In en, this message translates to:
  /// **'Each tile starts {step} ms after the one before it; the whole sequence never waits longer than {max} ms.'**
  String motionEntranceNote(int step, int max);

  /// Screen reader label of a staggered entrance sample tile.
  ///
  /// In en, this message translates to:
  /// **'Tile {number}, starts after {ms} milliseconds'**
  String motionStaggerTile(int number, int ms);

  /// Shown under motion samples that do not move while motion is reduced.
  ///
  /// In en, this message translates to:
  /// **'Reduced motion is on, so this sample stays still.'**
  String get motionDemoStill;

  /// Title of the sample section header in the design system.
  ///
  /// In en, this message translates to:
  /// **'Section title'**
  String get headerSampleTitle;

  /// Current zoom of the icon-button demo specimen.
  ///
  /// In en, this message translates to:
  /// **'Zoom: {percent}%'**
  String zoomLevel(int percent);

  /// Caption above the button variants (primary, secondary, quiet, disabled).
  ///
  /// In en, this message translates to:
  /// **'Variants'**
  String get compBtnVariants;

  /// Caption above the loading and destructive buttons.
  ///
  /// In en, this message translates to:
  /// **'States'**
  String get compBtnStates;

  /// Caption above the large button.
  ///
  /// In en, this message translates to:
  /// **'Large size'**
  String get compBtnLarge;

  /// Shown when the browser refuses to copy a colour code.
  ///
  /// In en, this message translates to:
  /// **'Could not copy {value} in this browser.'**
  String paletteCopyFailed(String value);

  /// Screen reader text of a contrast ratio and its WCAG rating.
  ///
  /// In en, this message translates to:
  /// **'Contrast {ratio} to 1, {rating}'**
  String contrastRatioSpoken(String ratio, String rating);

  /// Two letters drawn in the text colour of a contrast pair, as a visual sample.
  ///
  /// In en, this message translates to:
  /// **'Aa'**
  String get contrastSampleGlyph;

  /// Summary of the live contrast checks.
  ///
  /// In en, this message translates to:
  /// **'Pairs that meet AA for body text: {passed} of {total}'**
  String contrastSummary(int passed, int total);

  /// Typography role: the largest titles.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get typeRoleDisplay;

  /// Typography role: section headlines.
  ///
  /// In en, this message translates to:
  /// **'Headline'**
  String get typeRoleHeadline;

  /// Typography role: card and list titles.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get typeRoleTitle;

  /// Typography role: running text.
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get typeRoleBody;

  /// Typography role: captions, labels and buttons.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get typeRoleLabel;

  /// Font size and weight of a typography role.
  ///
  /// In en, this message translates to:
  /// **'{size} px · weight {weight}'**
  String typeRoleSpec(int size, int weight);

  /// Typography specimen.
  ///
  /// In en, this message translates to:
  /// **'Subsection title'**
  String get typeSampleTitle;

  /// Label before the heading font names.
  ///
  /// In en, this message translates to:
  /// **'Headings'**
  String get typeFontsHeadings;

  /// Label before the text font names.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get typeFontsText;

  /// Explains the glass level specimens.
  ///
  /// In en, this message translates to:
  /// **'Each level blurs the pattern behind it. Higher levels are slightly more opaque; their edges never get brighter.'**
  String get glassLevelsNote;

  /// Minimum window width of a window class.
  ///
  /// In en, this message translates to:
  /// **'From {width} px'**
  String breakpointFrom(int width);

  /// Marks the window class in use (refers to the window).
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get windowCurrent;

  /// Notice at the top of the Components page: the specimens are demonstrations
  ///
  /// In en, this message translates to:
  /// **'These are demonstration specimens. They respond to mouse, touch and keyboard, but buttons, cards, search and forms here only report what was pressed: nothing is saved, opened, searched or sent. Only the display settings are real (theme, language, motion, transparency, and the Reset button, which restores them after confirmation).'**
  String get componentsDemoNotice;

  /// Tooltip of the demo toggle icon button
  ///
  /// In en, this message translates to:
  /// **'Toggle button (demo)'**
  String get demoToggleTip;

  /// Tooltip of the demo icon button
  ///
  /// In en, this message translates to:
  /// **'Icon button (demo)'**
  String get demoIconTip;

  /// Small badge on demonstration blocks of the design-system pages
  ///
  /// In en, this message translates to:
  /// **'Demo'**
  String get demoChip;

  /// Live contrast pair: muted text colour on a regular glass card.
  ///
  /// In en, this message translates to:
  /// **'Secondary text on regular glass'**
  String get contrastMutedGlass;

  /// Live contrast pair: gold eyebrow text on a regular glass card.
  ///
  /// In en, this message translates to:
  /// **'Gold eyebrow on regular glass'**
  String get contrastAccentGlass;

  /// Explains that the contrast table reports the worst case over the backdrop.
  ///
  /// In en, this message translates to:
  /// **'Each pair is measured on the flat page colour and where the gallery backdrop\'s pools of light are strongest (and, for glass, on glass over them). The lowest ratio is shown, with the background it was measured on.'**
  String get dsContrastWorstCase;

  /// Public navigation: home page.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHomePublic;

  /// Mobile navigation item that opens the remaining pages.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// Tooltip of the menu button.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// Short site name in the top bar.
  ///
  /// In en, this message translates to:
  /// **'Archaeology Educational Museum'**
  String get siteName;

  /// Full site name (hero, footer).
  ///
  /// In en, this message translates to:
  /// **'Archaeology Department Educational Museum — Faculty of Arts, Kafr El-Sheikh University'**
  String get siteFullName;

  /// Faculty name.
  ///
  /// In en, this message translates to:
  /// **'Faculty of Arts'**
  String get facultyName;

  /// University name.
  ///
  /// In en, this message translates to:
  /// **'Kafr El-Sheikh University'**
  String get universityName;

  /// Keyboard skip link.
  ///
  /// In en, this message translates to:
  /// **'Skip to content'**
  String get skipToContent;

  /// PDF field label 1 (Arabic exactly as printed in the PDF).
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get fieldName;

  /// PDF field label 2.
  ///
  /// In en, this message translates to:
  /// **'Current city'**
  String get fieldCurrentCity;

  /// PDF field label 3.
  ///
  /// In en, this message translates to:
  /// **'Museum holding the artifact'**
  String get fieldMuseum;

  /// PDF field label 4.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldDate;

  /// PDF field label 5.
  ///
  /// In en, this message translates to:
  /// **'Museum number'**
  String get fieldMuseumNumber;

  /// PDF field label 6.
  ///
  /// In en, this message translates to:
  /// **'Materials and techniques'**
  String get fieldMaterialsTechniques;

  /// PDF field label 7.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get fieldDimensions;

  /// PDF field label 8.
  ///
  /// In en, this message translates to:
  /// **'Period, dynasty'**
  String get fieldPeriodDynasty;

  /// PDF field label 9.
  ///
  /// In en, this message translates to:
  /// **'Place of manufacture or discovery'**
  String get fieldProvenance;

  /// PDF field label 10.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// Shown for an empty source field. Nothing is guessed.
  ///
  /// In en, this message translates to:
  /// **'Not provided'**
  String get notProvided;

  /// Notice when an artifact has no approved English text (spec §6).
  ///
  /// In en, this message translates to:
  /// **'English translation not yet available'**
  String get englishNotAvailable;

  /// Longer explanation of the English notice.
  ///
  /// In en, this message translates to:
  /// **'The text below is the original Arabic from the museum catalogue. English is added only when a reviewed translation is supplied; nothing is machine-translated.'**
  String get englishNotAvailableBody;

  /// Caption of the image placeholder. It must be clear this is not a photograph of the artifact.
  ///
  /// In en, this message translates to:
  /// **'Photograph in preparation'**
  String get photoPending;

  /// Screen-reader label of the image placeholder.
  ///
  /// In en, this message translates to:
  /// **'No photograph of this artifact yet'**
  String get photoPendingSemantics;

  /// Label marking a category as a proposed, not yet approved classification.
  ///
  /// In en, this message translates to:
  /// **'Proposed category'**
  String get proposedCategory;

  /// Note explaining that categories are proposals.
  ///
  /// In en, this message translates to:
  /// **'An initial, proposed classification. It will be reviewed by the museum.'**
  String get categoriesProposedNote;

  /// Category label (key royal_sculpture). Arabic exactly as proposed in the data.
  ///
  /// In en, this message translates to:
  /// **'Royal statues and heads'**
  String get categoryRoyalSculpture;

  /// Category label (key deities).
  ///
  /// In en, this message translates to:
  /// **'Deities'**
  String get categoryDeities;

  /// Category label (key private_individuals).
  ///
  /// In en, this message translates to:
  /// **'Private individuals (priests, scribes and officials)'**
  String get categoryPrivateIndividuals;

  /// Category label (key funerary).
  ///
  /// In en, this message translates to:
  /// **'Funerary objects'**
  String get categoryFunerary;

  /// Category label (key stelae).
  ///
  /// In en, this message translates to:
  /// **'Stelae and inscriptions'**
  String get categoryStelae;

  /// Filter label for derived period old_kingdom.
  ///
  /// In en, this message translates to:
  /// **'Old Kingdom'**
  String get periodOldKingdom;

  /// Filter label for derived period new_kingdom.
  ///
  /// In en, this message translates to:
  /// **'New Kingdom'**
  String get periodNewKingdom;

  /// Filter label for derived period late_period.
  ///
  /// In en, this message translates to:
  /// **'Late Period'**
  String get periodLatePeriod;

  /// Filter label for derived period ptolemaic.
  ///
  /// In en, this message translates to:
  /// **'Ptolemaic Period'**
  String get periodPtolemaic;

  /// Filter label for derived period roman.
  ///
  /// In en, this message translates to:
  /// **'Roman Period'**
  String get periodRoman;

  /// Number of artifacts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No artifacts} =1{1 artifact} other{{count} artifacts}}'**
  String artifactCount(int count);

  /// Favorite button (not saved).
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addToFavorites;

  /// Favorite button (saved).
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavorites;

  /// Confirmation after saving.
  ///
  /// In en, this message translates to:
  /// **'Saved to favorites'**
  String get addedToFavorites;

  /// Confirmation after removing.
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get removedFromFavorites;

  /// Link to an artifact page.
  ///
  /// In en, this message translates to:
  /// **'View artifact'**
  String get viewArtifact;

  /// Link to a full list.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// Main call to action.
  ///
  /// In en, this message translates to:
  /// **'Explore the collection'**
  String get exploreCollection;

  /// Error state title.
  ///
  /// In en, this message translates to:
  /// **'The collection could not be loaded'**
  String get collectionLoadErrorTitle;

  /// Error state body.
  ///
  /// In en, this message translates to:
  /// **'Please try again. If the problem continues, reload the page.'**
  String get collectionLoadErrorBody;

  /// Shown if the bundled seed hash does not match.
  ///
  /// In en, this message translates to:
  /// **'The collection data failed its integrity check, so it is not shown.'**
  String get collectionIntegrityError;

  /// Footer column title.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get footerNavigationTitle;

  /// Footer column title.
  ///
  /// In en, this message translates to:
  /// **'The museum'**
  String get footerAboutTitle;

  /// Footer note on content integrity.
  ///
  /// In en, this message translates to:
  /// **'Artifact texts are shown as written in the museum catalogue.'**
  String get footerSourceNote;

  /// Footer note while Firebase is not configured.
  ///
  /// In en, this message translates to:
  /// **'Local preview: the collection is read from the catalogue file (integrity-checked; preliminary data under review).'**
  String get footerPreviewNote;

  /// Footer button.
  ///
  /// In en, this message translates to:
  /// **'Back to top'**
  String get backToTop;

  /// Favorites page: eyebrow above the title.
  ///
  /// In en, this message translates to:
  /// **'Your personal vitrine'**
  String get favoritesEyebrow;

  /// Favorites page: lead paragraph under the title.
  ///
  /// In en, this message translates to:
  /// **'The artifacts you have saved, the most recently saved first.'**
  String get favoritesLead;

  /// Favorites page: number of saved artifacts shown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No saved artifacts} =1{1 saved artifact} other{{count} saved artifacts}}'**
  String favoritesCount(int count);

  /// Favorites page: button that removes every saved artifact (after confirmation).
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get favoritesClearAll;

  /// Favorites page: title of the clear-all confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Clear all favorites?'**
  String get favoritesClearTitle;

  /// Favorites page: message of the clear-all confirmation dialog.
  ///
  /// In en, this message translates to:
  /// **'Every saved artifact will be removed from this browser. This cannot be undone.'**
  String get favoritesClearMessage;

  /// Favorites page: confirmation after clearing all favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites cleared'**
  String get favoritesCleared;

  /// Favorites page: empty state title.
  ///
  /// In en, this message translates to:
  /// **'Your vitrine is still empty'**
  String get favoritesEmptyTitle;

  /// Favorites page: empty state message.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on any artifact to keep it here for your next visit.'**
  String get favoritesEmptyBody;

  /// Favorites page: note that favorites are local to the browser.
  ///
  /// In en, this message translates to:
  /// **'Favorites are stored only in this browser on this device. They are not linked to an account and are not synced.'**
  String get favoritesLocalNote;

  /// Favorites page: shown when stored IDs do not match any artifact.
  ///
  /// In en, this message translates to:
  /// **'Some saved items are no longer part of the collection, so they are not shown.'**
  String get favoritesUnavailableNote;

  /// About page: hero eyebrow.
  ///
  /// In en, this message translates to:
  /// **'About the museum'**
  String get aboutEyebrow;

  /// About page: hero lead. States only a verifiable fact about the website.
  ///
  /// In en, this message translates to:
  /// **'This website presents the artifacts of the Faculty of Arts catalogue file, exactly as they are written in it.'**
  String get aboutHeroLead;

  /// About page: eyebrow of the chapters section.
  ///
  /// In en, this message translates to:
  /// **'The museum\'s story'**
  String get aboutChaptersEyebrow;

  /// About page: title of the chapters section.
  ///
  /// In en, this message translates to:
  /// **'Four chapters of the museum\'s story'**
  String get aboutChaptersTitle;

  /// About page: lead of the chapters section.
  ///
  /// In en, this message translates to:
  /// **'The official text supplied by the Faculty of Arts.'**
  String get aboutChaptersLead;

  /// About page: chapter eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String aboutChapterNumber(int number);

  /// About page: chapter title.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get aboutChapterIntroduction;

  /// About page: chapter title.
  ///
  /// In en, this message translates to:
  /// **'Mission'**
  String get aboutChapterMission;

  /// About page: chapter title.
  ///
  /// In en, this message translates to:
  /// **'Educational importance'**
  String get aboutChapterEducation;

  /// About page: chapter title.
  ///
  /// In en, this message translates to:
  /// **'Faculty and university'**
  String get aboutChapterFaculty;

  /// About page: eyebrow of the computed facts section.
  ///
  /// In en, this message translates to:
  /// **'This website in figures'**
  String get aboutFactsEyebrow;

  /// About page: title of the computed facts section.
  ///
  /// In en, this message translates to:
  /// **'What the catalogue contains'**
  String get aboutFactsTitle;

  /// About page: lead of the computed facts section.
  ///
  /// In en, this message translates to:
  /// **'Counted from the catalogue file loaded on this page.'**
  String get aboutFactsLead;

  /// About page: label of the artifact count.
  ///
  /// In en, this message translates to:
  /// **'Artifacts'**
  String get aboutStatArtifacts;

  /// About page: label of the museum count.
  ///
  /// In en, this message translates to:
  /// **'Museums'**
  String get aboutStatMuseums;

  /// About page: label of the city count.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get aboutStatCities;

  /// About page: label of the category count.
  ///
  /// In en, this message translates to:
  /// **'Proposed categories'**
  String get aboutStatCategories;

  /// About page: eyebrow of the content principles section.
  ///
  /// In en, this message translates to:
  /// **'How the content is presented'**
  String get aboutPrinciplesEyebrow;

  /// About page: title of the content principles section.
  ///
  /// In en, this message translates to:
  /// **'Faithful to the source'**
  String get aboutPrinciplesTitle;

  /// About page: principle title.
  ///
  /// In en, this message translates to:
  /// **'Shown exactly as written'**
  String get aboutFactVerbatimTitle;

  /// About page: principle body.
  ///
  /// In en, this message translates to:
  /// **'Every artifact text is shown verbatim from the Faculty of Arts catalogue file, without editing, correction or summarising.'**
  String get aboutFactVerbatimBody;

  /// About page: principle title.
  ///
  /// In en, this message translates to:
  /// **'Proposed categories'**
  String get aboutFactCategoriesTitle;

  /// About page: principle body.
  ///
  /// In en, this message translates to:
  /// **'The categories used for browsing are an initial proposal to help visitors find their way. They are subject to review.'**
  String get aboutFactCategoriesBody;

  /// About page: principle title.
  ///
  /// In en, this message translates to:
  /// **'Photographs and audio'**
  String get aboutFactMediaTitle;

  /// About page: principle body.
  ///
  /// In en, this message translates to:
  /// **'Photographs and Arabic and English audio guides will be added gradually. Until then, each artifact shows a clearly marked placeholder instead.'**
  String get aboutFactMediaBody;

  /// About page: principle title.
  ///
  /// In en, this message translates to:
  /// **'English text'**
  String get aboutFactEnglishTitle;

  /// About page: principle body.
  ///
  /// In en, this message translates to:
  /// **'English text appears only when a reviewed translation exists. Nothing is machine-translated; until then the Arabic original is shown.'**
  String get aboutFactEnglishBody;

  /// About page: eyebrow of the how-to section.
  ///
  /// In en, this message translates to:
  /// **'Visiting guide'**
  String get aboutHowEyebrow;

  /// About page: title of the how-to section.
  ///
  /// In en, this message translates to:
  /// **'How to use this museum'**
  String get aboutHowTitle;

  /// About page: how-to step title.
  ///
  /// In en, this message translates to:
  /// **'Browse the collection'**
  String get aboutHowBrowseTitle;

  /// About page: how-to step body.
  ///
  /// In en, this message translates to:
  /// **'See every artifact in catalogue order, or browse by proposed category.'**
  String get aboutHowBrowseBody;

  /// About page: how-to step title.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get aboutHowSearchTitle;

  /// About page: how-to step body.
  ///
  /// In en, this message translates to:
  /// **'Search the Arabic catalogue texts and narrow the results with filters.'**
  String get aboutHowSearchBody;

  /// About page: how-to step title.
  ///
  /// In en, this message translates to:
  /// **'Save favorites'**
  String get aboutHowFavoritesTitle;

  /// About page: how-to step body.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart to keep artifacts in this browser for a later visit.'**
  String get aboutHowFavoritesBody;

  /// About page: how-to step title.
  ///
  /// In en, this message translates to:
  /// **'Permanent links and QR codes'**
  String get aboutHowLinksTitle;

  /// About page: how-to step body. The example ID is taken from the collection.
  ///
  /// In en, this message translates to:
  /// **'Every artifact has a permanent ID, such as {example}, and its own address that a QR code can open directly.'**
  String aboutHowLinksBody(String example);

  /// About page: link to the categories page.
  ///
  /// In en, this message translates to:
  /// **'Browse by category'**
  String get aboutBrowseCategories;

  /// About page: link to the search page.
  ///
  /// In en, this message translates to:
  /// **'Open search'**
  String get aboutOpenSearch;

  /// About page: link to the favorites page.
  ///
  /// In en, this message translates to:
  /// **'Open favorites'**
  String get aboutOpenFavorites;

  /// About page: title of the closing call to action.
  ///
  /// In en, this message translates to:
  /// **'Begin your visit'**
  String get aboutClosingTitle;

  /// Settings page: eyebrow above the title.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get settingsEyebrow;

  /// Settings page: lead paragraph.
  ///
  /// In en, this message translates to:
  /// **'Choose how the museum looks and reads in this browser. Changes are saved on this device.'**
  String get settingsLead;

  /// Settings page: section title.
  ///
  /// In en, this message translates to:
  /// **'Language and appearance'**
  String get settingsDisplaySection;

  /// Settings page: hint under the language selector.
  ///
  /// In en, this message translates to:
  /// **'Artifact texts stay in their original Arabic in both languages.'**
  String get settingsLanguageHint;

  /// Settings page: hint under the theme selector.
  ///
  /// In en, this message translates to:
  /// **'System follows the light or dark setting of your device.'**
  String get settingsThemeHint;

  /// Settings page: section title.
  ///
  /// In en, this message translates to:
  /// **'Comfort and accessibility'**
  String get settingsComfortSection;

  /// Settings page: section title.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccountSection;

  /// Settings page: honest note that sign-in does not exist yet.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is not available yet'**
  String get settingsAccountTitle;

  /// Settings page: account note body.
  ///
  /// In en, this message translates to:
  /// **'Sign-in arrives in a later phase. You do not need an account to visit the museum; your preferences and favorites are kept in this browser.'**
  String get settingsAccountBody;

  /// Settings page: section title.
  ///
  /// In en, this message translates to:
  /// **'Application information'**
  String get settingsAppInfoSection;

  /// Settings page: application name row label.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get settingsAppNameLabel;

  /// Settings page: version row label.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersionLabel;

  /// Settings page: runtime mode row label.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get settingsModeLabel;

  /// Settings page: runtime mode value.
  ///
  /// In en, this message translates to:
  /// **'Local preview — Firebase is not configured'**
  String get settingsModeValue;

  /// Settings page: data source row label.
  ///
  /// In en, this message translates to:
  /// **'Data source'**
  String get settingsDataSourceLabel;

  /// Settings page: data source value.
  ///
  /// In en, this message translates to:
  /// **'Catalogue file (integrity-checked; preliminary, under review)'**
  String get settingsDataSourceValue;

  /// Settings page: row with the number of artifacts loaded.
  ///
  /// In en, this message translates to:
  /// **'Catalogue'**
  String get settingsCatalogueLabel;

  /// Home hero: small gold label above the site name.
  ///
  /// In en, this message translates to:
  /// **'The exhibition hall'**
  String get homeHeroEyebrow;

  /// Home hero: one-sentence introduction of the website. Describes the software only; no historical claims.
  ///
  /// In en, this message translates to:
  /// **'A digital collection of the artifacts in the faculty\'s catalogue, with every text shown exactly as written.'**
  String get homeHeroLead;

  /// Home hero: secondary call to action that opens the search page.
  ///
  /// In en, this message translates to:
  /// **'Search the artifacts'**
  String get homeSearchArtifacts;

  /// Screen-reader label of the home hero's photograph of the faculty's own building.
  ///
  /// In en, this message translates to:
  /// **'Photograph of the Faculty of Arts building'**
  String get homeHeroArtLabel;

  /// Home statistics band: accessible title.
  ///
  /// In en, this message translates to:
  /// **'The collection in numbers'**
  String get homeStatsTitle;

  /// Home statistics: label shown under the number of artifacts (the number itself is shown separately, larger).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{artifact} other{artifacts}}'**
  String homeStatArtifacts(int count);

  /// Home statistics: label under the number of museums that hold the artifacts (number shown separately).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{holding museum} other{holding museums}}'**
  String homeStatMuseums(int count);

  /// Home statistics: label under the number of current cities (number shown separately).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{city} other{cities}}'**
  String homeStatCities(int count);

  /// Home statistics: label under the number of proposed (not yet approved) categories.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{proposed category} other{proposed categories}}'**
  String homeStatCategories(int count);

  /// Home statistics: note that the numbers are computed from the data.
  ///
  /// In en, this message translates to:
  /// **'Counted from the catalogue data shown on this website.'**
  String get homeStatsNote;

  /// Home featured section eyebrow.
  ///
  /// In en, this message translates to:
  /// **'From the catalogue'**
  String get homeFeaturedEyebrow;

  /// Home featured section title. Neutral wording (not 'masterpieces').
  ///
  /// In en, this message translates to:
  /// **'Selected from the collection'**
  String get homeFeaturedTitle;

  /// Home featured section: explains the selection is provisional.
  ///
  /// In en, this message translates to:
  /// **'An initial editorial selection, until the museum chooses its own.'**
  String get homeFeaturedLead;

  /// Home categories section eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Browse by theme'**
  String get homeCategoriesEyebrow;

  /// Home categories section title.
  ///
  /// In en, this message translates to:
  /// **'Proposed categories'**
  String get homeCategoriesTitle;

  /// Home category tile: accessible hint / small action label.
  ///
  /// In en, this message translates to:
  /// **'Open in the collection'**
  String get homeCategoryOpenHint;

  /// Home editorial section eyebrow.
  ///
  /// In en, this message translates to:
  /// **'How the museum is presented'**
  String get homeStoryEyebrow;

  /// Home editorial section title.
  ///
  /// In en, this message translates to:
  /// **'From catalogue pages to a digital gallery'**
  String get homeStoryTitle;

  /// Home editorial section lead. Describes the software only.
  ///
  /// In en, this message translates to:
  /// **'This website presents the catalogue as it was written, and adds only what helps you find each artifact and return to it.'**
  String get homeStoryLead;

  /// Home editorial point 1 title.
  ///
  /// In en, this message translates to:
  /// **'Texts as written'**
  String get homeStoryVerbatimTitle;

  /// Home editorial point 1 body.
  ///
  /// In en, this message translates to:
  /// **'Every name, date and description appears exactly as in the Arabic catalogue, without editing.'**
  String get homeStoryVerbatimBody;

  /// Home editorial point 2 title.
  ///
  /// In en, this message translates to:
  /// **'A permanent address for each artifact'**
  String get homeStoryIdsTitle;

  /// Home editorial point 2 body. {id} is a real permanent artifact ID from the data.
  ///
  /// In en, this message translates to:
  /// **'Each artifact has a permanent ID, such as {id}, and its own page, ready to be linked from a QR code.'**
  String homeStoryIdsBody(String id);

  /// Home editorial point 3 title.
  ///
  /// In en, this message translates to:
  /// **'An initial classification'**
  String get homeStoryCategoriesTitle;

  /// Home editorial point 3 body.
  ///
  /// In en, this message translates to:
  /// **'Artifacts are grouped into proposed categories to make browsing easier, pending the museum\'s review.'**
  String get homeStoryCategoriesBody;

  /// Home editorial point 4 title.
  ///
  /// In en, this message translates to:
  /// **'An Arabic and English interface'**
  String get homeStoryLanguagesTitle;

  /// Home editorial point 4 body.
  ///
  /// In en, this message translates to:
  /// **'The interface is available in both languages. Artifact texts stay in their original Arabic until a reviewed translation is supplied; nothing is machine-translated.'**
  String get homeStoryLanguagesBody;

  /// Home editorial point 5 title.
  ///
  /// In en, this message translates to:
  /// **'Photographs and audio, gradually'**
  String get homeStoryMediaTitle;

  /// Home editorial point 5 body.
  ///
  /// In en, this message translates to:
  /// **'Photographs and audio guides will be added as the museum supplies them. Until then, each artifact shows a clearly marked placeholder.'**
  String get homeStoryMediaBody;

  /// Tag marking the box as a placeholder, not real content.
  ///
  /// In en, this message translates to:
  /// **'Placeholder'**
  String get homeIntroPlaceholderTag;

  /// Title of the placeholder box for the faculty's own introduction.
  ///
  /// In en, this message translates to:
  /// **'The museum\'s introduction'**
  String get homeIntroPlaceholderTitle;

  /// Body of the placeholder box. Nothing is invented in its place.
  ///
  /// In en, this message translates to:
  /// **'The museum\'s own introduction will appear here once supplied by the faculty.'**
  String get homeIntroPlaceholderBody;

  /// Home museums strip eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Where the artifacts are held'**
  String get homeMuseumsEyebrow;

  /// Home museums strip title.
  ///
  /// In en, this message translates to:
  /// **'Browse by museum'**
  String get homeMuseumsTitle;

  /// Home museums strip lead. Museum names stay in the original Arabic.
  ///
  /// In en, this message translates to:
  /// **'The holding museums as named in the Arabic catalogue, with the number of artifacts in each.'**
  String get homeMuseumsLead;

  /// Home closing band eyebrow.
  ///
  /// In en, this message translates to:
  /// **'The full collection'**
  String get homeClosingEyebrow;

  /// Home closing band title.
  ///
  /// In en, this message translates to:
  /// **'Begin your visit'**
  String get homeClosingTitle;

  /// Home closing band body. Describes existing website features only.
  ///
  /// In en, this message translates to:
  /// **'Browse every artifact in the catalogue, filter by category, museum or period, and save the ones you want to return to.'**
  String get homeClosingBody;

  /// Artifact page: back button tooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get artifactBack;

  /// Artifact page: accessible label of the breadcrumb trail.
  ///
  /// In en, this message translates to:
  /// **'You are here'**
  String get artifactBreadcrumbLabel;

  /// Artifact page: stage tab showing photographs.
  ///
  /// In en, this message translates to:
  /// **'Photographs'**
  String get artifactTabPhotos;

  /// Artifact page: accessible label of the stage tabs.
  ///
  /// In en, this message translates to:
  /// **'Artifact media'**
  String get artifactStageTabsLabel;

  /// Artifact page: accessible label of a photograph.
  ///
  /// In en, this message translates to:
  /// **'Photograph {index} of {count}: {name}'**
  String artifactPhotoSemantics(String index, String count, String name);

  /// Artifact page: tooltip of a photograph thumbnail.
  ///
  /// In en, this message translates to:
  /// **'Show photograph {index}'**
  String artifactPhotoShow(String index);

  /// Artifact page: shown when a photograph fails to load.
  ///
  /// In en, this message translates to:
  /// **'This photograph could not be loaded'**
  String get artifactPhotoError;

  /// Artifact page: share button.
  ///
  /// In en, this message translates to:
  /// **'Share link'**
  String get artifactShare;

  /// Artifact page: snack bar after copying the permanent link.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get artifactLinkCopied;

  /// Artifact page: snack bar after sharing the permanent link.
  ///
  /// In en, this message translates to:
  /// **'Link shared'**
  String get artifactLinkShared;

  /// Artifact page: snack bar when sharing and copying failed.
  ///
  /// In en, this message translates to:
  /// **'The link could not be shared'**
  String get artifactShareFailed;

  /// Artifact page: heading of the information table.
  ///
  /// In en, this message translates to:
  /// **'Catalogue details'**
  String get artifactDetailsTitle;

  /// Artifact page: heading of the catalogue reference note.
  ///
  /// In en, this message translates to:
  /// **'Catalogue reference'**
  String get artifactCatalogueReference;

  /// Artifact page: catalogue reference (permanent ID and PDF page).
  ///
  /// In en, this message translates to:
  /// **'Permanent ID {id} · page {page} of the source catalogue'**
  String artifactCatalogueReferenceBody(String id, String page);

  /// Artifact page: audio guide heading.
  ///
  /// In en, this message translates to:
  /// **'Audio guide'**
  String get artifactAudioTitle;

  /// Artifact page: audio guide lead, shown only when at least one recording exists.
  ///
  /// In en, this message translates to:
  /// **'Recordings in Arabic and English, each playable whatever the interface language.'**
  String get artifactAudioLead;

  /// Artifact page: Arabic audio row label.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get artifactAudioArabic;

  /// Artifact page: English audio row label.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get artifactAudioEnglish;

  /// Artifact page: name of the Arabic recording (used in player labels).
  ///
  /// In en, this message translates to:
  /// **'Arabic recording'**
  String get artifactAudioArabicRecording;

  /// Artifact page: name of the English recording (used in player labels).
  ///
  /// In en, this message translates to:
  /// **'English recording'**
  String get artifactAudioEnglishRecording;

  /// Artifact page: audio row when no recording exists.
  ///
  /// In en, this message translates to:
  /// **'Recording not yet available'**
  String get artifactAudioUnavailable;

  /// Audio player: play button label.
  ///
  /// In en, this message translates to:
  /// **'Play {title}'**
  String artifactAudioPlay(String title);

  /// Audio player: pause button label.
  ///
  /// In en, this message translates to:
  /// **'Pause {title}'**
  String artifactAudioPause(String title);

  /// Audio player: seek slider label.
  ///
  /// In en, this message translates to:
  /// **'Position in {title}'**
  String artifactAudioSeek(String title);

  /// Audio player: elapsed and total time for assistive technology.
  ///
  /// In en, this message translates to:
  /// **'{elapsed} of {total}'**
  String artifactAudioTime(String elapsed, String total);

  /// Audio player: loading label.
  ///
  /// In en, this message translates to:
  /// **'Loading recording'**
  String get artifactAudioLoading;

  /// Audio player: error message.
  ///
  /// In en, this message translates to:
  /// **'The recording could not be played'**
  String get artifactAudioError;

  /// Artifact page: related artifacts heading.
  ///
  /// In en, this message translates to:
  /// **'Related artifacts'**
  String get artifactRelatedTitle;

  /// Artifact page: how related artifacts are chosen.
  ///
  /// In en, this message translates to:
  /// **'Chosen for a shared proposed category, museum or period.'**
  String get artifactRelatedLead;

  /// Artifact page: previous artifact in catalogue order.
  ///
  /// In en, this message translates to:
  /// **'Previous artifact'**
  String get artifactPrevious;

  /// Artifact page: next artifact in catalogue order.
  ///
  /// In en, this message translates to:
  /// **'Next artifact'**
  String get artifactNext;

  /// Artifact page: position of the artifact in the catalogue.
  ///
  /// In en, this message translates to:
  /// **'Artifact {index} of {count} in catalogue order'**
  String artifactCataloguePosition(String index, String count);

  /// Artifact page: unknown artifact ID.
  ///
  /// In en, this message translates to:
  /// **'Artifact not found'**
  String get artifactNotFoundTitle;

  /// Artifact page: unknown artifact ID explanation.
  ///
  /// In en, this message translates to:
  /// **'No artifact in the collection has the number {id}.'**
  String artifactNotFoundBody(String id);

  /// Artifact page: link back to the collection.
  ///
  /// In en, this message translates to:
  /// **'Browse the collection'**
  String get artifactBrowseCollection;

  /// Collection page: eyebrow above the title.
  ///
  /// In en, this message translates to:
  /// **'The collection'**
  String get collectionEyebrow;

  /// Collection page: main title.
  ///
  /// In en, this message translates to:
  /// **'Artifacts of the collection'**
  String get collectionTitle;

  /// Collection page: lead paragraph under the title.
  ///
  /// In en, this message translates to:
  /// **'Every object as recorded in the museum catalogue. Search, filter and sort; the address of the page follows your view, so it can be bookmarked or shared.'**
  String get collectionLead;

  /// Collection page: shown after the result count when filters are active (e.g. '8 artifacts out of 21').
  ///
  /// In en, this message translates to:
  /// **'out of {total}'**
  String collectionOutOfTotal(int total);

  /// Collection page: search field placeholder.
  ///
  /// In en, this message translates to:
  /// **'Search by name, museum or museum number'**
  String get collectionSearchHint;

  /// Collection filters: category filter label. Categories are proposals, not approved classifications.
  ///
  /// In en, this message translates to:
  /// **'Category (proposed)'**
  String get collectionFilterCategory;

  /// Collection filters: museum filter label.
  ///
  /// In en, this message translates to:
  /// **'Museum'**
  String get collectionFilterMuseum;

  /// Collection filters: city filter label.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get collectionFilterCity;

  /// Collection filters: period filter label.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get collectionFilterPeriod;

  /// Collection filters: sort order label.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get collectionFilterSort;

  /// Collection filters: the option that removes a filter.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get collectionFilterAll;

  /// Sort option: the order of the museum catalogue.
  ///
  /// In en, this message translates to:
  /// **'Catalogue order'**
  String get collectionSortCatalogue;

  /// Sort option: by Arabic name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get collectionSortName;

  /// Sort option: oldest first.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get collectionSortOldest;

  /// Sort option: newest first.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get collectionSortNewest;

  /// Collection page: note shown when sorting by date and some results have no usable date.
  ///
  /// In en, this message translates to:
  /// **'Artifacts without a date that can be ordered are listed last.'**
  String get collectionUndatedLast;

  /// Collection page: group label of the grid/list toggle.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get collectionLayoutLabel;

  /// Collection page: grid layout button.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get collectionLayoutGrid;

  /// Collection page: list layout button.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get collectionLayoutList;

  /// Collection page (mobile): button that opens the filter sheet; count = number of active filters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Filter and sort} other{Filter and sort ({count})}}'**
  String collectionFiltersButton(int count);

  /// Title of the filter sheet.
  ///
  /// In en, this message translates to:
  /// **'Filter and sort'**
  String get collectionFiltersSheetTitle;

  /// Filter sheet: button that applies the filters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No results} =1{Show 1 result} other{Show {count} results}}'**
  String collectionShowResults(int count);

  /// Filter sheet: clears the filters chosen in the sheet.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get collectionResetFilters;

  /// Collection page: label of the row of active filter chips.
  ///
  /// In en, this message translates to:
  /// **'Active filters'**
  String get collectionActiveFilters;

  /// Active filter chip for the search text.
  ///
  /// In en, this message translates to:
  /// **'Search: {text}'**
  String collectionSearchChip(String text);

  /// Tooltip of the remove button of an active filter chip.
  ///
  /// In en, this message translates to:
  /// **'Remove filter: {label}'**
  String collectionRemoveFilter(String label);

  /// Removes every active filter and the search text.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get collectionClearAll;

  /// Collection page: empty state title.
  ///
  /// In en, this message translates to:
  /// **'No artifacts match this view'**
  String get collectionEmptyTitle;

  /// Collection page: empty state message.
  ///
  /// In en, this message translates to:
  /// **'Try other words or remove some filters.'**
  String get collectionEmptyBody;

  /// Collection page: empty state button.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get collectionClearFilters;

  /// Collection page: label of the category chips row.
  ///
  /// In en, this message translates to:
  /// **'Browse by proposed category'**
  String get collectionCategoriesLabel;

  /// Screen-reader label of a filter option and its number of artifacts.
  ///
  /// In en, this message translates to:
  /// **'{label}, {count}'**
  String collectionOptionWithCount(String label, String count);

  /// Collection page: screen-reader heading of the result list.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get collectionResultsHeading;

  /// Categories page: eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesEyebrow;

  /// Categories page: main title.
  ///
  /// In en, this message translates to:
  /// **'Browse by category'**
  String get categoriesTitle;

  /// Categories page: number of categories.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No proposed categories} =1{1 proposed category} other{{count} proposed categories}}'**
  String categoriesSummary(int count);

  /// Categories page: link at the bottom of a category panel.
  ///
  /// In en, this message translates to:
  /// **'View the artifacts'**
  String get categoriesViewArtifacts;

  /// Screen-reader label of a category panel.
  ///
  /// In en, this message translates to:
  /// **'{name}, {count}. Opens the collection filtered by this category.'**
  String categoriesPanelSemantics(String name, String count);

  /// Categories page: label above the sample artifact names of a panel.
  ///
  /// In en, this message translates to:
  /// **'In this category'**
  String get categoriesSamplesLabel;

  /// Categories page (English interface): label of the category's proposed Arabic name.
  ///
  /// In en, this message translates to:
  /// **'Proposed Arabic name'**
  String get categoriesArabicName;

  /// Categories page: empty state.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get categoriesEmptyTitle;

  /// Search page: eyebrow.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchEyebrow;

  /// Search page: main title.
  ///
  /// In en, this message translates to:
  /// **'Search the collection'**
  String get searchTitle;

  /// Search page: placeholder of the large search field.
  ///
  /// In en, this message translates to:
  /// **'Name, museum, museum number, city or period'**
  String get searchFieldHint;

  /// Search page: label of the list of searched fields.
  ///
  /// In en, this message translates to:
  /// **'Searched fields'**
  String get searchFieldsLabel;

  /// Search page: explains the other searched fields and the Arabic-insensitive matching.
  ///
  /// In en, this message translates to:
  /// **'Dates, materials and techniques, places of manufacture or discovery and permanent IDs are searched too. Diacritics and the different forms of hamza are ignored.'**
  String get searchAlsoFields;

  /// Search page: shown while the search field is empty.
  ///
  /// In en, this message translates to:
  /// **'Start typing to search the collection, or choose a suggestion.'**
  String get searchPrompt;

  /// Search page: title of the suggestion chips.
  ///
  /// In en, this message translates to:
  /// **'Suggestions from the collection'**
  String get searchSuggestionsTitle;

  /// Search page: suggestion group.
  ///
  /// In en, this message translates to:
  /// **'Museums'**
  String get searchSuggestMuseums;

  /// Search page: suggestion group.
  ///
  /// In en, this message translates to:
  /// **'Periods'**
  String get searchSuggestPeriods;

  /// Search page: suggestion group of artifact names.
  ///
  /// In en, this message translates to:
  /// **'Artifacts'**
  String get searchSuggestNames;

  /// Screen-reader label of a suggestion chip.
  ///
  /// In en, this message translates to:
  /// **'Search for {text}, {count}'**
  String searchSuggestionSemantics(String text, String count);

  /// Search page: group of results whose name matches.
  ///
  /// In en, this message translates to:
  /// **'Matches in the name'**
  String get searchNameMatches;

  /// Search page: group of results matching other fields.
  ///
  /// In en, this message translates to:
  /// **'Matches in other fields'**
  String get searchOtherMatches;

  /// Search page: which field of a result matched the search.
  ///
  /// In en, this message translates to:
  /// **'Found in: {field}'**
  String searchMatchedIn(String field);

  /// Search page: the permanent artifact ID (ART-0001) as a matched field.
  ///
  /// In en, this message translates to:
  /// **'Permanent ID'**
  String get searchPermanentId;

  /// Search page: no-results title.
  ///
  /// In en, this message translates to:
  /// **'No results for this search'**
  String get searchNoResultsTitle;

  /// Search page: no-results message.
  ///
  /// In en, this message translates to:
  /// **'Check the spelling or try fewer words.'**
  String get searchNoResultsBody;

  /// Search page: opens the collection page with the same search.
  ///
  /// In en, this message translates to:
  /// **'Open in the collection'**
  String get searchOpenInCollection;

  /// Artifact page: heading of the QR code panel.
  ///
  /// In en, this message translates to:
  /// **'Permanent link and QR code'**
  String get artifactQrTitle;

  /// Artifact page: explanation of the QR code.
  ///
  /// In en, this message translates to:
  /// **'Scan the code to open this artifact\'s page. It encodes the permanent address, which stays the same when the content is updated.'**
  String get artifactQrBody;

  /// Artifact page: honest note that the QR code uses the current (preview) origin.
  ///
  /// In en, this message translates to:
  /// **'Preview: the code uses this site\'s current address. The final codes for museum labels are generated after the site is published on its own domain.'**
  String get artifactQrPreviewNote;

  /// Artifact page: screen-reader label of the QR code.
  ///
  /// In en, this message translates to:
  /// **'QR code for {url}'**
  String artifactQrSemantics(String url);

  /// Artifact page: audio guide lead when the artifact has no recording in either language.
  ///
  /// In en, this message translates to:
  /// **'No recordings for this artifact yet. Arabic and English audio guides will be added here as they are supplied.'**
  String get artifactAudioLeadPending;

  /// Page name of the artifact comparison page.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get pageCompare;

  /// Page name of the fullscreen image gallery of an artifact.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get pageGallery;

  /// Page name of the reading mode of an artifact.
  ///
  /// In en, this message translates to:
  /// **'Reading mode'**
  String get pageReading;

  /// Page name of the appearance customisation page.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get pageAppearance;

  /// Button/tooltip that adds an artifact to the comparison selection.
  ///
  /// In en, this message translates to:
  /// **'Add to comparison'**
  String get compareAdd;

  /// Button/tooltip that removes an artifact from the comparison selection.
  ///
  /// In en, this message translates to:
  /// **'Remove from comparison'**
  String get compareRemove;

  /// Confirmation after an artifact is added to the comparison.
  ///
  /// In en, this message translates to:
  /// **'Added to comparison'**
  String get compareAdded;

  /// Confirmation after an artifact is removed from the comparison.
  ///
  /// In en, this message translates to:
  /// **'Removed from comparison'**
  String get compareRemoved;

  /// Shown when the comparison is full.
  ///
  /// In en, this message translates to:
  /// **'You can compare up to {max} artifacts. Remove one to add another.'**
  String compareFull(int max);

  /// Floating comparison tray: number of selected artifacts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 artifact to compare} other{{count} artifacts to compare}}'**
  String compareTrayCount(int count);

  /// Floating comparison tray: button that opens the comparison page.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get compareTrayOpen;

  /// Clears every artifact from the comparison selection.
  ///
  /// In en, this message translates to:
  /// **'Clear comparison'**
  String get compareTrayClear;

  /// Comparison page: title.
  ///
  /// In en, this message translates to:
  /// **'Compare artifacts'**
  String get compareTitle;

  /// Comparison page: lead paragraph.
  ///
  /// In en, this message translates to:
  /// **'Side by side, exactly as recorded in the catalogue. Fields that were not recorded say so.'**
  String get compareLead;

  /// Comparison page: empty state title.
  ///
  /// In en, this message translates to:
  /// **'Nothing to compare yet'**
  String get compareEmptyTitle;

  /// Comparison page: empty state message.
  ///
  /// In en, this message translates to:
  /// **'Choose “Add to comparison” on up to four artifacts to see them side by side.'**
  String get compareEmptyBody;

  /// Comparison page: empty state action.
  ///
  /// In en, this message translates to:
  /// **'Browse the collection'**
  String get compareBrowse;

  /// Comparison page: some IDs in the address are unknown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One selected artifact is not in the collection and is not shown.} other{{count} selected artifacts are not in the collection and are not shown.}}'**
  String compareMissing(int count);

  /// Comparison page: row label for the proposed category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get compareCategory;

  /// Comparison page: link to an artifact's page.
  ///
  /// In en, this message translates to:
  /// **'Open artifact'**
  String get compareOpenArtifact;

  /// Fullscreen gallery: close button.
  ///
  /// In en, this message translates to:
  /// **'Close gallery'**
  String get galleryClose;

  /// Fullscreen gallery: previous image button.
  ///
  /// In en, this message translates to:
  /// **'Previous image'**
  String get galleryPrevious;

  /// Fullscreen gallery: next image button.
  ///
  /// In en, this message translates to:
  /// **'Next image'**
  String get galleryNext;

  /// Fullscreen gallery: position of the current image.
  ///
  /// In en, this message translates to:
  /// **'Image {current} of {total}'**
  String galleryCounter(int current, int total);

  /// Fullscreen gallery: no photographs have been supplied.
  ///
  /// In en, this message translates to:
  /// **'No photographs yet'**
  String get galleryNoImagesTitle;

  /// Fullscreen gallery: explanation when no photographs exist.
  ///
  /// In en, this message translates to:
  /// **'Photographs of this artifact are being prepared. No other picture is shown in their place.'**
  String get galleryNoImagesBody;

  /// Reading mode: close button.
  ///
  /// In en, this message translates to:
  /// **'Close reading mode'**
  String get readingClose;

  /// Reading mode: decrease the text size.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get readingTextSmaller;

  /// Reading mode: increase the text size.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get readingTextLarger;

  /// Reading mode: line spacing control label.
  ///
  /// In en, this message translates to:
  /// **'Line spacing'**
  String get readingLineSpacingLabel;

  /// Reading mode: compact line spacing.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get readingLineSpacingCompact;

  /// Reading mode: comfortable line spacing.
  ///
  /// In en, this message translates to:
  /// **'Comfortable'**
  String get readingLineSpacingComfortable;

  /// Reading mode: airy line spacing.
  ///
  /// In en, this message translates to:
  /// **'Airy'**
  String get readingLineSpacingAiry;

  /// Reading mode: the artifact has no description.
  ///
  /// In en, this message translates to:
  /// **'The catalogue records no description for this artifact.'**
  String get readingNoDescription;

  /// Appearance page: title.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// Appearance page: lead paragraph.
  ///
  /// In en, this message translates to:
  /// **'Choose how the museum looks. Changes apply at once and are kept in this browser.'**
  String get appearanceLead;

  /// Label of the appearance style control.
  ///
  /// In en, this message translates to:
  /// **'Appearance style'**
  String get appearanceStyleLabel;

  /// Appearance style name.
  ///
  /// In en, this message translates to:
  /// **'Natural Calm'**
  String get appearanceStyleNaturalCalm;

  /// Appearance style description.
  ///
  /// In en, this message translates to:
  /// **'Warm ivory, cream and muted sage. Recommended.'**
  String get appearanceStyleNaturalCalmHint;

  /// Appearance style name.
  ///
  /// In en, this message translates to:
  /// **'Soft Minimal'**
  String get appearanceStyleSoftMinimal;

  /// Appearance style description.
  ///
  /// In en, this message translates to:
  /// **'Warm off-white, soft grey and subtle beige.'**
  String get appearanceStyleSoftMinimalHint;

  /// Appearance style name.
  ///
  /// In en, this message translates to:
  /// **'Botanical'**
  String get appearanceStyleBotanical;

  /// Appearance style description.
  ///
  /// In en, this message translates to:
  /// **'Sage green, muted olive and earthy tones.'**
  String get appearanceStyleBotanicalHint;

  /// Appearance style name.
  ///
  /// In en, this message translates to:
  /// **'Warm Heritage'**
  String get appearanceStyleWarmHeritage;

  /// Appearance style description.
  ///
  /// In en, this message translates to:
  /// **'Warm sand, beige and muted terracotta.'**
  String get appearanceStyleWarmHeritageHint;

  /// Appearance style name.
  ///
  /// In en, this message translates to:
  /// **'Midnight Calm'**
  String get appearanceStyleMidnightCalm;

  /// Appearance style description.
  ///
  /// In en, this message translates to:
  /// **'Deep forest green and soft charcoal, always dark.'**
  String get appearanceStyleMidnightCalmHint;

  /// Label of the colour direction control.
  ///
  /// In en, this message translates to:
  /// **'Colour direction'**
  String get appearanceDirectionLabel;

  /// Colour direction: the style's own palette.
  ///
  /// In en, this message translates to:
  /// **'Natural colours'**
  String get appearanceDirectionNatural;

  /// Colour direction: blends the museum's forest green and gold.
  ///
  /// In en, this message translates to:
  /// **'Classic museum colours'**
  String get appearanceDirectionClassic;

  /// Restores the recommended appearance.
  ///
  /// In en, this message translates to:
  /// **'Restore recommended appearance'**
  String get appearanceRestoreRecommended;

  /// Explains why a dark theme is shown with the Midnight Calm style.
  ///
  /// In en, this message translates to:
  /// **'Midnight Calm is always dark. Your theme choice is kept and returns when you pick another style.'**
  String get appearanceForcedDarkStyle;

  /// Explains why a dark theme is shown in Cinematic mode.
  ///
  /// In en, this message translates to:
  /// **'Cinematic mode is always dark. Your theme choice is kept and returns when you pick another mode.'**
  String get appearanceForcedDarkMode;

  /// Link/button that opens the appearance page.
  ///
  /// In en, this message translates to:
  /// **'Customise appearance'**
  String get appearanceOpen;

  /// Label of the accent preset control.
  ///
  /// In en, this message translates to:
  /// **'Accent colour'**
  String get accentLabel;

  /// Accent preset: keep the style's accent.
  ///
  /// In en, this message translates to:
  /// **'Style default'**
  String get accentAuto;

  /// Accent preset name.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get accentSage;

  /// Accent preset name.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get accentForest;

  /// Accent preset name.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get accentGold;

  /// Accent preset name.
  ///
  /// In en, this message translates to:
  /// **'Terracotta'**
  String get accentTerracotta;

  /// Accent preset name.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get accentOlive;

  /// Accent preset name.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get accentSlate;

  /// Label of the background tone control.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get backgroundToneLabel;

  /// Background tone: keep the style's background.
  ///
  /// In en, this message translates to:
  /// **'Style default'**
  String get backgroundToneAuto;

  /// Background tone name.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get backgroundToneWarm;

  /// Background tone name.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get backgroundToneNeutral;

  /// Background tone name.
  ///
  /// In en, this message translates to:
  /// **'Deep'**
  String get backgroundToneDeep;

  /// Label of the surface (glass) tone control.
  ///
  /// In en, this message translates to:
  /// **'Glass colour'**
  String get surfaceToneLabel;

  /// Surface tone name.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get surfaceToneClear;

  /// Surface tone name.
  ///
  /// In en, this message translates to:
  /// **'Pearl'**
  String get surfaceTonePearl;

  /// Surface tone name.
  ///
  /// In en, this message translates to:
  /// **'Tinted'**
  String get surfaceToneTinted;

  /// Label of the glass clarity control.
  ///
  /// In en, this message translates to:
  /// **'Glass transparency'**
  String get glassClarityLabel;

  /// Glass clarity: very transparent, like clean water.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get glassClarityClear;

  /// Glass clarity name.
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get glassClarityBalanced;

  /// Glass clarity: more diffused.
  ///
  /// In en, this message translates to:
  /// **'Frosted'**
  String get glassClarityFrosted;

  /// Label of the glass intensity control.
  ///
  /// In en, this message translates to:
  /// **'Glass reflections'**
  String get glassIntensityLabel;

  /// Glass intensity name.
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get glassIntensitySoft;

  /// Glass intensity name.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get glassIntensityStandard;

  /// Glass intensity name.
  ///
  /// In en, this message translates to:
  /// **'Rich'**
  String get glassIntensityRich;

  /// Label of the high-contrast text switch.
  ///
  /// In en, this message translates to:
  /// **'High-contrast text'**
  String get highContrastTextLabel;

  /// Hint of the high-contrast text switch.
  ///
  /// In en, this message translates to:
  /// **'Darker text by day and brighter text at night, for easier reading.'**
  String get highContrastTextHint;

  /// Label of the text size control.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSizeLabel;

  /// Text size name.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get textSizeSmall;

  /// Text size name.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get textSizeStandard;

  /// Text size name.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// Text size name.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get textSizeExtraLarge;

  /// Label of the image presentation control.
  ///
  /// In en, this message translates to:
  /// **'Image size'**
  String get imagePresentationLabel;

  /// Image presentation: large images balanced with text.
  ///
  /// In en, this message translates to:
  /// **'Large editorial'**
  String get imagePresentationEditorial;

  /// Image presentation: dominant images.
  ///
  /// In en, this message translates to:
  /// **'Very large'**
  String get imagePresentationDominant;

  /// Label of the experience mode selector.
  ///
  /// In en, this message translates to:
  /// **'Experience mode'**
  String get modeLabel;

  /// Experience mode sheet: title.
  ///
  /// In en, this message translates to:
  /// **'How would you like to visit?'**
  String get modeSheetTitle;

  /// Tooltip of the button that opens the experience mode sheet.
  ///
  /// In en, this message translates to:
  /// **'Experience mode: {mode}'**
  String modeButtonTooltip(String mode);

  /// Experience mode name.
  ///
  /// In en, this message translates to:
  /// **'Cinematic'**
  String get modeCinematic;

  /// Experience mode description.
  ///
  /// In en, this message translates to:
  /// **'An immersive dark gallery with large imagery and few distractions.'**
  String get modeCinematicHint;

  /// Experience mode name.
  ///
  /// In en, this message translates to:
  /// **'Classic museum'**
  String get modeClassic;

  /// Experience mode description.
  ///
  /// In en, this message translates to:
  /// **'Warm editorial pages for comfortable reading.'**
  String get modeClassicHint;

  /// Experience mode name.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get modeGallery;

  /// Experience mode description.
  ///
  /// In en, this message translates to:
  /// **'Very large images with minimal text.'**
  String get modeGalleryHint;

  /// Experience mode name.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get modeExplore;

  /// Experience mode description.
  ///
  /// In en, this message translates to:
  /// **'Rich browsing with search, categories and filters.'**
  String get modeExploreHint;

  /// Screen-reader state of the selected experience mode tile.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get modeSelected;

  /// Collection and search pages: placeholder of the search field (the search covers names and descriptions).
  ///
  /// In en, this message translates to:
  /// **'Search names, descriptions, museums or numbers'**
  String get srchHint;

  /// Label of the control choosing which fields the search text is matched against.
  ///
  /// In en, this message translates to:
  /// **'Search in'**
  String get srchScopeLabel;

  /// Search scope: every searchable field.
  ///
  /// In en, this message translates to:
  /// **'All fields'**
  String get srchScopeAll;

  /// Search scope: the artifact name only.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get srchScopeName;

  /// Search scope: the artifact description only.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get srchScopeDescription;

  /// Search scope: the materials and techniques field only.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get srchScopeMaterials;

  /// Active filter chip for search text limited to one field.
  ///
  /// In en, this message translates to:
  /// **'Search: {text} (in {scope})'**
  String srchChipInScope(String text, String scope);

  /// Filter label: dynasty number, parsed mechanically from the catalogue's period/dynasty field.
  ///
  /// In en, this message translates to:
  /// **'Dynasty'**
  String get srchFilterDynasty;

  /// Label of one dynasty filter option (a number parsed from the catalogue text).
  ///
  /// In en, this message translates to:
  /// **'Dynasty {number}'**
  String srchDynastyLabel(int number);

  /// Sort order: name matches first, then description matches, then other fields (catalogue order when there is no search text).
  ///
  /// In en, this message translates to:
  /// **'Best match'**
  String get srchSortRelevance;

  /// Title of the persistent filter sidebar of the collection page (Explore mode, wide windows).
  ///
  /// In en, this message translates to:
  /// **'Refine'**
  String get srchSidebarTitle;

  /// Filter sidebar: number of active filters.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No filters} =1{1 filter} other{{count} filters}}'**
  String srchSidebarActive(int count);

  /// Collection empty state when search text and filters are combined.
  ///
  /// In en, this message translates to:
  /// **'No artifact matches all of these filters together. Remove one of them, or keep only the search text.'**
  String get srchEmptyFilters;

  /// Collection empty state action: removes the filters but keeps the search text.
  ///
  /// In en, this message translates to:
  /// **'Keep the search, remove the filters'**
  String get srchEmptyKeepText;

  /// Empty state action: widens the search scope to every field.
  ///
  /// In en, this message translates to:
  /// **'Search all fields'**
  String get srchEmptyAllFields;

  /// Empty state note shown when a Latin-script query finds nothing.
  ///
  /// In en, this message translates to:
  /// **'The catalogue texts are in the original Arabic. English names of categories and periods (for example “Deities” or “New Kingdom”) are searched too; for other words, try Arabic.'**
  String get srchEmptyArabicNote;

  /// Search page: explains that English category and period names are searchable.
  ///
  /// In en, this message translates to:
  /// **'Category and period names work in English too, for example “Deities” or “New Kingdom”.'**
  String get srchAlsoEnglish;

  /// Search page: heading of the results whose description matches (and whose name does not).
  ///
  /// In en, this message translates to:
  /// **'Found in the description'**
  String get srchDescriptionMatches;

  /// Field label used when a search matched the proposed category name.
  ///
  /// In en, this message translates to:
  /// **'Proposed category'**
  String get srchFieldCategory;

  /// Field label used when a search matched the derived period name.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get srchFieldPeriod;

  /// Search page: opens the collection page with the same search, where filters and sorting are available.
  ///
  /// In en, this message translates to:
  /// **'Filter and sort these results'**
  String get srchRefineInCollection;

  /// Comparison page: switch that highlights the rows whose values differ.
  ///
  /// In en, this message translates to:
  /// **'Highlight differences'**
  String get cmpHighlightDifferences;

  /// Comparison page: number of rows whose values differ between the artifacts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No differing rows} =1{1 row differs} other{{count} rows differ}}'**
  String cmpDifferencesCount(int count);

  /// Screen reader label of a highlighted comparison row.
  ///
  /// In en, this message translates to:
  /// **'{label}: differs'**
  String cmpRowDiffers(String label);

  /// Comparison page: label of the image row.
  ///
  /// In en, this message translates to:
  /// **'Artifact'**
  String get cmpPreviewRow;

  /// Comparison page: the empty slot that opens the artifact picker.
  ///
  /// In en, this message translates to:
  /// **'Add an artifact'**
  String get cmpAddArtifact;

  /// Title of the sheet listing artifacts that can be added to the comparison.
  ///
  /// In en, this message translates to:
  /// **'Add to the comparison'**
  String get cmpAddSheetTitle;

  /// Artifact picker: search field placeholder.
  ///
  /// In en, this message translates to:
  /// **'Find an artifact by name or number'**
  String get cmpAddSearchHint;

  /// Artifact picker: nothing matches.
  ///
  /// In en, this message translates to:
  /// **'No artifact matches this search.'**
  String get cmpAddNoResults;

  /// Artifact picker and comparison page: how many artifacts can still be added (maximum four).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{The comparison is full} =1{1 more can be added} other{{count} more can be added}}'**
  String cmpSlotsLeft(int count);

  /// Comparison page: IDs from the link or the saved selection that are not artifacts of the collection.
  ///
  /// In en, this message translates to:
  /// **'Not in the collection, so not compared: {ids}'**
  String cmpUnknownIds(String ids);

  /// Comparison page: the link has more IDs than can be compared.
  ///
  /// In en, this message translates to:
  /// **'The link names more than {max} artifacts; the first {max} are compared.'**
  String cmpTooMany(int max);

  /// Shown when an artifact without a valid permanent ID is offered to the comparison.
  ///
  /// In en, this message translates to:
  /// **'This artifact cannot be added to the comparison.'**
  String get cmpInvalid;

  /// Comparison page: only one artifact is selected.
  ///
  /// In en, this message translates to:
  /// **'Add at least one more artifact to compare them side by side.'**
  String get cmpOneMore;

  /// Screen reader label of the remove button of one compared artifact.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the comparison'**
  String cmpRemoveNamed(String name);

  /// Comparison page (narrow windows): the table scrolls horizontally.
  ///
  /// In en, this message translates to:
  /// **'Scroll sideways to see every artifact.'**
  String get cmpScrollHint;

  /// Comparison tray: screen reader text for the slot indicator.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} selected'**
  String cmpTraySlots(int count, int max);

  /// Artifact page: action opening the fullscreen gallery.
  ///
  /// In en, this message translates to:
  /// **'View fullscreen'**
  String get artifactViewFullscreen;

  /// Artifact page: tooltip of the stage button opening the current photograph in the fullscreen gallery.
  ///
  /// In en, this message translates to:
  /// **'View photograph {index} fullscreen'**
  String artifactViewPhotoFullscreen(String index);

  /// Artifact page: action opening the reading mode of the artifact.
  ///
  /// In en, this message translates to:
  /// **'Reading mode'**
  String get artifactOpenReading;

  /// Artifact page: accessible label of the group of action buttons.
  ///
  /// In en, this message translates to:
  /// **'Artifact actions'**
  String get artifactActionsLabel;

  /// Artifact page: accessible label of the information panel.
  ///
  /// In en, this message translates to:
  /// **'Artifact information'**
  String get artifactInfoPanelLabel;

  /// Artifact page (Explore mode): how many catalogue fields have a value. Counted from the data; nothing is filled in.
  ///
  /// In en, this message translates to:
  /// **'{recorded} of {total} catalogue fields recorded'**
  String artifactFieldsRecorded(int recorded, int total);

  /// Artifact page (Explore mode): heading of the side panel listing every field.
  ///
  /// In en, this message translates to:
  /// **'Full catalogue entry'**
  String get artifactAllFieldsTitle;

  /// Artifact page (Cinematic mode): hint under the full-bleed stage.
  ///
  /// In en, this message translates to:
  /// **'Scroll for the catalogue entry'**
  String get artifactScrollForDetails;

  /// Fullscreen gallery: zoom in button.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get galleryZoomIn;

  /// Fullscreen gallery: zoom out button.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get galleryZoomOut;

  /// Fullscreen gallery: button restoring the unzoomed view.
  ///
  /// In en, this message translates to:
  /// **'Reset zoom'**
  String get galleryZoomReset;

  /// Fullscreen gallery: current zoom level.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String galleryZoomLevel(int percent);

  /// Fullscreen gallery: accessible label of the thumbnail strip.
  ///
  /// In en, this message translates to:
  /// **'Photographs of the artifact'**
  String get galleryThumbnails;

  /// Fullscreen gallery: a photograph is loading.
  ///
  /// In en, this message translates to:
  /// **'Loading photograph…'**
  String get galleryLoading;

  /// Fullscreen gallery: explanation under the photograph error.
  ///
  /// In en, this message translates to:
  /// **'Check the connection and try again.'**
  String get galleryErrorBody;

  /// Fullscreen gallery: button leaving the gallery for the artifact page.
  ///
  /// In en, this message translates to:
  /// **'Back to the artifact'**
  String get galleryBackToArtifact;

  /// Fullscreen gallery: keyboard shortcuts hint (desktop).
  ///
  /// In en, this message translates to:
  /// **'Arrow keys: previous / next · + −: zoom · Esc: close'**
  String get galleryKeyboardHint;

  /// Reading mode: label of the text size control.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get readingTextSizeLabel;

  /// Reading mode: current reading text size.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String readingTextSizeValue(int percent);

  /// Reading mode: restores the default reading text size.
  ///
  /// In en, this message translates to:
  /// **'Default size'**
  String get readingTextSizeReset;

  /// Reading mode: label of the interface language toggle.
  ///
  /// In en, this message translates to:
  /// **'Interface language'**
  String get readingLanguageLabel;

  /// Reading mode: note that the catalogue text is verbatim.
  ///
  /// In en, this message translates to:
  /// **'Shown exactly as recorded in the museum catalogue.'**
  String get readingSourceNote;

  /// Reading mode: accessible label of the reading settings bar.
  ///
  /// In en, this message translates to:
  /// **'Reading settings'**
  String get readingControlsLabel;

  /// Appearance Studio: eyebrow above the title.
  ///
  /// In en, this message translates to:
  /// **'Visitor preferences'**
  String get apStudioEyebrow;

  /// Appearance Studio: lead paragraph (draft and Apply).
  ///
  /// In en, this message translates to:
  /// **'Try a look and watch it in the live preview. The museum keeps your saved appearance until you choose Apply.'**
  String get apStudioLead;

  /// Appearance Studio: title of the live preview panel.
  ///
  /// In en, this message translates to:
  /// **'Live preview'**
  String get apStudioPreviewTitle;

  /// Appearance Studio: explains that the preview uses the real components.
  ///
  /// In en, this message translates to:
  /// **'Real museum components drawn with the appearance you are trying.'**
  String get apStudioPreviewHint;

  /// Screen-reader label of the live preview.
  ///
  /// In en, this message translates to:
  /// **'Live preview of {style}, {direction}'**
  String apStudioPreviewSemantics(String style, String direction);

  /// Appearance Studio: label of the light/dark/midnight switch of the preview only.
  ///
  /// In en, this message translates to:
  /// **'Preview in'**
  String get apStudioPreviewVariantLabel;

  /// Appearance Studio (phone): expands the live preview.
  ///
  /// In en, this message translates to:
  /// **'Show preview'**
  String get apStudioShowPreview;

  /// Appearance Studio (phone): collapses the live preview.
  ///
  /// In en, this message translates to:
  /// **'Hide preview'**
  String get apStudioHidePreview;

  /// Appearance Studio: applies and saves the draft appearance.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apStudioApply;

  /// Appearance Studio: returns the draft to the saved appearance.
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get apStudioDiscard;

  /// Appearance Studio: the draft differs from the saved appearance.
  ///
  /// In en, this message translates to:
  /// **'Unapplied changes. The museum still shows your saved appearance.'**
  String get apStudioUnsaved;

  /// Appearance Studio: the draft equals the saved appearance.
  ///
  /// In en, this message translates to:
  /// **'The preview shows your saved appearance.'**
  String get apStudioSaved;

  /// Appearance Studio: confirmation after Apply.
  ///
  /// In en, this message translates to:
  /// **'Appearance applied and saved in this browser.'**
  String get apStudioApplied;

  /// Appearance Studio: confirmation after restoring the recommended appearance.
  ///
  /// In en, this message translates to:
  /// **'Recommended appearance restored.'**
  String get apStudioRestored;

  /// Appearance Studio: what the restore button does.
  ///
  /// In en, this message translates to:
  /// **'Restoring applies Natural Calm with natural colours and clear glass at once.'**
  String get apStudioRestoreHint;

  /// Appearance Studio: hint under the colour direction choice.
  ///
  /// In en, this message translates to:
  /// **'Keeps your style and changes its colour family.'**
  String get apStudioDirectionHint;

  /// Appearance Studio: title of the curated colour customisation panel.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get apStudioCustomiseTitle;

  /// Appearance Studio: explains the safe colour constraints.
  ///
  /// In en, this message translates to:
  /// **'Curated choices only. Text contrast is checked and adjusted automatically for every combination.'**
  String get apStudioCustomiseHint;

  /// Appearance Studio: title of the glass panel.
  ///
  /// In en, this message translates to:
  /// **'Liquid glass'**
  String get apStudioGlassTitle;

  /// Appearance Studio: hint of the glass transparency control.
  ///
  /// In en, this message translates to:
  /// **'Clear lets the museum show through like clean water; Frosted diffuses the light more.'**
  String get apStudioClarityHint;

  /// Appearance Studio: hint of the glass reflections control.
  ///
  /// In en, this message translates to:
  /// **'Strength of the rim light and the soft highlights on the glass.'**
  String get apStudioIntensityHint;

  /// Appearance Studio: reduce transparency overrides the glass preferences.
  ///
  /// In en, this message translates to:
  /// **'Reduce transparency is on, so glass is drawn nearly opaque. Turn it off in Settings to see these choices fully.'**
  String get apStudioReduceTransparencyNote;

  /// Appearance Studio: where the theme is chosen; the preview switch is preview-only.
  ///
  /// In en, this message translates to:
  /// **'Light, dark, midnight or system theme is chosen in Settings. The switch above changes the preview only.'**
  String get apStudioThemeNote;

  /// Appearance Studio: link back to the Settings page.
  ///
  /// In en, this message translates to:
  /// **'All settings'**
  String get apStudioBackToSettings;

  /// Live preview: heading of the text sample panel (interface sample, not catalogue content).
  ///
  /// In en, this message translates to:
  /// **'Reading on glass'**
  String get apStudioSampleTitle;

  /// Live preview: body of the text sample panel.
  ///
  /// In en, this message translates to:
  /// **'Text on crystal glass stays readable in every style.'**
  String get apStudioSampleBody;

  /// Live preview: muted text sample.
  ///
  /// In en, this message translates to:
  /// **'Secondary text'**
  String get apStudioSampleMuted;

  /// Live preview: sample primary button.
  ///
  /// In en, this message translates to:
  /// **'View details'**
  String get apStudioSamplePrimary;

  /// Live preview: sample secondary button.
  ///
  /// In en, this message translates to:
  /// **'Save to favourites'**
  String get apStudioSampleSecondary;

  /// Live preview: sample selected chip.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get apStudioSampleChipAll;

  /// Settings: hint of the experience mode group.
  ///
  /// In en, this message translates to:
  /// **'Changes the layouts and the way you browse. Your place in the museum is kept.'**
  String get stgExperienceHint;

  /// Settings: hint of the appearance summary group.
  ///
  /// In en, this message translates to:
  /// **'Five styles, two colour directions, curated colours and liquid-glass preferences, with a live preview.'**
  String get stgAppearanceHint;

  /// Settings: appearance summary, current glass transparency.
  ///
  /// In en, this message translates to:
  /// **'Glass: {clarity}'**
  String stgAppearanceGlass(String clarity);

  /// Settings: appearance summary, current accent colour.
  ///
  /// In en, this message translates to:
  /// **'Accent: {accent}'**
  String stgAppearanceAccent(String accent);

  /// Settings: hint of the large editorial image option.
  ///
  /// In en, this message translates to:
  /// **'Large images balanced with the artifact\'s information.'**
  String get stgImagesHintEditorial;

  /// Settings: hint of the very large image option.
  ///
  /// In en, this message translates to:
  /// **'Images fill most of the screen, with less text around them.'**
  String get stgImagesHintDominant;

  /// Settings: note under the image size control (honest about missing photographs).
  ///
  /// In en, this message translates to:
  /// **'Fullscreen viewing stays available at either size. Photographs are still being prepared, and every image area says so.'**
  String get stgImagesNote;

  /// Settings: hint of the text size control.
  ///
  /// In en, this message translates to:
  /// **'Applies to the whole museum, together with your device\'s text size.'**
  String get stgTextSizeHint;

  /// Settings: reading preferences group title.
  ///
  /// In en, this message translates to:
  /// **'Reading preferences'**
  String get stgReadingTitle;

  /// Settings: hint of the reading preferences group.
  ///
  /// In en, this message translates to:
  /// **'Used by reading mode on artifact pages.'**
  String get stgReadingHint;

  /// Settings: label of the reading text scale slider.
  ///
  /// In en, this message translates to:
  /// **'Reading text size'**
  String get stgReadingScaleLabel;

  /// Settings: value of the reading text scale in percent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String stgReadingScaleValue(int percent);

  /// Settings: sample sentence showing the reading preferences (interface text).
  ///
  /// In en, this message translates to:
  /// **'A comfortable reading width, a clear hierarchy and calm spacing.'**
  String get stgReadingSample;

  /// Settings: button that restores every visitor preference except the language.
  ///
  /// In en, this message translates to:
  /// **'Restore default preferences'**
  String get stgRestoreDefaults;

  /// Settings: confirmation dialog title.
  ///
  /// In en, this message translates to:
  /// **'Restore default preferences?'**
  String get stgRestoreDefaultsTitle;

  /// Settings: confirmation dialog message.
  ///
  /// In en, this message translates to:
  /// **'Experience mode, appearance, theme, image size, text size, reading and accessibility preferences return to their defaults. Your language is kept.'**
  String get stgRestoreDefaultsBody;

  /// Settings: confirmation dialog confirm button.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get stgRestoreDefaultsConfirm;

  /// Settings: confirmation after restoring defaults.
  ///
  /// In en, this message translates to:
  /// **'Default preferences restored.'**
  String get stgRestoreDefaultsDone;

  /// Settings: hint of the high-contrast text switch.
  ///
  /// In en, this message translates to:
  /// **'Raises text contrast to at least 7:1 in every style.'**
  String get stgHighContrastHint;

  /// Accessible name of the three-item primary navigation (Home, Collection, Favorites).
  ///
  /// In en, this message translates to:
  /// **'Main navigation'**
  String get navPrimaryLabel;

  /// Tooltip and accessible name of the top bar button that opens the More menu.
  ///
  /// In en, this message translates to:
  /// **'More pages and settings'**
  String get navMoreTooltip;

  /// Accessible hint of the More button when the current page is one of the More menu's pages.
  ///
  /// In en, this message translates to:
  /// **'Current page: {page}'**
  String navMoreCurrent(String page);

  /// Heading of the More menu group with Search, Categories, Compare and About.
  ///
  /// In en, this message translates to:
  /// **'Explore the museum'**
  String get navMoreExplore;

  /// Heading of the More menu group with Settings, Appearance, experience mode, display options and language.
  ///
  /// In en, this message translates to:
  /// **'Personalize your visit'**
  String get navMorePersonalize;

  /// Tooltip and accessible name of the top bar search button.
  ///
  /// In en, this message translates to:
  /// **'Search the collection'**
  String get navSearchTooltip;

  /// Short label of the period line on an informative artifact card (Explore mode).
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get browseCardPeriodLabel;

  /// Cinematic home: small heading above the artifact shown on the dark stage.
  ///
  /// In en, this message translates to:
  /// **'On the stage'**
  String get browseStageEyebrow;

  /// Cinematic home: button that shows the previous artifact on the stage.
  ///
  /// In en, this message translates to:
  /// **'Previous artifact'**
  String get browseStagePrevious;

  /// Cinematic home: button that shows the next artifact on the stage.
  ///
  /// In en, this message translates to:
  /// **'Next artifact'**
  String get browseStageNext;

  /// Cinematic home: position of the artifact on the stage.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String browseStageCounter(int current, int total);

  /// Cinematic home: button opening the page of the artifact on the stage.
  ///
  /// In en, this message translates to:
  /// **'Open the artifact'**
  String get browseStageOpen;

  /// Cinematic home: hint below the stage.
  ///
  /// In en, this message translates to:
  /// **'Swipe or use the arrow keys to move between artifacts.'**
  String get browseStageHint;

  /// Gallery home: small heading above the wall of images.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get browseWallEyebrow;

  /// Gallery home: title above the wall of images.
  ///
  /// In en, this message translates to:
  /// **'The collection on the wall'**
  String get browseWallTitle;

  /// Gallery home: honest note that the frames are placeholders.
  ///
  /// In en, this message translates to:
  /// **'No photographs have been supplied yet: each frame shows a labelled empty niche, never a stand-in picture.'**
  String get browseWallNote;

  /// Explore home: small heading above the search.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get browseDiscoverEyebrow;

  /// Explore home: main title.
  ///
  /// In en, this message translates to:
  /// **'Discover the collection'**
  String get browseDiscoverTitle;

  /// Explore home: placeholder of the search field.
  ///
  /// In en, this message translates to:
  /// **'Search names, descriptions, museums…'**
  String get browseDiscoverSearchHint;

  /// Explore home: button opening the collection with its filters.
  ///
  /// In en, this message translates to:
  /// **'Advanced search and filters'**
  String get browseDiscoverAdvanced;

  /// Explore home: heading of the category chips.
  ///
  /// In en, this message translates to:
  /// **'Browse by proposed category'**
  String get browseDiscoverCategories;

  /// Explore home: heading of the museum chips.
  ///
  /// In en, this message translates to:
  /// **'Browse by museum'**
  String get browseDiscoverMuseums;

  /// Explore home: heading of the grid of every artifact.
  ///
  /// In en, this message translates to:
  /// **'All artifacts'**
  String get browseDiscoverAll;

  /// Explore home: button that searches the collection for the typed text.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get browseDiscoverSearchAction;

  /// Small eyebrow above the not-found title (the HTTP status of a missing page).
  ///
  /// In en, this message translates to:
  /// **'Error 404'**
  String get glassNotFoundEyebrow;

  /// Explanation on the not-found page, followed by the ways back into the museum.
  ///
  /// In en, this message translates to:
  /// **'The address may be mistyped, or the page may have moved. You can continue from one of these rooms:'**
  String get glassNotFoundLead;

  /// Not-found page action that opens the search page.
  ///
  /// In en, this message translates to:
  /// **'Search the collection'**
  String get glassNotFoundSearch;

  /// Splash screen's explicit call-to-action button; the only way to leave the splash.
  ///
  /// In en, this message translates to:
  /// **'Enter the Museum'**
  String get enterMuseum;

  /// Settings page: runtime mode value once Firebase is configured (Phase 4).
  ///
  /// In en, this message translates to:
  /// **'Connected — Firebase project configured'**
  String get settingsModeValueConnected;

  /// Admin guard: shown while sign-in or the admins/{uid} check is in progress.
  ///
  /// In en, this message translates to:
  /// **'Checking administrator access…'**
  String get adminCheckingAccess;

  /// Admin guard: shown when sign-in state or the admins/{uid} check fails.
  ///
  /// In en, this message translates to:
  /// **'Could not verify administrator access. Check your connection and try again.'**
  String get adminAccessError;

  /// Admin guard: shown when no one is signed in.
  ///
  /// In en, this message translates to:
  /// **'Sign in with an administrator account to continue.'**
  String get adminAccessUnauthenticated;

  /// Admin guard: shown when signed in but admins/{uid} does not exist.
  ///
  /// In en, this message translates to:
  /// **'This account does not have administrator access.'**
  String get adminAccessDenied;

  /// Admin guard: button shown alongside the unauthenticated message, opens the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get adminSignInAction;

  /// Sign-in screen title.
  ///
  /// In en, this message translates to:
  /// **'Administrator sign-in'**
  String get adminSignInTitle;

  /// Sign-in screen subtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with the administrator account created in the Firebase console.'**
  String get adminSignInSubtitle;

  /// Sign-in form: email field label.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get adminSignInEmailLabel;

  /// Sign-in form: password field label.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get adminSignInPasswordLabel;

  /// Sign-in form: email field validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter your email.'**
  String get adminSignInEmailRequired;

  /// Sign-in form: password field validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get adminSignInPasswordRequired;

  /// Sign-in form: submit button.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get adminSignInSubmit;

  /// Sign-in error: Firebase invalid-email.
  ///
  /// In en, this message translates to:
  /// **'That email address is not valid.'**
  String get adminSignInInvalidEmail;

  /// Sign-in error: Firebase user-not-found/wrong-password/invalid-credential.
  ///
  /// In en, this message translates to:
  /// **'Incorrect email or password.'**
  String get adminSignInWrongCredentials;

  /// Sign-in error: Firebase too-many-requests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get adminSignInTooManyRequests;

  /// Sign-in error: Firebase user-disabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled.'**
  String get adminSignInUserDisabled;

  /// Sign-in error: any other failure, never shows the raw Firebase message.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Check your connection and try again.'**
  String get adminSignInGenericError;

  /// Dashboard: sign-out button tooltip.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get adminSignOut;

  /// Dashboard screen title.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get adminDashboardTitle;

  /// Dashboard screen subtitle.
  ///
  /// In en, this message translates to:
  /// **'An overview of the catalog and quick shortcuts.'**
  String get adminDashboardSubtitle;

  /// Dashboard/list: shown when the Firestore stream fails.
  ///
  /// In en, this message translates to:
  /// **'Could not load the catalog. Check your connection and try again.'**
  String get adminDashboardStatsError;

  /// Dashboard stat card label.
  ///
  /// In en, this message translates to:
  /// **'Total artifacts'**
  String get adminStatsTotal;

  /// Dashboard stat card label.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get adminStatsPublished;

  /// Dashboard stat card label.
  ///
  /// In en, this message translates to:
  /// **'Drafts'**
  String get adminStatsDrafts;

  /// Dashboard stat card label: artifacts with no description or no audio in either language.
  ///
  /// In en, this message translates to:
  /// **'Missing content or audio'**
  String get adminStatsNeedsAttention;

  /// Shortcut/button: opens the new-artifact form.
  ///
  /// In en, this message translates to:
  /// **'Add artifact'**
  String get adminAddArtifact;

  /// Shortcut/button and list-screen title: opens the artifact list.
  ///
  /// In en, this message translates to:
  /// **'Manage artifacts'**
  String get adminManageArtifacts;

  /// Dashboard section heading.
  ///
  /// In en, this message translates to:
  /// **'Recently added or modified'**
  String get adminRecentlyUpdated;

  /// Dashboard/list empty state title.
  ///
  /// In en, this message translates to:
  /// **'No artifacts yet'**
  String get adminNoArtifactsYet;

  /// Dashboard/list empty state message.
  ///
  /// In en, this message translates to:
  /// **'Add the first artifact to the catalog to see it here.'**
  String get adminNoArtifactsYetMessage;

  /// Artifact list: search field hint.
  ///
  /// In en, this message translates to:
  /// **'Search by name, category or period'**
  String get adminSearchArtifacts;

  /// Artifact list: publish-state filter chip.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get adminFilterAll;

  /// Artifact list: publish-state filter chip, and the publish-toggle chip's label when published.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get adminFilterPublished;

  /// Artifact list: publish-state filter chip, and the publish-toggle chip's label when a draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get adminFilterDrafts;

  /// Delete confirmation dialog title.
  ///
  /// In en, this message translates to:
  /// **'Delete this artifact?'**
  String get adminDeleteConfirmTitle;

  /// Delete confirmation dialog message.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be permanently deleted. This cannot be undone.'**
  String adminDeleteConfirmMessage(String name);

  /// Delete confirmation dialog confirm button, and the row's delete-icon tooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get adminDeleteConfirmAction;

  /// Editor screen title when editing.
  ///
  /// In en, this message translates to:
  /// **'Edit artifact'**
  String get adminEditArtifact;

  /// Editor screen: shown when the artifact id does not exist.
  ///
  /// In en, this message translates to:
  /// **'This artifact could not be found.'**
  String get adminArtifactNotFound;

  /// Editor screen: shown when create/update fails.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Check your connection and try again.'**
  String get adminArtifactSaveError;

  /// Editor screen: form section heading.
  ///
  /// In en, this message translates to:
  /// **'Artifact details'**
  String get adminArtifactFormFields;

  /// Editor screen: language segment.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get adminLanguageArabic;

  /// Editor screen: language segment.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get adminLanguageEnglish;

  /// Editor screen: category field label.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get adminCategoryLabel;

  /// Editor screen: category field hint.
  ///
  /// In en, this message translates to:
  /// **'e.g. deities, pharaohs, daily life'**
  String get adminCategoryHint;

  /// Editor screen: preview section heading.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get adminArtifactPreview;

  /// Editor screen: preview placeholder when the Arabic name is still empty.
  ///
  /// In en, this message translates to:
  /// **'Untitled artifact'**
  String get adminArtifactPreviewEmptyName;

  /// Editor screen: validation message, the one required field.
  ///
  /// In en, this message translates to:
  /// **'Enter the Arabic name.'**
  String get adminArtifactNameRequired;

  /// Editor screen: save-as-draft button.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get adminSaveDraft;

  /// Editor screen: publish button.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get adminPublish;

  /// Artifact field label (editor form).
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get adminFieldName;

  /// Artifact field label (editor form).
  ///
  /// In en, this message translates to:
  /// **'Current city'**
  String get adminFieldCurrentCity;

  /// Artifact field label (editor form).
  ///
  /// In en, this message translates to:
  /// **'Museum'**
  String get adminFieldMuseum;

  /// Artifact field label (editor form).
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get adminFieldDate;

  /// Artifact field label (editor form).
  ///
  /// In en, this message translates to:
  /// **'Museum number'**
  String get adminFieldMuseumNumber;

  /// Artifact field label (editor form).
  ///
  /// In en, this message translates to:
  /// **'Materials and techniques'**
  String get adminFieldMaterialsTechniques;

  /// Artifact field label (editor form).
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get adminFieldDimensions;

  /// Artifact field label (editor form).
  ///
  /// In en, this message translates to:
  /// **'Period / dynasty'**
  String get adminFieldPeriodDynasty;

  /// Artifact field label (editor form).
  ///
  /// In en, this message translates to:
  /// **'Provenance'**
  String get adminFieldProvenance;

  /// Artifact field label (editor form).
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get adminFieldDescription;

  /// Editor form: heading of the audio-attachment section.
  ///
  /// In en, this message translates to:
  /// **'Audio guide'**
  String get adminAudioSectionTitle;

  /// Editor form: shown instead of the audio controls while adding a brand-new artifact that has not been saved yet.
  ///
  /// In en, this message translates to:
  /// **'Save this artifact first to attach audio recordings.'**
  String get adminAudioUnavailableBeforeSave;

  /// Audio editor: shown when this language already has an attached recording.
  ///
  /// In en, this message translates to:
  /// **'A recording is attached.'**
  String get adminAudioAttached;

  /// Audio editor: delete the attached recording (after confirmation).
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get adminAudioDelete;

  /// Audio editor: confirmation dialog title before deleting an attached recording.
  ///
  /// In en, this message translates to:
  /// **'Delete this recording?'**
  String get adminAudioDeleteConfirmTitle;

  /// Audio editor: confirmation dialog body before deleting an attached recording.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone. The audio guide for this language will be removed from the artifact.'**
  String get adminAudioDeleteConfirmMessage;

  /// Audio editor: start recording from the microphone.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get adminAudioRecordStart;

  /// Audio editor: pause an in-progress recording.
  ///
  /// In en, this message translates to:
  /// **'Pause recording'**
  String get adminAudioRecordPause;

  /// Audio editor: resume a paused recording.
  ///
  /// In en, this message translates to:
  /// **'Resume recording'**
  String get adminAudioRecordResume;

  /// Audio editor: stop and finalize the recording.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get adminAudioRecordStop;

  /// Audio editor: status label shown while recording is in progress.
  ///
  /// In en, this message translates to:
  /// **'Recording…'**
  String get adminAudioRecording;

  /// Audio editor: label of a just-recorded, not-yet-saved clip.
  ///
  /// In en, this message translates to:
  /// **'New recording'**
  String get adminAudioRecordedClip;

  /// Audio editor: discard the staged clip and record again.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get adminAudioRetake;

  /// Audio editor: play/pause the staged (not-yet-saved) clip.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get adminAudioPreview;

  /// Audio editor: attach the staged clip to the artifact.
  ///
  /// In en, this message translates to:
  /// **'Save audio'**
  String get adminAudioSave;

  /// Audio editor: pick an existing MP3/M4A/WAV file instead of recording.
  ///
  /// In en, this message translates to:
  /// **'Upload file'**
  String get adminAudioUploadFile;

  /// Audio editor: microphone permission error.
  ///
  /// In en, this message translates to:
  /// **'Microphone access was denied. Allow microphone access to record.'**
  String get adminAudioMicPermissionDenied;

  /// Audio editor: generic recording/save failure.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong with the recording. Please try again.'**
  String get adminAudioRecordingFailed;

  /// Audio editor: preview playback failure.
  ///
  /// In en, this message translates to:
  /// **'Could not play this clip.'**
  String get adminAudioPreviewFailed;

  /// Audio editor: file-picker size validation error.
  ///
  /// In en, this message translates to:
  /// **'This file is too large (max 20 MB).'**
  String get adminAudioFileTooLarge;

  /// Audio editor: file-picker format validation error.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file format. Use MP3, M4A or WAV.'**
  String get adminAudioUnsupportedFormat;

  /// Audio editor: shown when AudioStorageService has no real provider configured yet.
  ///
  /// In en, this message translates to:
  /// **'Audio storage is not set up yet. This will work once a storage provider is approved.'**
  String get adminAudioStorageNotConfigured;

  /// Audio player: stop button label (stops and returns to the start).
  ///
  /// In en, this message translates to:
  /// **'Stop {title}'**
  String artifactAudioStop(String title);

  /// Explore page: eyebrow above the title.
  ///
  /// In en, this message translates to:
  /// **'External collection'**
  String get exploreEyebrow;

  /// Explore page: title.
  ///
  /// In en, this message translates to:
  /// **'Egyptian art at The Met'**
  String get exploreTitle;

  /// Explore page: lead paragraph.
  ///
  /// In en, this message translates to:
  /// **'Discover Egyptian objects held by The Metropolitan Museum of Art in New York, loaded live from its public collection API.'**
  String get exploreLead;

  /// Explore pages: notice that the content is external and unverified.
  ///
  /// In en, this message translates to:
  /// **'External source: The Metropolitan Museum of Art Collection API. These objects are not part of the faculty museum\'s collection and are not verified by it.'**
  String get exploreSourceNotice;

  /// Explore pages: notice that the API content is English only.
  ///
  /// In en, this message translates to:
  /// **'Object details are shown in English, as published by the source.'**
  String get exploreEnglishOnlyNotice;

  /// Explore page: search field placeholder.
  ///
  /// In en, this message translates to:
  /// **'Search Egyptian art at The Met'**
  String get exploreSearchHint;

  /// Explore page: number of objects shown.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total} objects'**
  String exploreResultsCount(int shown, int total);

  /// Explore page: accessible label of the first-page loading indicator.
  ///
  /// In en, this message translates to:
  /// **'Loading objects from The Met'**
  String get exploreLoading;

  /// Explore page: empty result title.
  ///
  /// In en, this message translates to:
  /// **'No objects found'**
  String get exploreEmptyTitle;

  /// Explore page: empty result message.
  ///
  /// In en, this message translates to:
  /// **'The Met\'s Egyptian collection has no photographed object matching “{query}”. Try another word.'**
  String exploreEmptyBody(String query);

  /// Explore page: empty result message without a search.
  ///
  /// In en, this message translates to:
  /// **'The Met returned no objects. Try again later.'**
  String get exploreEmptyAllBody;

  /// Explore pages: network error title.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get exploreErrorNoConnectionTitle;

  /// Explore pages: network error message.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again. The faculty museum\'s own collection keeps working offline.'**
  String get exploreErrorNoConnectionBody;

  /// Explore pages: connection timeout title.
  ///
  /// In en, this message translates to:
  /// **'The connection timed out'**
  String get exploreErrorConnectionTimeoutTitle;

  /// Explore pages: connection timeout message.
  ///
  /// In en, this message translates to:
  /// **'The Met\'s server could not be reached in time. Try again in a moment.'**
  String get exploreErrorConnectionTimeoutBody;

  /// Explore pages: receive timeout title.
  ///
  /// In en, this message translates to:
  /// **'The answer took too long'**
  String get exploreErrorReceiveTimeoutTitle;

  /// Explore pages: receive timeout message.
  ///
  /// In en, this message translates to:
  /// **'The server started answering but did not finish in time. Your connection may be slow.'**
  String get exploreErrorReceiveTimeoutBody;

  /// Explore pages: server error title.
  ///
  /// In en, this message translates to:
  /// **'The Met\'s server returned an error'**
  String get exploreErrorServerTitle;

  /// Explore pages: server error message.
  ///
  /// In en, this message translates to:
  /// **'The request failed with HTTP status {code}. The problem is on the server\'s side; try again later.'**
  String exploreErrorServerBody(String code);

  /// Explore details: the Met has no object with this ID.
  ///
  /// In en, this message translates to:
  /// **'Object not found'**
  String get exploreErrorNotFoundTitle;

  /// Explore details: not found message.
  ///
  /// In en, this message translates to:
  /// **'The Met has no object with this number.'**
  String get exploreErrorNotFoundBody;

  /// Explore pages: malformed response title.
  ///
  /// In en, this message translates to:
  /// **'Unexpected answer'**
  String get exploreErrorInvalidDataTitle;

  /// Explore pages: malformed response message.
  ///
  /// In en, this message translates to:
  /// **'The server\'s answer could not be read. Try again later.'**
  String get exploreErrorInvalidDataBody;

  /// Explore pages: unknown error title.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get exploreErrorUnexpectedTitle;

  /// Explore pages: unknown error message.
  ///
  /// In en, this message translates to:
  /// **'The objects could not be loaded. Try again.'**
  String get exploreErrorUnexpectedBody;

  /// Explore page: load more button.
  ///
  /// In en, this message translates to:
  /// **'Load more objects'**
  String get exploreLoadMore;

  /// Explore page: shown after the last page.
  ///
  /// In en, this message translates to:
  /// **'You have seen every matching object.'**
  String get exploreEndOfResults;

  /// Explore pages: object without a title.
  ///
  /// In en, this message translates to:
  /// **'Untitled object'**
  String get exploreUntitled;

  /// Explore pages: object without a photograph.
  ///
  /// In en, this message translates to:
  /// **'No photograph published'**
  String get exploreNoImage;

  /// Explore page: accessible label of an object card.
  ///
  /// In en, this message translates to:
  /// **'Open {title}'**
  String exploreOpenArtwork(String title);

  /// Explore details: back button.
  ///
  /// In en, this message translates to:
  /// **'Back to Egyptian art at The Met'**
  String get exploreBackToList;

  /// Explore details: field label.
  ///
  /// In en, this message translates to:
  /// **'Object type'**
  String get exploreFieldObjectName;

  /// Explore details: field label.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get exploreFieldDate;

  /// Explore details: field label.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get exploreFieldPeriod;

  /// Explore details: field label.
  ///
  /// In en, this message translates to:
  /// **'Dynasty'**
  String get exploreFieldDynasty;

  /// Explore details: field label.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get exploreFieldMedium;

  /// Explore details: field label.
  ///
  /// In en, this message translates to:
  /// **'Dimensions'**
  String get exploreFieldDimensions;

  /// Explore details: field label.
  ///
  /// In en, this message translates to:
  /// **'Find-place'**
  String get exploreFieldFindspot;

  /// Explore details: field label.
  ///
  /// In en, this message translates to:
  /// **'Credit line'**
  String get exploreFieldCredit;

  /// Explore details: field label.
  ///
  /// In en, this message translates to:
  /// **'Accession number'**
  String get exploreFieldAccession;

  /// Explore details: field label of the source URL.
  ///
  /// In en, this message translates to:
  /// **'Object page at The Met'**
  String get exploreFieldSourcePage;

  /// Explore details: the Met marks the image as public domain.
  ///
  /// In en, this message translates to:
  /// **'Public domain image'**
  String get explorePublicDomain;

  /// Explore details: heading of the photograph strip.
  ///
  /// In en, this message translates to:
  /// **'Photographs'**
  String get explorePhotographs;

  /// Explore details: photograph thumbnail label.
  ///
  /// In en, this message translates to:
  /// **'Show photograph {index} of {count}'**
  String exploreShowPhotograph(int index, int count);

  /// Sign-in form: password shorter than Firebase's minimum.
  ///
  /// In en, this message translates to:
  /// **'A password has at least {min} characters.'**
  String adminSignInPasswordTooShort(int min);

  /// About page only, at the very bottom: a quiet link to the administrator sign-in screen. Not shown anywhere else in the public site.
  ///
  /// In en, this message translates to:
  /// **'Admin Login'**
  String get aboutAdminLoginLabel;

  /// About page: official text of the Introduction chapter, supplied by the Faculty of Arts.
  ///
  /// In en, this message translates to:
  /// **'The Educational Archaeology Museum at the Faculty of Arts, Kafr El-Sheikh University, stands as a scientific and cultural landmark reflecting the depth of human history and the grandeur of successive civilizations. It houses archaeological pieces that reflect the richness and diversity of our cultural heritage, forming a window of knowledge that links the present to the roots of the past, and embodying the value of antiquities as a living witness to human creativity across the ages.'**
  String get aboutChapterIntroductionBody;

  /// About page: official text of the Mission chapter, supplied by the Faculty of Arts.
  ///
  /// In en, this message translates to:
  /// **'The museum seeks to instil archaeological and cultural awareness, safeguard humanity\'s heritage, and highlight its historical and cultural value, through an educational experience that bridges the authenticity of the past with the demands of scientific research — helping to prepare a generation conscious of the importance of preserving cultural identity.'**
  String get aboutChapterMissionBody;

  /// About page: official text of the Educational importance chapter, supplied by the Faculty of Arts.
  ///
  /// In en, this message translates to:
  /// **'The museum\'s educational importance stems from its role in turning theoretical knowledge into a rich, hands-on scientific experience, allowing students to study archaeological pieces, learn their artistic and historical characteristics, and develop skills of observation, analysis and research — all of which raises the quality of education and the academic standard.'**
  String get aboutChapterEducationBody;

  /// About page: official text of the Faculty and university chapter, supplied by the Faculty of Arts.
  ///
  /// In en, this message translates to:
  /// **'Kafr El-Sheikh University is one of the distinguished educational institutions striving for excellence in education, scientific research and community service. The Faculty of Arts stands as a beacon of the humanities and cultural sciences, contributing to building cultural and intellectual awareness and preparing scholars capable of studying and preserving history and heritage. The Archaeology Museum at the faculty reflects this role, serving as a link between academic knowledge and the civilizational evidence that preserves the memory of the past for generations to come.'**
  String get aboutChapterFacultyBody;

  /// About page: overview section, lead statement supplied by the Faculty of Arts (replaces the former unsupplied pull-quote placeholder).
  ///
  /// In en, this message translates to:
  /// **'The Educational Archaeology Museum at the Faculty of Arts, Kafr El-Sheikh University, is an academic and training laboratory belonging to the Faculty\'s Department of Archaeology — not a tourist museum open to the public daily.'**
  String get aboutOverviewLead;

  /// About page: overview section, label of the core-idea fact.
  ///
  /// In en, this message translates to:
  /// **'The core idea'**
  String get aboutOverviewIdeaTitle;

  /// About page: overview section, body of the core-idea fact.
  ///
  /// In en, this message translates to:
  /// **'It was designed as a bridge between theoretical study and practical application for archaeology students, training them to read inscriptions, classify artefacts, and understand museum display methods.'**
  String get aboutOverviewIdeaBody;

  /// About page: overview section, label of the founding/development fact.
  ///
  /// In en, this message translates to:
  /// **'Founding and development'**
  String get aboutOverviewHistoryTitle;

  /// About page: overview section, body of the founding/development fact.
  ///
  /// In en, this message translates to:
  /// **'It first opened in August 2014, then was reopened and redeveloped in March 2022 in the presence of governorate and university leadership, and receives faculty students as well as university delegations and visitors.'**
  String get aboutOverviewHistoryBody;

  /// About page: overview section, label of the historical-content fact.
  ///
  /// In en, this message translates to:
  /// **'Historical content'**
  String get aboutOverviewContentTitle;

  /// About page: overview section, body of the historical-content fact.
  ///
  /// In en, this message translates to:
  /// **'It houses educational archaeological models and artefacts spanning various periods of Egyptian history — the Ancient Egyptian, Greco-Roman, and Islamic eras — helping students draw historical and artistic comparisons.'**
  String get aboutOverviewContentBody;

  /// About page: overview section, label of the location fact.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get aboutOverviewLocationTitle;

  /// About page: overview section, body of the location fact.
  ///
  /// In en, this message translates to:
  /// **'It is located inside the Faculty of Arts building on the Kafr El-Sheikh University campus.'**
  String get aboutOverviewLocationBody;

  /// About page: overview section, label of the visitor note.
  ///
  /// In en, this message translates to:
  /// **'A note for visitors'**
  String get aboutOverviewNoteTitle;

  /// About page: overview section, body of the visitor note.
  ///
  /// In en, this message translates to:
  /// **'The museum is educational and primarily intended for students and academic purposes; external visits require prior coordination with the Faculty administration and the Department of Archaeology.'**
  String get aboutOverviewNoteBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
