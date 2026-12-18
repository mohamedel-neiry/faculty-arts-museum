// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Archaeology Educational Museum';

  @override
  String get institutionName => 'Faculty of Arts — Kafr El-Sheikh University';

  @override
  String get foundationHeadline => 'Development preview — Phases 1 and 2';

  @override
  String get foundationIntro =>
      'A temporary start screen for reviewing the application foundation and the design system. The public pages are built from Phase 3.';

  @override
  String get previewModeTitle => 'Local preview mode';

  @override
  String get previewModeBody =>
      'Firebase is not configured yet. Sign-in and the dashboard are built in later phases (4 and 5); they do not exist in this preview.';

  @override
  String get languageLabel => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get themeLabel => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light Museum Glass';

  @override
  String get themeDark => 'Dark Museum Glass';

  @override
  String get themeMidnight => 'Midnight Glass';

  @override
  String get renderingSamplesTitle => 'Arabic rendering check';

  @override
  String get renderingSamplesNote =>
      'Exact strings from the artifact data: diacritics, shadda, tanween and a mixed-direction date.';

  @override
  String sampleSource(String workingId) {
    return 'Source: $workingId';
  }

  @override
  String get plannedPagesTitle => 'Planned pages (route skeleton)';

  @override
  String get pageCollection => 'Collection';

  @override
  String get pageArtifact => 'Artifact details';

  @override
  String get pageCategories => 'Categories';

  @override
  String get pageSearch => 'Search';

  @override
  String get pageFavorites => 'Favorites';

  @override
  String get pageAbout => 'About the museum';

  @override
  String get pageExplore => 'Explore more';

  @override
  String get pageSettings => 'Settings';

  @override
  String plannedInPhase(int phase) {
    return 'Planned for Phase $phase';
  }

  @override
  String placeholderBody(int phase) {
    return 'This page is not built yet. It is scheduled for Phase $phase of the development plan.';
  }

  @override
  String artifactIdValue(String artifactId) {
    return 'Permanent ID: $artifactId';
  }

  @override
  String get backToStart => 'Back to start';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String notFoundBody(String path) {
    return 'No page exists at $path.';
  }

  @override
  String get loadingLabel => 'Loading';

  @override
  String get retry => 'Try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get done => 'Done';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get languageShortArabic => 'ع';

  @override
  String get languageShortEnglish => 'EN';

  @override
  String get displayOptions => 'Display options';

  @override
  String copiedValue(String value) {
    return 'Copied $value';
  }

  @override
  String get stateOn => 'On';

  @override
  String get stateOff => 'Off';

  @override
  String get reduceMotionLabel => 'Reduce motion';

  @override
  String get reduceMotionHint => 'Replace movement with short fades';

  @override
  String get reduceTransparencyLabel => 'Reduce transparency';

  @override
  String get reduceTransparencyHint =>
      'Solid glass without blur — lighter on older devices';

  @override
  String get systemReducedMotion =>
      'Your device asks for reduced motion, so movement stays reduced.';

  @override
  String get themeShortSystem => 'System';

  @override
  String get themeShortLight => 'Light';

  @override
  String get themeShortDark => 'Dark';

  @override
  String get themeShortMidnight => 'Midnight';

  @override
  String get splashSecondaryLine =>
      'المتحف التعليمي لقسم الآثار · جامعة كفر الشيخ';

  @override
  String get skipIntro => 'Skip';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingStart => 'Begin the tour';

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboarding1Title => 'Discover Egyptian heritage';

  @override
  String get onboarding1Body =>
      'A curated selection of Egyptian artifacts, documented exactly as their sources record them and presented with academic care.';

  @override
  String get onboarding2Title => 'Explore archaeological artifacts';

  @override
  String get onboarding2Body =>
      'Browse the collection by category, museum and period, and read each object\'s details as its source documents them.';

  @override
  String get onboardingPreviewModel => 'Preview model';

  @override
  String get reviewToolsTitle => 'Phase 2 review';

  @override
  String get reviewToolsBody =>
      'The design system preview and the introduction screens, for the Phase 2 design review.';

  @override
  String get openDesignSystem => 'Open the design system';

  @override
  String get replayIntroduction => 'Replay the introduction';

  @override
  String get dsTitle => 'Design system';

  @override
  String get dsVersion => 'The Vitrine · Phase 2';

  @override
  String get dsSectionFoundations => 'Foundations';

  @override
  String get dsSectionComponents => 'Components';

  @override
  String get dsSectionMotion => 'Motion';

  @override
  String get dsFoundationsEyebrow => 'Visual foundations';

  @override
  String get dsFoundationsTitle => 'The architecture of the vitrine';

  @override
  String get dsFoundationsIntro =>
      'Colour, type, natural architectural glass and spacing: the visual identity of the Archaeology Educational Museum.';

  @override
  String get dsPaletteEyebrow => 'Colour identity';

  @override
  String get dsPaletteTitle => 'Colour palette';

  @override
  String get dsPaletteHint =>
      'Select a colour to copy its code. The badge shows the contrast of the best text colour on it.';

  @override
  String get colorDeepGreen => 'Deep museum green';

  @override
  String get colorDarkGreen => 'Dark green';

  @override
  String get colorGold => 'Muted antique gold';

  @override
  String get colorSand => 'Warm sand';

  @override
  String get colorIvory => 'Museum ivory';

  @override
  String get colorBrown => 'Ancient brown';

  @override
  String get colorDeepGreenRole => 'Brand and primary actions';

  @override
  String get colorDarkGreenRole => 'Text and the evening gallery';

  @override
  String get colorGoldRole => 'Accents, under 5 % of a screen';

  @override
  String get colorSandRole => 'Light pools and warm surfaces';

  @override
  String get colorIvoryRole => 'Daylight gallery, text on dark';

  @override
  String get colorBrownRole => 'Secondary text and warm shadows';

  @override
  String get contrastFail => 'Below AA';

  @override
  String get contrastLargeOnly => 'AA large';

  @override
  String get dsContrastEyebrow => 'Accessibility';

  @override
  String get dsContrastTitle => 'Live contrast checks';

  @override
  String get dsContrastIntro =>
      'Computed from the active theme. WCAG 2.2 asks for 4.5:1 for text and 3:1 for large text and icons.';

  @override
  String get contrastBodyText => 'Body text on the page';

  @override
  String get contrastMutedText => 'Secondary text on the page';

  @override
  String get contrastAccent => 'Gold eyebrow on the page';

  @override
  String get contrastPrimaryButton => 'Primary button label';

  @override
  String get contrastGlassText => 'Body text on regular glass';

  @override
  String get dsTypeEyebrow => 'Arabic and Latin type';

  @override
  String get dsTypeTitle => 'Typography';

  @override
  String get typeSampleHeadline => 'Section title';

  @override
  String get typeSampleBody =>
      'A sample paragraph that shows the body size, the line height and the reading measure.';

  @override
  String get typeSampleCaption => 'Caption';

  @override
  String get typeDiacriticsTitle =>
      'Diacritics and mixed direction — exact strings from the artifact data';

  @override
  String get dsGlassEyebrow => 'Depth and translucency';

  @override
  String get dsGlassTitle => 'Glass levels';

  @override
  String get glassSubtle => 'Subtle';

  @override
  String get glassRegular => 'Regular';

  @override
  String get glassElevated => 'Elevated';

  @override
  String get glassSubtleUse => 'Inline panels and grouped controls';

  @override
  String get glassRegularUse => 'Cards';

  @override
  String get glassElevatedUse => 'Navigation, dialogs and sheets';

  @override
  String glassSpec(int fill, int blur) {
    return 'Fill $fill % · blur $blur';
  }

  @override
  String get glassReducedNote =>
      'Transparency is reduced: glass is drawn solid, without blur.';

  @override
  String get dsSpaceEyebrow => 'Geometric rhythm';

  @override
  String get dsSpaceTitle => 'Spacing, radii and breakpoints';

  @override
  String get spacingScale => 'Spacing scale (px)';

  @override
  String get radiusScale => 'Corner radii';

  @override
  String get radiusUse8 => 'Chips, small controls';

  @override
  String get radiusUse12 => 'Icon tiles';

  @override
  String get radiusUse16 => 'Buttons, fields';

  @override
  String get radiusUse24 => 'Cards';

  @override
  String get radiusUse32 => 'Panels, sheets, 3D stage';

  @override
  String get radiusUseFull => 'Pills, icon buttons';

  @override
  String get breakpointsTitle => 'Breakpoints';

  @override
  String get windowMobile => 'Mobile';

  @override
  String get windowTablet => 'Tablet';

  @override
  String get windowLaptop => 'Laptop';

  @override
  String get windowDesktop => 'Desktop';

  @override
  String currentWindow(String name, int width) {
    return 'Current window: $name · $width px';
  }

  @override
  String get dsComponentsEyebrow => 'Interface components';

  @override
  String get dsComponentsTitle => 'Components';

  @override
  String get dsComponentsIntro =>
      'Every component below is live: try it with the mouse, touch and keyboard.';

  @override
  String get compButtons => 'Buttons';

  @override
  String get btnPrimary => 'Primary action';

  @override
  String get btnSecondary => 'Secondary action';

  @override
  String get btnQuiet => 'Quiet action';

  @override
  String get btnDisabled => 'Unavailable';

  @override
  String get btnLoading => 'Run a demo task';

  @override
  String get btnDestructive => 'Reset';

  @override
  String get iconButtonsLabel => 'Icon buttons';

  @override
  String actionTriggered(String label) {
    return 'Demo: “$label” pressed. This specimen performs no action.';
  }

  @override
  String get savedMessage => 'Demo task finished: nothing was saved.';

  @override
  String get tipZoomIn => 'Zoom in';

  @override
  String get tipZoomOut => 'Zoom out';

  @override
  String get tipResetView => 'Reset view';

  @override
  String get tipFullscreen => 'Full screen';

  @override
  String get tipExitFullscreen => 'Exit full screen';

  @override
  String get tipAutoRotate => 'Auto-rotate';

  @override
  String get compCards => 'Cards';

  @override
  String get cardInteractiveTitle => 'Interactive card';

  @override
  String get cardInteractiveBody =>
      'Hover, focus or press it: the card lifts gently.';

  @override
  String get cardStaticTitle => 'Static card';

  @override
  String get cardStaticBody => 'For grouped content without an action.';

  @override
  String get compDashboard => 'Dashboard cards';

  @override
  String get metricThemes => 'Visual themes';

  @override
  String get metricComponents => 'Glass components';

  @override
  String get metricBreakpoints => 'Layout breakpoints';

  @override
  String get metricCaption => 'Counted from this design system';

  @override
  String get compNavigation => 'Navigation';

  @override
  String get navigationNote =>
      'Demo: the bottom bar is used on mobile; tablets and computers use the side rail of this page.';

  @override
  String get navHome => 'Home';

  @override
  String get compInputs => 'Search and selection';

  @override
  String get searchHint => 'Search the examples';

  @override
  String searchEcho(String query) {
    return 'You typed: $query';
  }

  @override
  String get sortLabel => 'Sort by';

  @override
  String get sortNewest => 'Newest first';

  @override
  String get sortOldest => 'Oldest first';

  @override
  String get sortAlphabetical => 'Alphabetical';

  @override
  String get compForm => 'Form elements';

  @override
  String get formDemoNote => 'Demonstration form — nothing is sent or stored.';

  @override
  String get formNameLabel => 'Full name';

  @override
  String get formNameHint => 'Your name';

  @override
  String get formNameRequired => 'Please enter your name.';

  @override
  String get formNameTooShort => 'The name needs at least 2 characters.';

  @override
  String get formEmailLabel => 'E-mail';

  @override
  String get formEmailHelper =>
      'Example helper text: this demo form sends nothing.';

  @override
  String get formEmailInvalid => 'Enter a valid e-mail address.';

  @override
  String get formTopicLabel => 'Topic';

  @override
  String get formTopicHint => 'Choose a topic';

  @override
  String get formTopicResearch => 'Example option 1';

  @override
  String get formTopicEducation => 'Example option 2';

  @override
  String get formTopicOther => 'Other';

  @override
  String get formTopicRequired => 'Choose a topic.';

  @override
  String get formGroupVisit => 'Group visit';

  @override
  String get formAgree => 'I confirm this example checkbox';

  @override
  String get formAgreeRequired =>
      'Please confirm that you have read the guidelines.';

  @override
  String get formSubmit => 'Check the form';

  @override
  String get formReset => 'Clear';

  @override
  String get formSuccessTitle => 'The form is valid';

  @override
  String get formSuccessBody =>
      'All fields passed validation. Nothing was sent.';

  @override
  String get compSettings => 'Settings tiles';

  @override
  String get settingsTilesNote =>
      'These tiles change the real settings of this browser.';

  @override
  String get compOverlays => 'Dialogs and sheets';

  @override
  String get openDialog => 'Open dialog';

  @override
  String get openConfirm => 'Open confirmation';

  @override
  String get openSheet => 'Open bottom sheet';

  @override
  String get dialogDemoTitle => 'About this dialog';

  @override
  String get dialogDemoBody =>
      'Dialogs blur and dim the page behind them. Press Escape or select outside the dialog to close it.';

  @override
  String get confirmDemoTitle => 'Reset display settings?';

  @override
  String get confirmDemoBody =>
      'Theme, motion and transparency return to their defaults. The language is kept.';

  @override
  String get confirmResultYes => 'Display settings were reset.';

  @override
  String get confirmResultNo => 'Nothing was changed.';

  @override
  String get compHeaders => 'Section header';

  @override
  String get headerSampleEyebrow => 'Eyebrow';

  @override
  String get headerSampleSubtitle =>
      'An optional subtitle explains the section in one or two lines.';

  @override
  String get compStates => 'Feedback states';

  @override
  String get stateLoading => 'Loading';

  @override
  String get stateSkeleton => 'Skeleton';

  @override
  String get stateEmptyTitle => 'No results';

  @override
  String get stateEmptyBody => 'Try a different search or clear the filters.';

  @override
  String get stateErrorTitle => 'Connection failed';

  @override
  String get stateErrorBody =>
      'A demonstration error. Try again to see the recovery.';

  @override
  String get stateSuccessTitle => 'Completed';

  @override
  String get stateSuccessBody => 'The action finished successfully.';

  @override
  String get dsMotionEyebrow => 'Movement';

  @override
  String get dsMotionTitle => 'Motion';

  @override
  String get dsMotionIntro =>
      'Calm, purposeful movement. With reduced motion, movement becomes short fades.';

  @override
  String get motionStatusTitle => 'Reduced motion';

  @override
  String motionDeviceSetting(String state) {
    return 'Device setting: $state';
  }

  @override
  String get motionEffectiveOn => 'Movement is reduced now.';

  @override
  String get motionEffectiveOff => 'Full motion is active.';

  @override
  String get motionTokensTitle => 'Durations and curves';

  @override
  String get play => 'Play';

  @override
  String get replay => 'Replay';

  @override
  String get tokenMicro => 'Micro — hover, press';

  @override
  String get tokenFast => 'Fast — toggles, icons';

  @override
  String get tokenMedium => 'Standard — components';

  @override
  String get tokenEmphasis => 'Emphasis — pages';

  @override
  String get tokenCinematic => 'Cinematic — entrances';

  @override
  String get motionEntranceTitle => 'Staggered entrance';

  @override
  String get motionParallaxTitle => 'Parallax';

  @override
  String get motionParallaxPointer =>
      'Move the mouse over the scene (computers).';

  @override
  String get motionParallaxScroll =>
      'Scroll the page: the background moves more slowly than the window.';

  @override
  String get motionHoverTitle => 'Hover and magnetic interaction';

  @override
  String get motionHoverNote =>
      'On computers the button leans slightly towards the pointer. Touch is unaffected.';

  @override
  String get magneticButton => 'Magnetic button';

  @override
  String get motionRevealTitle => 'Scroll reveal';

  @override
  String get motionRevealNote =>
      'These cards appear the first time they scroll into view.';

  @override
  String revealCard(int number) {
    return 'Card $number';
  }

  @override
  String get motionTransitionTitle => 'Page transition';

  @override
  String get motionTransitionNote =>
      'A fade-through with a slight rise. Open another section to see it.';

  @override
  String get motionTokensNote =>
      'Press play: a marker crosses the track with this duration and curve. With reduced motion it fades in at the end instead.';

  @override
  String get motionCurveStandard => 'Standard curve';

  @override
  String get motionCurveEmphasized => 'Emphasized deceleration curve';

  @override
  String motionDurationSemantics(int ms) {
    return '$ms milliseconds';
  }

  @override
  String motionEntranceNote(int step, int max) {
    return 'Each tile starts $step ms after the one before it; the whole sequence never waits longer than $max ms.';
  }

  @override
  String motionStaggerTile(int number, int ms) {
    return 'Tile $number, starts after $ms milliseconds';
  }

  @override
  String get motionDemoStill =>
      'Reduced motion is on, so this sample stays still.';

  @override
  String get headerSampleTitle => 'Section title';

  @override
  String zoomLevel(int percent) {
    return 'Zoom: $percent%';
  }

  @override
  String get compBtnVariants => 'Variants';

  @override
  String get compBtnStates => 'States';

  @override
  String get compBtnLarge => 'Large size';

  @override
  String paletteCopyFailed(String value) {
    return 'Could not copy $value in this browser.';
  }

  @override
  String contrastRatioSpoken(String ratio, String rating) {
    return 'Contrast $ratio to 1, $rating';
  }

  @override
  String get contrastSampleGlyph => 'Aa';

  @override
  String contrastSummary(int passed, int total) {
    return 'Pairs that meet AA for body text: $passed of $total';
  }

  @override
  String get typeRoleDisplay => 'Display';

  @override
  String get typeRoleHeadline => 'Headline';

  @override
  String get typeRoleTitle => 'Title';

  @override
  String get typeRoleBody => 'Body';

  @override
  String get typeRoleLabel => 'Label';

  @override
  String typeRoleSpec(int size, int weight) {
    return '$size px · weight $weight';
  }

  @override
  String get typeSampleTitle => 'Subsection title';

  @override
  String get typeFontsHeadings => 'Headings';

  @override
  String get typeFontsText => 'Text';

  @override
  String get glassLevelsNote =>
      'Each level blurs the pattern behind it. Higher levels are slightly more opaque; their edges never get brighter.';

  @override
  String breakpointFrom(int width) {
    return 'From $width px';
  }

  @override
  String get windowCurrent => 'Current';

  @override
  String get componentsDemoNotice =>
      'These are demonstration specimens. They respond to mouse, touch and keyboard, but buttons, cards, search and forms here only report what was pressed: nothing is saved, opened, searched or sent. Only the display settings are real (theme, language, motion, transparency, and the Reset button, which restores them after confirmation).';

  @override
  String get demoToggleTip => 'Toggle button (demo)';

  @override
  String get demoIconTip => 'Icon button (demo)';

  @override
  String get demoChip => 'Demo';

  @override
  String get contrastMutedGlass => 'Secondary text on regular glass';

  @override
  String get contrastAccentGlass => 'Gold eyebrow on regular glass';

  @override
  String get dsContrastWorstCase =>
      'Each pair is measured on the flat page colour and where the gallery backdrop\'s pools of light are strongest (and, for glass, on glass over them). The lowest ratio is shown, with the background it was measured on.';

  @override
  String get navHomePublic => 'Home';

  @override
  String get navMore => 'More';

  @override
  String get navMenu => 'Menu';

  @override
  String get siteName => 'Archaeology Educational Museum';

  @override
  String get siteFullName =>
      'Archaeology Department Educational Museum — Faculty of Arts, Kafr El-Sheikh University';

  @override
  String get facultyName => 'Faculty of Arts';

  @override
  String get universityName => 'Kafr El-Sheikh University';

  @override
  String get skipToContent => 'Skip to content';

  @override
  String get fieldName => 'Name';

  @override
  String get fieldCurrentCity => 'Current city';

  @override
  String get fieldMuseum => 'Museum holding the artifact';

  @override
  String get fieldDate => 'Date';

  @override
  String get fieldMuseumNumber => 'Museum number';

  @override
  String get fieldMaterialsTechniques => 'Materials and techniques';

  @override
  String get fieldDimensions => 'Dimensions';

  @override
  String get fieldPeriodDynasty => 'Period, dynasty';

  @override
  String get fieldProvenance => 'Place of manufacture or discovery';

  @override
  String get fieldDescription => 'Description';

  @override
  String get notProvided => 'Not provided';

  @override
  String get englishNotAvailable => 'English translation not yet available';

  @override
  String get englishNotAvailableBody =>
      'The text below is the original Arabic from the museum catalogue. English is added only when a reviewed translation is supplied; nothing is machine-translated.';

  @override
  String get photoPending => 'Photograph in preparation';

  @override
  String get photoPendingSemantics => 'No photograph of this artifact yet';

  @override
  String get proposedCategory => 'Proposed category';

  @override
  String get categoriesProposedNote =>
      'An initial, proposed classification. It will be reviewed by the museum.';

  @override
  String get categoryRoyalSculpture => 'Royal statues and heads';

  @override
  String get categoryDeities => 'Deities';

  @override
  String get categoryPrivateIndividuals =>
      'Private individuals (priests, scribes and officials)';

  @override
  String get categoryFunerary => 'Funerary objects';

  @override
  String get categoryStelae => 'Stelae and inscriptions';

  @override
  String get periodOldKingdom => 'Old Kingdom';

  @override
  String get periodNewKingdom => 'New Kingdom';

  @override
  String get periodLatePeriod => 'Late Period';

  @override
  String get periodPtolemaic => 'Ptolemaic Period';

  @override
  String get periodRoman => 'Roman Period';

  @override
  String artifactCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artifacts',
      one: '1 artifact',
      zero: 'No artifacts',
    );
    return '$_temp0';
  }

  @override
  String get addToFavorites => 'Add to favorites';

  @override
  String get removeFromFavorites => 'Remove from favorites';

  @override
  String get addedToFavorites => 'Saved to favorites';

  @override
  String get removedFromFavorites => 'Removed from favorites';

  @override
  String get viewArtifact => 'View artifact';

  @override
  String get viewAll => 'View all';

  @override
  String get exploreCollection => 'Explore the collection';

  @override
  String get collectionLoadErrorTitle => 'The collection could not be loaded';

  @override
  String get collectionLoadErrorBody =>
      'Please try again. If the problem continues, reload the page.';

  @override
  String get collectionIntegrityError =>
      'The collection data failed its integrity check, so it is not shown.';

  @override
  String get footerNavigationTitle => 'Explore';

  @override
  String get footerAboutTitle => 'The museum';

  @override
  String get footerSourceNote =>
      'Artifact texts are shown as written in the museum catalogue.';

  @override
  String get footerPreviewNote =>
      'Local preview: the collection is read from the catalogue file (integrity-checked; preliminary data under review).';

  @override
  String get backToTop => 'Back to top';

  @override
  String get favoritesEyebrow => 'Your personal vitrine';

  @override
  String get favoritesLead =>
      'The artifacts you have saved, the most recently saved first.';

  @override
  String favoritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved artifacts',
      one: '1 saved artifact',
      zero: 'No saved artifacts',
    );
    return '$_temp0';
  }

  @override
  String get favoritesClearAll => 'Clear all';

  @override
  String get favoritesClearTitle => 'Clear all favorites?';

  @override
  String get favoritesClearMessage =>
      'Every saved artifact will be removed from this browser. This cannot be undone.';

  @override
  String get favoritesCleared => 'Favorites cleared';

  @override
  String get favoritesEmptyTitle => 'Your vitrine is still empty';

  @override
  String get favoritesEmptyBody =>
      'Tap the heart on any artifact to keep it here for your next visit.';

  @override
  String get favoritesLocalNote =>
      'Favorites are stored only in this browser on this device. They are not linked to an account and are not synced.';

  @override
  String get favoritesUnavailableNote =>
      'Some saved items are no longer part of the collection, so they are not shown.';

  @override
  String get aboutEyebrow => 'About the museum';

  @override
  String get aboutHeroLead =>
      'This website presents the artifacts of the Faculty of Arts catalogue file, exactly as they are written in it.';

  @override
  String get aboutChaptersEyebrow => 'The museum\'s story';

  @override
  String get aboutChaptersTitle => 'Four chapters of the museum\'s story';

  @override
  String get aboutChaptersLead =>
      'The official text supplied by the Faculty of Arts.';

  @override
  String aboutChapterNumber(int number) {
    return 'Chapter $number';
  }

  @override
  String get aboutChapterIntroduction => 'Introduction';

  @override
  String get aboutChapterMission => 'Mission';

  @override
  String get aboutChapterEducation => 'Educational importance';

  @override
  String get aboutChapterFaculty => 'Faculty and university';

  @override
  String get aboutFactsEyebrow => 'This website in figures';

  @override
  String get aboutFactsTitle => 'What the catalogue contains';

  @override
  String get aboutFactsLead =>
      'Counted from the catalogue file loaded on this page.';

  @override
  String get aboutStatArtifacts => 'Artifacts';

  @override
  String get aboutStatMuseums => 'Museums';

  @override
  String get aboutStatCities => 'Cities';

  @override
  String get aboutStatCategories => 'Proposed categories';

  @override
  String get aboutPrinciplesEyebrow => 'How the content is presented';

  @override
  String get aboutPrinciplesTitle => 'Faithful to the source';

  @override
  String get aboutFactVerbatimTitle => 'Shown exactly as written';

  @override
  String get aboutFactVerbatimBody =>
      'Every artifact text is shown verbatim from the Faculty of Arts catalogue file, without editing, correction or summarising.';

  @override
  String get aboutFactCategoriesTitle => 'Proposed categories';

  @override
  String get aboutFactCategoriesBody =>
      'The categories used for browsing are an initial proposal to help visitors find their way. They are subject to review.';

  @override
  String get aboutFactMediaTitle => 'Photographs and audio';

  @override
  String get aboutFactMediaBody =>
      'Photographs and Arabic and English audio guides will be added gradually. Until then, each artifact shows a clearly marked placeholder instead.';

  @override
  String get aboutFactEnglishTitle => 'English text';

  @override
  String get aboutFactEnglishBody =>
      'English text appears only when a reviewed translation exists. Nothing is machine-translated; until then the Arabic original is shown.';

  @override
  String get aboutHowEyebrow => 'Visiting guide';

  @override
  String get aboutHowTitle => 'How to use this museum';

  @override
  String get aboutHowBrowseTitle => 'Browse the collection';

  @override
  String get aboutHowBrowseBody =>
      'See every artifact in catalogue order, or browse by proposed category.';

  @override
  String get aboutHowSearchTitle => 'Search';

  @override
  String get aboutHowSearchBody =>
      'Search the Arabic catalogue texts and narrow the results with filters.';

  @override
  String get aboutHowFavoritesTitle => 'Save favorites';

  @override
  String get aboutHowFavoritesBody =>
      'Tap the heart to keep artifacts in this browser for a later visit.';

  @override
  String get aboutHowLinksTitle => 'Permanent links and QR codes';

  @override
  String aboutHowLinksBody(String example) {
    return 'Every artifact has a permanent ID, such as $example, and its own address that a QR code can open directly.';
  }

  @override
  String get aboutBrowseCategories => 'Browse by category';

  @override
  String get aboutOpenSearch => 'Open search';

  @override
  String get aboutOpenFavorites => 'Open favorites';

  @override
  String get aboutClosingTitle => 'Begin your visit';

  @override
  String get settingsEyebrow => 'Preferences';

  @override
  String get settingsLead =>
      'Choose how the museum looks and reads in this browser. Changes are saved on this device.';

  @override
  String get settingsDisplaySection => 'Language and appearance';

  @override
  String get settingsLanguageHint =>
      'Artifact texts stay in their original Arabic in both languages.';

  @override
  String get settingsThemeHint =>
      'System follows the light or dark setting of your device.';

  @override
  String get settingsComfortSection => 'Comfort and accessibility';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String get settingsAccountTitle => 'Sign-in is not available yet';

  @override
  String get settingsAccountBody =>
      'Sign-in arrives in a later phase. You do not need an account to visit the museum; your preferences and favorites are kept in this browser.';

  @override
  String get settingsAppInfoSection => 'Application information';

  @override
  String get settingsAppNameLabel => 'Application';

  @override
  String get settingsVersionLabel => 'Version';

  @override
  String get settingsModeLabel => 'Mode';

  @override
  String get settingsModeValue => 'Local preview — Firebase is not configured';

  @override
  String get settingsDataSourceLabel => 'Data source';

  @override
  String get settingsDataSourceValue =>
      'Catalogue file (integrity-checked; preliminary, under review)';

  @override
  String get settingsCatalogueLabel => 'Catalogue';

  @override
  String get homeHeroEyebrow => 'The exhibition hall';

  @override
  String get homeHeroLead =>
      'A digital collection of the artifacts in the faculty\'s catalogue, with every text shown exactly as written.';

  @override
  String get homeSearchArtifacts => 'Search the artifacts';

  @override
  String get homeHeroArtLabel => 'Photograph of the Faculty of Arts building';

  @override
  String get homeStatsTitle => 'The collection in numbers';

  @override
  String homeStatArtifacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'artifacts',
      one: 'artifact',
    );
    return '$_temp0';
  }

  @override
  String homeStatMuseums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'holding museums',
      one: 'holding museum',
    );
    return '$_temp0';
  }

  @override
  String homeStatCities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cities',
      one: 'city',
    );
    return '$_temp0';
  }

  @override
  String homeStatCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'proposed categories',
      one: 'proposed category',
    );
    return '$_temp0';
  }

  @override
  String get homeStatsNote =>
      'Counted from the catalogue data shown on this website.';

  @override
  String get homeFeaturedEyebrow => 'From the catalogue';

  @override
  String get homeFeaturedTitle => 'Selected from the collection';

  @override
  String get homeFeaturedLead =>
      'An initial editorial selection, until the museum chooses its own.';

  @override
  String get homeCategoriesEyebrow => 'Browse by theme';

  @override
  String get homeCategoriesTitle => 'Proposed categories';

  @override
  String get homeCategoryOpenHint => 'Open in the collection';

  @override
  String get homeStoryEyebrow => 'How the museum is presented';

  @override
  String get homeStoryTitle => 'From catalogue pages to a digital gallery';

  @override
  String get homeStoryLead =>
      'This website presents the catalogue as it was written, and adds only what helps you find each artifact and return to it.';

  @override
  String get homeStoryVerbatimTitle => 'Texts as written';

  @override
  String get homeStoryVerbatimBody =>
      'Every name, date and description appears exactly as in the Arabic catalogue, without editing.';

  @override
  String get homeStoryIdsTitle => 'A permanent address for each artifact';

  @override
  String homeStoryIdsBody(String id) {
    return 'Each artifact has a permanent ID, such as $id, and its own page, ready to be linked from a QR code.';
  }

  @override
  String get homeStoryCategoriesTitle => 'An initial classification';

  @override
  String get homeStoryCategoriesBody =>
      'Artifacts are grouped into proposed categories to make browsing easier, pending the museum\'s review.';

  @override
  String get homeStoryLanguagesTitle => 'An Arabic and English interface';

  @override
  String get homeStoryLanguagesBody =>
      'The interface is available in both languages. Artifact texts stay in their original Arabic until a reviewed translation is supplied; nothing is machine-translated.';

  @override
  String get homeStoryMediaTitle => 'Photographs and audio, gradually';

  @override
  String get homeStoryMediaBody =>
      'Photographs and audio guides will be added as the museum supplies them. Until then, each artifact shows a clearly marked placeholder.';

  @override
  String get homeIntroPlaceholderTag => 'Placeholder';

  @override
  String get homeIntroPlaceholderTitle => 'The museum\'s introduction';

  @override
  String get homeIntroPlaceholderBody =>
      'The museum\'s own introduction will appear here once supplied by the faculty.';

  @override
  String get homeMuseumsEyebrow => 'Where the artifacts are held';

  @override
  String get homeMuseumsTitle => 'Browse by museum';

  @override
  String get homeMuseumsLead =>
      'The holding museums as named in the Arabic catalogue, with the number of artifacts in each.';

  @override
  String get homeClosingEyebrow => 'The full collection';

  @override
  String get homeClosingTitle => 'Begin your visit';

  @override
  String get homeClosingBody =>
      'Browse every artifact in the catalogue, filter by category, museum or period, and save the ones you want to return to.';

  @override
  String get artifactBack => 'Back';

  @override
  String get artifactBreadcrumbLabel => 'You are here';

  @override
  String get artifactTabPhotos => 'Photographs';

  @override
  String get artifactStageTabsLabel => 'Artifact media';

  @override
  String artifactPhotoSemantics(String index, String count, String name) {
    return 'Photograph $index of $count: $name';
  }

  @override
  String artifactPhotoShow(String index) {
    return 'Show photograph $index';
  }

  @override
  String get artifactPhotoError => 'This photograph could not be loaded';

  @override
  String get artifactShare => 'Share link';

  @override
  String get artifactLinkCopied => 'Link copied';

  @override
  String get artifactLinkShared => 'Link shared';

  @override
  String get artifactShareFailed => 'The link could not be shared';

  @override
  String get artifactDetailsTitle => 'Catalogue details';

  @override
  String get artifactCatalogueReference => 'Catalogue reference';

  @override
  String artifactCatalogueReferenceBody(String id, String page) {
    return 'Permanent ID $id · page $page of the source catalogue';
  }

  @override
  String get artifactAudioTitle => 'Audio guide';

  @override
  String get artifactAudioLead =>
      'Recordings in Arabic and English, each playable whatever the interface language.';

  @override
  String get artifactAudioArabic => 'Arabic';

  @override
  String get artifactAudioEnglish => 'English';

  @override
  String get artifactAudioArabicRecording => 'Arabic recording';

  @override
  String get artifactAudioEnglishRecording => 'English recording';

  @override
  String get artifactAudioUnavailable => 'Recording not yet available';

  @override
  String artifactAudioPlay(String title) {
    return 'Play $title';
  }

  @override
  String artifactAudioPause(String title) {
    return 'Pause $title';
  }

  @override
  String artifactAudioSeek(String title) {
    return 'Position in $title';
  }

  @override
  String artifactAudioTime(String elapsed, String total) {
    return '$elapsed of $total';
  }

  @override
  String get artifactAudioLoading => 'Loading recording';

  @override
  String get artifactAudioError => 'The recording could not be played';

  @override
  String get artifactRelatedTitle => 'Related artifacts';

  @override
  String get artifactRelatedLead =>
      'Chosen for a shared proposed category, museum or period.';

  @override
  String get artifactPrevious => 'Previous artifact';

  @override
  String get artifactNext => 'Next artifact';

  @override
  String artifactCataloguePosition(String index, String count) {
    return 'Artifact $index of $count in catalogue order';
  }

  @override
  String get artifactNotFoundTitle => 'Artifact not found';

  @override
  String artifactNotFoundBody(String id) {
    return 'No artifact in the collection has the number $id.';
  }

  @override
  String get artifactBrowseCollection => 'Browse the collection';

  @override
  String get collectionEyebrow => 'The collection';

  @override
  String get collectionTitle => 'Artifacts of the collection';

  @override
  String get collectionLead =>
      'Every object as recorded in the museum catalogue. Search, filter and sort; the address of the page follows your view, so it can be bookmarked or shared.';

  @override
  String collectionOutOfTotal(int total) {
    return 'out of $total';
  }

  @override
  String get collectionSearchHint => 'Search by name, museum or museum number';

  @override
  String get collectionFilterCategory => 'Category (proposed)';

  @override
  String get collectionFilterMuseum => 'Museum';

  @override
  String get collectionFilterCity => 'City';

  @override
  String get collectionFilterPeriod => 'Period';

  @override
  String get collectionFilterSort => 'Sort';

  @override
  String get collectionFilterAll => 'All';

  @override
  String get collectionSortCatalogue => 'Catalogue order';

  @override
  String get collectionSortName => 'Name';

  @override
  String get collectionSortOldest => 'Oldest first';

  @override
  String get collectionSortNewest => 'Newest first';

  @override
  String get collectionUndatedLast =>
      'Artifacts without a date that can be ordered are listed last.';

  @override
  String get collectionLayoutLabel => 'Layout';

  @override
  String get collectionLayoutGrid => 'Grid view';

  @override
  String get collectionLayoutList => 'List view';

  @override
  String collectionFiltersButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Filter and sort ($count)',
      zero: 'Filter and sort',
    );
    return '$_temp0';
  }

  @override
  String get collectionFiltersSheetTitle => 'Filter and sort';

  @override
  String collectionShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count results',
      one: 'Show 1 result',
      zero: 'No results',
    );
    return '$_temp0';
  }

  @override
  String get collectionResetFilters => 'Reset';

  @override
  String get collectionActiveFilters => 'Active filters';

  @override
  String collectionSearchChip(String text) {
    return 'Search: $text';
  }

  @override
  String collectionRemoveFilter(String label) {
    return 'Remove filter: $label';
  }

  @override
  String get collectionClearAll => 'Clear all';

  @override
  String get collectionEmptyTitle => 'No artifacts match this view';

  @override
  String get collectionEmptyBody => 'Try other words or remove some filters.';

  @override
  String get collectionClearFilters => 'Clear filters';

  @override
  String get collectionCategoriesLabel => 'Browse by proposed category';

  @override
  String collectionOptionWithCount(String label, String count) {
    return '$label, $count';
  }

  @override
  String get collectionResultsHeading => 'Results';

  @override
  String get categoriesEyebrow => 'Categories';

  @override
  String get categoriesTitle => 'Browse by category';

  @override
  String categoriesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count proposed categories',
      one: '1 proposed category',
      zero: 'No proposed categories',
    );
    return '$_temp0';
  }

  @override
  String get categoriesViewArtifacts => 'View the artifacts';

  @override
  String categoriesPanelSemantics(String name, String count) {
    return '$name, $count. Opens the collection filtered by this category.';
  }

  @override
  String get categoriesSamplesLabel => 'In this category';

  @override
  String get categoriesArabicName => 'Proposed Arabic name';

  @override
  String get categoriesEmptyTitle => 'No categories yet';

  @override
  String get searchEyebrow => 'Search';

  @override
  String get searchTitle => 'Search the collection';

  @override
  String get searchFieldHint => 'Name, museum, museum number, city or period';

  @override
  String get searchFieldsLabel => 'Searched fields';

  @override
  String get searchAlsoFields =>
      'Dates, materials and techniques, places of manufacture or discovery and permanent IDs are searched too. Diacritics and the different forms of hamza are ignored.';

  @override
  String get searchPrompt =>
      'Start typing to search the collection, or choose a suggestion.';

  @override
  String get searchSuggestionsTitle => 'Suggestions from the collection';

  @override
  String get searchSuggestMuseums => 'Museums';

  @override
  String get searchSuggestPeriods => 'Periods';

  @override
  String get searchSuggestNames => 'Artifacts';

  @override
  String searchSuggestionSemantics(String text, String count) {
    return 'Search for $text, $count';
  }

  @override
  String get searchNameMatches => 'Matches in the name';

  @override
  String get searchOtherMatches => 'Matches in other fields';

  @override
  String searchMatchedIn(String field) {
    return 'Found in: $field';
  }

  @override
  String get searchPermanentId => 'Permanent ID';

  @override
  String get searchNoResultsTitle => 'No results for this search';

  @override
  String get searchNoResultsBody => 'Check the spelling or try fewer words.';

  @override
  String get searchOpenInCollection => 'Open in the collection';

  @override
  String get artifactQrTitle => 'Permanent link and QR code';

  @override
  String get artifactQrBody =>
      'Scan the code to open this artifact\'s page. It encodes the permanent address, which stays the same when the content is updated.';

  @override
  String get artifactQrPreviewNote =>
      'Preview: the code uses this site\'s current address. The final codes for museum labels are generated after the site is published on its own domain.';

  @override
  String artifactQrSemantics(String url) {
    return 'QR code for $url';
  }

  @override
  String get artifactAudioLeadPending =>
      'No recordings for this artifact yet. Arabic and English audio guides will be added here as they are supplied.';

  @override
  String get pageCompare => 'Compare';

  @override
  String get pageGallery => 'Gallery';

  @override
  String get pageReading => 'Reading mode';

  @override
  String get pageAppearance => 'Appearance';

  @override
  String get compareAdd => 'Add to comparison';

  @override
  String get compareRemove => 'Remove from comparison';

  @override
  String get compareAdded => 'Added to comparison';

  @override
  String get compareRemoved => 'Removed from comparison';

  @override
  String compareFull(int max) {
    return 'You can compare up to $max artifacts. Remove one to add another.';
  }

  @override
  String compareTrayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count artifacts to compare',
      one: '1 artifact to compare',
    );
    return '$_temp0';
  }

  @override
  String get compareTrayOpen => 'Compare';

  @override
  String get compareTrayClear => 'Clear comparison';

  @override
  String get compareTitle => 'Compare artifacts';

  @override
  String get compareLead =>
      'Side by side, exactly as recorded in the catalogue. Fields that were not recorded say so.';

  @override
  String get compareEmptyTitle => 'Nothing to compare yet';

  @override
  String get compareEmptyBody =>
      'Choose “Add to comparison” on up to four artifacts to see them side by side.';

  @override
  String get compareBrowse => 'Browse the collection';

  @override
  String compareMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count selected artifacts are not in the collection and are not shown.',
      one: 'One selected artifact is not in the collection and is not shown.',
    );
    return '$_temp0';
  }

  @override
  String get compareCategory => 'Category';

  @override
  String get compareOpenArtifact => 'Open artifact';

  @override
  String get galleryClose => 'Close gallery';

  @override
  String get galleryPrevious => 'Previous image';

  @override
  String get galleryNext => 'Next image';

  @override
  String galleryCounter(int current, int total) {
    return 'Image $current of $total';
  }

  @override
  String get galleryNoImagesTitle => 'No photographs yet';

  @override
  String get galleryNoImagesBody =>
      'Photographs of this artifact are being prepared. No other picture is shown in their place.';

  @override
  String get readingClose => 'Close reading mode';

  @override
  String get readingTextSmaller => 'Smaller text';

  @override
  String get readingTextLarger => 'Larger text';

  @override
  String get readingLineSpacingLabel => 'Line spacing';

  @override
  String get readingLineSpacingCompact => 'Compact';

  @override
  String get readingLineSpacingComfortable => 'Comfortable';

  @override
  String get readingLineSpacingAiry => 'Airy';

  @override
  String get readingNoDescription =>
      'The catalogue records no description for this artifact.';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get appearanceLead =>
      'Choose how the museum looks. Changes apply at once and are kept in this browser.';

  @override
  String get appearanceStyleLabel => 'Appearance style';

  @override
  String get appearanceStyleNaturalCalm => 'Natural Calm';

  @override
  String get appearanceStyleNaturalCalmHint =>
      'Warm ivory, cream and muted sage. Recommended.';

  @override
  String get appearanceStyleSoftMinimal => 'Soft Minimal';

  @override
  String get appearanceStyleSoftMinimalHint =>
      'Warm off-white, soft grey and subtle beige.';

  @override
  String get appearanceStyleBotanical => 'Botanical';

  @override
  String get appearanceStyleBotanicalHint =>
      'Sage green, muted olive and earthy tones.';

  @override
  String get appearanceStyleWarmHeritage => 'Warm Heritage';

  @override
  String get appearanceStyleWarmHeritageHint =>
      'Warm sand, beige and muted terracotta.';

  @override
  String get appearanceStyleMidnightCalm => 'Midnight Calm';

  @override
  String get appearanceStyleMidnightCalmHint =>
      'Deep forest green and soft charcoal, always dark.';

  @override
  String get appearanceDirectionLabel => 'Colour direction';

  @override
  String get appearanceDirectionNatural => 'Natural colours';

  @override
  String get appearanceDirectionClassic => 'Classic museum colours';

  @override
  String get appearanceRestoreRecommended => 'Restore recommended appearance';

  @override
  String get appearanceForcedDarkStyle =>
      'Midnight Calm is always dark. Your theme choice is kept and returns when you pick another style.';

  @override
  String get appearanceForcedDarkMode =>
      'Cinematic mode is always dark. Your theme choice is kept and returns when you pick another mode.';

  @override
  String get appearanceOpen => 'Customise appearance';

  @override
  String get accentLabel => 'Accent colour';

  @override
  String get accentAuto => 'Style default';

  @override
  String get accentSage => 'Sage';

  @override
  String get accentForest => 'Forest';

  @override
  String get accentGold => 'Gold';

  @override
  String get accentTerracotta => 'Terracotta';

  @override
  String get accentOlive => 'Olive';

  @override
  String get accentSlate => 'Slate';

  @override
  String get backgroundToneLabel => 'Background';

  @override
  String get backgroundToneAuto => 'Style default';

  @override
  String get backgroundToneWarm => 'Warm';

  @override
  String get backgroundToneNeutral => 'Neutral';

  @override
  String get backgroundToneDeep => 'Deep';

  @override
  String get surfaceToneLabel => 'Glass colour';

  @override
  String get surfaceToneClear => 'Clear';

  @override
  String get surfaceTonePearl => 'Pearl';

  @override
  String get surfaceToneTinted => 'Tinted';

  @override
  String get glassClarityLabel => 'Glass transparency';

  @override
  String get glassClarityClear => 'Clear';

  @override
  String get glassClarityBalanced => 'Balanced';

  @override
  String get glassClarityFrosted => 'Frosted';

  @override
  String get glassIntensityLabel => 'Glass reflections';

  @override
  String get glassIntensitySoft => 'Soft';

  @override
  String get glassIntensityStandard => 'Standard';

  @override
  String get glassIntensityRich => 'Rich';

  @override
  String get highContrastTextLabel => 'High-contrast text';

  @override
  String get highContrastTextHint =>
      'Darker text by day and brighter text at night, for easier reading.';

  @override
  String get textSizeLabel => 'Text size';

  @override
  String get textSizeSmall => 'Small';

  @override
  String get textSizeStandard => 'Standard';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeExtraLarge => 'Extra large';

  @override
  String get imagePresentationLabel => 'Image size';

  @override
  String get imagePresentationEditorial => 'Large editorial';

  @override
  String get imagePresentationDominant => 'Very large';

  @override
  String get modeLabel => 'Experience mode';

  @override
  String get modeSheetTitle => 'How would you like to visit?';

  @override
  String modeButtonTooltip(String mode) {
    return 'Experience mode: $mode';
  }

  @override
  String get modeCinematic => 'Cinematic';

  @override
  String get modeCinematicHint =>
      'An immersive dark gallery with large imagery and few distractions.';

  @override
  String get modeClassic => 'Classic museum';

  @override
  String get modeClassicHint => 'Warm editorial pages for comfortable reading.';

  @override
  String get modeGallery => 'Gallery';

  @override
  String get modeGalleryHint => 'Very large images with minimal text.';

  @override
  String get modeExplore => 'Explore';

  @override
  String get modeExploreHint =>
      'Rich browsing with search, categories and filters.';

  @override
  String get modeSelected => 'Selected';

  @override
  String get srchHint => 'Search names, descriptions, museums or numbers';

  @override
  String get srchScopeLabel => 'Search in';

  @override
  String get srchScopeAll => 'All fields';

  @override
  String get srchScopeName => 'Name';

  @override
  String get srchScopeDescription => 'Description';

  @override
  String get srchScopeMaterials => 'Materials';

  @override
  String srchChipInScope(String text, String scope) {
    return 'Search: $text (in $scope)';
  }

  @override
  String get srchFilterDynasty => 'Dynasty';

  @override
  String srchDynastyLabel(int number) {
    return 'Dynasty $number';
  }

  @override
  String get srchSortRelevance => 'Best match';

  @override
  String get srchSidebarTitle => 'Refine';

  @override
  String srchSidebarActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filters',
      one: '1 filter',
      zero: 'No filters',
    );
    return '$_temp0';
  }

  @override
  String get srchEmptyFilters =>
      'No artifact matches all of these filters together. Remove one of them, or keep only the search text.';

  @override
  String get srchEmptyKeepText => 'Keep the search, remove the filters';

  @override
  String get srchEmptyAllFields => 'Search all fields';

  @override
  String get srchEmptyArabicNote =>
      'The catalogue texts are in the original Arabic. English names of categories and periods (for example “Deities” or “New Kingdom”) are searched too; for other words, try Arabic.';

  @override
  String get srchAlsoEnglish =>
      'Category and period names work in English too, for example “Deities” or “New Kingdom”.';

  @override
  String get srchDescriptionMatches => 'Found in the description';

  @override
  String get srchFieldCategory => 'Proposed category';

  @override
  String get srchFieldPeriod => 'Period';

  @override
  String get srchRefineInCollection => 'Filter and sort these results';

  @override
  String get cmpHighlightDifferences => 'Highlight differences';

  @override
  String cmpDifferencesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows differ',
      one: '1 row differs',
      zero: 'No differing rows',
    );
    return '$_temp0';
  }

  @override
  String cmpRowDiffers(String label) {
    return '$label: differs';
  }

  @override
  String get cmpPreviewRow => 'Artifact';

  @override
  String get cmpAddArtifact => 'Add an artifact';

  @override
  String get cmpAddSheetTitle => 'Add to the comparison';

  @override
  String get cmpAddSearchHint => 'Find an artifact by name or number';

  @override
  String get cmpAddNoResults => 'No artifact matches this search.';

  @override
  String cmpSlotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more can be added',
      one: '1 more can be added',
      zero: 'The comparison is full',
    );
    return '$_temp0';
  }

  @override
  String cmpUnknownIds(String ids) {
    return 'Not in the collection, so not compared: $ids';
  }

  @override
  String cmpTooMany(int max) {
    return 'The link names more than $max artifacts; the first $max are compared.';
  }

  @override
  String get cmpInvalid => 'This artifact cannot be added to the comparison.';

  @override
  String get cmpOneMore =>
      'Add at least one more artifact to compare them side by side.';

  @override
  String cmpRemoveNamed(String name) {
    return 'Remove $name from the comparison';
  }

  @override
  String get cmpScrollHint => 'Scroll sideways to see every artifact.';

  @override
  String cmpTraySlots(int count, int max) {
    return '$count of $max selected';
  }

  @override
  String get artifactViewFullscreen => 'View fullscreen';

  @override
  String artifactViewPhotoFullscreen(String index) {
    return 'View photograph $index fullscreen';
  }

  @override
  String get artifactOpenReading => 'Reading mode';

  @override
  String get artifactActionsLabel => 'Artifact actions';

  @override
  String get artifactInfoPanelLabel => 'Artifact information';

  @override
  String artifactFieldsRecorded(int recorded, int total) {
    return '$recorded of $total catalogue fields recorded';
  }

  @override
  String get artifactAllFieldsTitle => 'Full catalogue entry';

  @override
  String get artifactScrollForDetails => 'Scroll for the catalogue entry';

  @override
  String get galleryZoomIn => 'Zoom in';

  @override
  String get galleryZoomOut => 'Zoom out';

  @override
  String get galleryZoomReset => 'Reset zoom';

  @override
  String galleryZoomLevel(int percent) {
    return '$percent%';
  }

  @override
  String get galleryThumbnails => 'Photographs of the artifact';

  @override
  String get galleryLoading => 'Loading photograph…';

  @override
  String get galleryErrorBody => 'Check the connection and try again.';

  @override
  String get galleryBackToArtifact => 'Back to the artifact';

  @override
  String get galleryKeyboardHint =>
      'Arrow keys: previous / next · + −: zoom · Esc: close';

  @override
  String get readingTextSizeLabel => 'Text size';

  @override
  String readingTextSizeValue(int percent) {
    return '$percent%';
  }

  @override
  String get readingTextSizeReset => 'Default size';

  @override
  String get readingLanguageLabel => 'Interface language';

  @override
  String get readingSourceNote =>
      'Shown exactly as recorded in the museum catalogue.';

  @override
  String get readingControlsLabel => 'Reading settings';

  @override
  String get apStudioEyebrow => 'Visitor preferences';

  @override
  String get apStudioLead =>
      'Try a look and watch it in the live preview. The museum keeps your saved appearance until you choose Apply.';

  @override
  String get apStudioPreviewTitle => 'Live preview';

  @override
  String get apStudioPreviewHint =>
      'Real museum components drawn with the appearance you are trying.';

  @override
  String apStudioPreviewSemantics(String style, String direction) {
    return 'Live preview of $style, $direction';
  }

  @override
  String get apStudioPreviewVariantLabel => 'Preview in';

  @override
  String get apStudioShowPreview => 'Show preview';

  @override
  String get apStudioHidePreview => 'Hide preview';

  @override
  String get apStudioApply => 'Apply';

  @override
  String get apStudioDiscard => 'Discard changes';

  @override
  String get apStudioUnsaved =>
      'Unapplied changes. The museum still shows your saved appearance.';

  @override
  String get apStudioSaved => 'The preview shows your saved appearance.';

  @override
  String get apStudioApplied => 'Appearance applied and saved in this browser.';

  @override
  String get apStudioRestored => 'Recommended appearance restored.';

  @override
  String get apStudioRestoreHint =>
      'Restoring applies Natural Calm with natural colours and clear glass at once.';

  @override
  String get apStudioDirectionHint =>
      'Keeps your style and changes its colour family.';

  @override
  String get apStudioCustomiseTitle => 'Colours';

  @override
  String get apStudioCustomiseHint =>
      'Curated choices only. Text contrast is checked and adjusted automatically for every combination.';

  @override
  String get apStudioGlassTitle => 'Liquid glass';

  @override
  String get apStudioClarityHint =>
      'Clear lets the museum show through like clean water; Frosted diffuses the light more.';

  @override
  String get apStudioIntensityHint =>
      'Strength of the rim light and the soft highlights on the glass.';

  @override
  String get apStudioReduceTransparencyNote =>
      'Reduce transparency is on, so glass is drawn nearly opaque. Turn it off in Settings to see these choices fully.';

  @override
  String get apStudioThemeNote =>
      'Light, dark, midnight or system theme is chosen in Settings. The switch above changes the preview only.';

  @override
  String get apStudioBackToSettings => 'All settings';

  @override
  String get apStudioSampleTitle => 'Reading on glass';

  @override
  String get apStudioSampleBody =>
      'Text on crystal glass stays readable in every style.';

  @override
  String get apStudioSampleMuted => 'Secondary text';

  @override
  String get apStudioSamplePrimary => 'View details';

  @override
  String get apStudioSampleSecondary => 'Save to favourites';

  @override
  String get apStudioSampleChipAll => 'All';

  @override
  String get stgExperienceHint =>
      'Changes the layouts and the way you browse. Your place in the museum is kept.';

  @override
  String get stgAppearanceHint =>
      'Five styles, two colour directions, curated colours and liquid-glass preferences, with a live preview.';

  @override
  String stgAppearanceGlass(String clarity) {
    return 'Glass: $clarity';
  }

  @override
  String stgAppearanceAccent(String accent) {
    return 'Accent: $accent';
  }

  @override
  String get stgImagesHintEditorial =>
      'Large images balanced with the artifact\'s information.';

  @override
  String get stgImagesHintDominant =>
      'Images fill most of the screen, with less text around them.';

  @override
  String get stgImagesNote =>
      'Fullscreen viewing stays available at either size. Photographs are still being prepared, and every image area says so.';

  @override
  String get stgTextSizeHint =>
      'Applies to the whole museum, together with your device\'s text size.';

  @override
  String get stgReadingTitle => 'Reading preferences';

  @override
  String get stgReadingHint => 'Used by reading mode on artifact pages.';

  @override
  String get stgReadingScaleLabel => 'Reading text size';

  @override
  String stgReadingScaleValue(int percent) {
    return '$percent%';
  }

  @override
  String get stgReadingSample =>
      'A comfortable reading width, a clear hierarchy and calm spacing.';

  @override
  String get stgRestoreDefaults => 'Restore default preferences';

  @override
  String get stgRestoreDefaultsTitle => 'Restore default preferences?';

  @override
  String get stgRestoreDefaultsBody =>
      'Experience mode, appearance, theme, image size, text size, reading and accessibility preferences return to their defaults. Your language is kept.';

  @override
  String get stgRestoreDefaultsConfirm => 'Restore';

  @override
  String get stgRestoreDefaultsDone => 'Default preferences restored.';

  @override
  String get stgHighContrastHint =>
      'Raises text contrast to at least 7:1 in every style.';

  @override
  String get navPrimaryLabel => 'Main navigation';

  @override
  String get navMoreTooltip => 'More pages and settings';

  @override
  String navMoreCurrent(String page) {
    return 'Current page: $page';
  }

  @override
  String get navMoreExplore => 'Explore the museum';

  @override
  String get navMorePersonalize => 'Personalize your visit';

  @override
  String get navSearchTooltip => 'Search the collection';

  @override
  String get browseCardPeriodLabel => 'Period';

  @override
  String get browseStageEyebrow => 'On the stage';

  @override
  String get browseStagePrevious => 'Previous artifact';

  @override
  String get browseStageNext => 'Next artifact';

  @override
  String browseStageCounter(int current, int total) {
    return '$current of $total';
  }

  @override
  String get browseStageOpen => 'Open the artifact';

  @override
  String get browseStageHint =>
      'Swipe or use the arrow keys to move between artifacts.';

  @override
  String get browseWallEyebrow => 'Gallery';

  @override
  String get browseWallTitle => 'The collection on the wall';

  @override
  String get browseWallNote =>
      'No photographs have been supplied yet: each frame shows a labelled empty niche, never a stand-in picture.';

  @override
  String get browseDiscoverEyebrow => 'Explore';

  @override
  String get browseDiscoverTitle => 'Discover the collection';

  @override
  String get browseDiscoverSearchHint => 'Search names, descriptions, museums…';

  @override
  String get browseDiscoverAdvanced => 'Advanced search and filters';

  @override
  String get browseDiscoverCategories => 'Browse by proposed category';

  @override
  String get browseDiscoverMuseums => 'Browse by museum';

  @override
  String get browseDiscoverAll => 'All artifacts';

  @override
  String get browseDiscoverSearchAction => 'Search';

  @override
  String get glassNotFoundEyebrow => 'Error 404';

  @override
  String get glassNotFoundLead =>
      'The address may be mistyped, or the page may have moved. You can continue from one of these rooms:';

  @override
  String get glassNotFoundSearch => 'Search the collection';

  @override
  String get enterMuseum => 'Enter the Museum';

  @override
  String get settingsModeValueConnected =>
      'Connected — Firebase project configured';

  @override
  String get adminCheckingAccess => 'Checking administrator access…';

  @override
  String get adminAccessError =>
      'Could not verify administrator access. Check your connection and try again.';

  @override
  String get adminAccessUnauthenticated =>
      'Sign in with an administrator account to continue.';

  @override
  String get adminAccessDenied =>
      'This account does not have administrator access.';

  @override
  String get adminSignInAction => 'Sign in';

  @override
  String get adminSignInTitle => 'Administrator sign-in';

  @override
  String get adminSignInSubtitle =>
      'Sign in with the administrator account created in the Firebase console.';

  @override
  String get adminSignInEmailLabel => 'Email';

  @override
  String get adminSignInPasswordLabel => 'Password';

  @override
  String get adminSignInEmailRequired => 'Enter your email.';

  @override
  String get adminSignInPasswordRequired => 'Enter your password.';

  @override
  String get adminSignInSubmit => 'Sign in';

  @override
  String get adminSignInInvalidEmail => 'That email address is not valid.';

  @override
  String get adminSignInWrongCredentials => 'Incorrect email or password.';

  @override
  String get adminSignInTooManyRequests =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get adminSignInUserDisabled => 'This account has been disabled.';

  @override
  String get adminSignInGenericError =>
      'Sign-in failed. Check your connection and try again.';

  @override
  String get adminSignOut => 'Sign out';

  @override
  String get adminDashboardTitle => 'Dashboard';

  @override
  String get adminDashboardSubtitle =>
      'An overview of the catalog and quick shortcuts.';

  @override
  String get adminDashboardStatsError =>
      'Could not load the catalog. Check your connection and try again.';

  @override
  String get adminStatsTotal => 'Total artifacts';

  @override
  String get adminStatsPublished => 'Published';

  @override
  String get adminStatsDrafts => 'Drafts';

  @override
  String get adminStatsNeedsAttention => 'Missing content or audio';

  @override
  String get adminAddArtifact => 'Add artifact';

  @override
  String get adminManageArtifacts => 'Manage artifacts';

  @override
  String get adminRecentlyUpdated => 'Recently added or modified';

  @override
  String get adminNoArtifactsYet => 'No artifacts yet';

  @override
  String get adminNoArtifactsYetMessage =>
      'Add the first artifact to the catalog to see it here.';

  @override
  String get adminSearchArtifacts => 'Search by name, category or period';

  @override
  String get adminFilterAll => 'All';

  @override
  String get adminFilterPublished => 'Published';

  @override
  String get adminFilterDrafts => 'Draft';

  @override
  String get adminDeleteConfirmTitle => 'Delete this artifact?';

  @override
  String adminDeleteConfirmMessage(String name) {
    return '\"$name\" will be permanently deleted. This cannot be undone.';
  }

  @override
  String get adminDeleteConfirmAction => 'Delete';

  @override
  String get adminEditArtifact => 'Edit artifact';

  @override
  String get adminArtifactNotFound => 'This artifact could not be found.';

  @override
  String get adminArtifactSaveError =>
      'Could not save. Check your connection and try again.';

  @override
  String get adminArtifactFormFields => 'Artifact details';

  @override
  String get adminLanguageArabic => 'Arabic';

  @override
  String get adminLanguageEnglish => 'English';

  @override
  String get adminCategoryLabel => 'Category';

  @override
  String get adminCategoryHint => 'e.g. deities, pharaohs, daily life';

  @override
  String get adminArtifactPreview => 'Preview';

  @override
  String get adminArtifactPreviewEmptyName => 'Untitled artifact';

  @override
  String get adminArtifactNameRequired => 'Enter the Arabic name.';

  @override
  String get adminSaveDraft => 'Save as draft';

  @override
  String get adminPublish => 'Publish';

  @override
  String get adminFieldName => 'Name';

  @override
  String get adminFieldCurrentCity => 'Current city';

  @override
  String get adminFieldMuseum => 'Museum';

  @override
  String get adminFieldDate => 'Date';

  @override
  String get adminFieldMuseumNumber => 'Museum number';

  @override
  String get adminFieldMaterialsTechniques => 'Materials and techniques';

  @override
  String get adminFieldDimensions => 'Dimensions';

  @override
  String get adminFieldPeriodDynasty => 'Period / dynasty';

  @override
  String get adminFieldProvenance => 'Provenance';

  @override
  String get adminFieldDescription => 'Description';

  @override
  String get adminAudioSectionTitle => 'Audio guide';

  @override
  String get adminAudioUnavailableBeforeSave =>
      'Save this artifact first to attach audio recordings.';

  @override
  String get adminAudioAttached => 'A recording is attached.';

  @override
  String get adminAudioDelete => 'Delete';

  @override
  String get adminAudioDeleteConfirmTitle => 'Delete this recording?';

  @override
  String get adminAudioDeleteConfirmMessage =>
      'This cannot be undone. The audio guide for this language will be removed from the artifact.';

  @override
  String get adminAudioRecordStart => 'Record';

  @override
  String get adminAudioRecordPause => 'Pause recording';

  @override
  String get adminAudioRecordResume => 'Resume recording';

  @override
  String get adminAudioRecordStop => 'Stop recording';

  @override
  String get adminAudioRecording => 'Recording…';

  @override
  String get adminAudioRecordedClip => 'New recording';

  @override
  String get adminAudioRetake => 'Retake';

  @override
  String get adminAudioPreview => 'Preview';

  @override
  String get adminAudioSave => 'Save audio';

  @override
  String get adminAudioUploadFile => 'Upload file';

  @override
  String get adminAudioMicPermissionDenied =>
      'Microphone access was denied. Allow microphone access to record.';

  @override
  String get adminAudioRecordingFailed =>
      'Something went wrong with the recording. Please try again.';

  @override
  String get adminAudioPreviewFailed => 'Could not play this clip.';

  @override
  String get adminAudioFileTooLarge => 'This file is too large (max 20 MB).';

  @override
  String get adminAudioUnsupportedFormat =>
      'Unsupported file format. Use MP3, M4A or WAV.';

  @override
  String get adminAudioStorageNotConfigured =>
      'Audio storage is not set up yet. This will work once a storage provider is approved.';

  @override
  String artifactAudioStop(String title) {
    return 'Stop $title';
  }

  @override
  String get exploreEyebrow => 'External collection';

  @override
  String get exploreTitle => 'Egyptian art at The Met';

  @override
  String get exploreLead =>
      'Discover Egyptian objects held by The Metropolitan Museum of Art in New York, loaded live from its public collection API.';

  @override
  String get exploreSourceNotice =>
      'External source: The Metropolitan Museum of Art Collection API. These objects are not part of the faculty museum\'s collection and are not verified by it.';

  @override
  String get exploreEnglishOnlyNotice =>
      'Object details are shown in English, as published by the source.';

  @override
  String get exploreSearchHint => 'Search Egyptian art at The Met';

  @override
  String exploreResultsCount(int shown, int total) {
    return 'Showing $shown of $total objects';
  }

  @override
  String get exploreLoading => 'Loading objects from The Met';

  @override
  String get exploreEmptyTitle => 'No objects found';

  @override
  String exploreEmptyBody(String query) {
    return 'The Met\'s Egyptian collection has no photographed object matching “$query”. Try another word.';
  }

  @override
  String get exploreEmptyAllBody =>
      'The Met returned no objects. Try again later.';

  @override
  String get exploreErrorNoConnectionTitle => 'No internet connection';

  @override
  String get exploreErrorNoConnectionBody =>
      'Check your connection and try again. The faculty museum\'s own collection keeps working offline.';

  @override
  String get exploreErrorConnectionTimeoutTitle => 'The connection timed out';

  @override
  String get exploreErrorConnectionTimeoutBody =>
      'The Met\'s server could not be reached in time. Try again in a moment.';

  @override
  String get exploreErrorReceiveTimeoutTitle => 'The answer took too long';

  @override
  String get exploreErrorReceiveTimeoutBody =>
      'The server started answering but did not finish in time. Your connection may be slow.';

  @override
  String get exploreErrorServerTitle => 'The Met\'s server returned an error';

  @override
  String exploreErrorServerBody(String code) {
    return 'The request failed with HTTP status $code. The problem is on the server\'s side; try again later.';
  }

  @override
  String get exploreErrorNotFoundTitle => 'Object not found';

  @override
  String get exploreErrorNotFoundBody =>
      'The Met has no object with this number.';

  @override
  String get exploreErrorInvalidDataTitle => 'Unexpected answer';

  @override
  String get exploreErrorInvalidDataBody =>
      'The server\'s answer could not be read. Try again later.';

  @override
  String get exploreErrorUnexpectedTitle => 'Something went wrong';

  @override
  String get exploreErrorUnexpectedBody =>
      'The objects could not be loaded. Try again.';

  @override
  String get exploreLoadMore => 'Load more objects';

  @override
  String get exploreEndOfResults => 'You have seen every matching object.';

  @override
  String get exploreUntitled => 'Untitled object';

  @override
  String get exploreNoImage => 'No photograph published';

  @override
  String exploreOpenArtwork(String title) {
    return 'Open $title';
  }

  @override
  String get exploreBackToList => 'Back to Egyptian art at The Met';

  @override
  String get exploreFieldObjectName => 'Object type';

  @override
  String get exploreFieldDate => 'Date';

  @override
  String get exploreFieldPeriod => 'Period';

  @override
  String get exploreFieldDynasty => 'Dynasty';

  @override
  String get exploreFieldMedium => 'Materials';

  @override
  String get exploreFieldDimensions => 'Dimensions';

  @override
  String get exploreFieldFindspot => 'Find-place';

  @override
  String get exploreFieldCredit => 'Credit line';

  @override
  String get exploreFieldAccession => 'Accession number';

  @override
  String get exploreFieldSourcePage => 'Object page at The Met';

  @override
  String get explorePublicDomain => 'Public domain image';

  @override
  String get explorePhotographs => 'Photographs';

  @override
  String exploreShowPhotograph(int index, int count) {
    return 'Show photograph $index of $count';
  }

  @override
  String adminSignInPasswordTooShort(int min) {
    return 'A password has at least $min characters.';
  }

  @override
  String get aboutAdminLoginLabel => 'Admin Login';

  @override
  String get aboutChapterIntroductionBody =>
      'The Educational Archaeology Museum at the Faculty of Arts, Kafr El-Sheikh University, stands as a scientific and cultural landmark reflecting the depth of human history and the grandeur of successive civilizations. It houses archaeological pieces that reflect the richness and diversity of our cultural heritage, forming a window of knowledge that links the present to the roots of the past, and embodying the value of antiquities as a living witness to human creativity across the ages.';

  @override
  String get aboutChapterMissionBody =>
      'The museum seeks to instil archaeological and cultural awareness, safeguard humanity\'s heritage, and highlight its historical and cultural value, through an educational experience that bridges the authenticity of the past with the demands of scientific research — helping to prepare a generation conscious of the importance of preserving cultural identity.';

  @override
  String get aboutChapterEducationBody =>
      'The museum\'s educational importance stems from its role in turning theoretical knowledge into a rich, hands-on scientific experience, allowing students to study archaeological pieces, learn their artistic and historical characteristics, and develop skills of observation, analysis and research — all of which raises the quality of education and the academic standard.';

  @override
  String get aboutChapterFacultyBody =>
      'Kafr El-Sheikh University is one of the distinguished educational institutions striving for excellence in education, scientific research and community service. The Faculty of Arts stands as a beacon of the humanities and cultural sciences, contributing to building cultural and intellectual awareness and preparing scholars capable of studying and preserving history and heritage. The Archaeology Museum at the faculty reflects this role, serving as a link between academic knowledge and the civilizational evidence that preserves the memory of the past for generations to come.';

  @override
  String get aboutOverviewLead =>
      'The Educational Archaeology Museum at the Faculty of Arts, Kafr El-Sheikh University, is an academic and training laboratory belonging to the Faculty\'s Department of Archaeology — not a tourist museum open to the public daily.';

  @override
  String get aboutOverviewIdeaTitle => 'The core idea';

  @override
  String get aboutOverviewIdeaBody =>
      'It was designed as a bridge between theoretical study and practical application for archaeology students, training them to read inscriptions, classify artefacts, and understand museum display methods.';

  @override
  String get aboutOverviewHistoryTitle => 'Founding and development';

  @override
  String get aboutOverviewHistoryBody =>
      'It first opened in August 2014, then was reopened and redeveloped in March 2022 in the presence of governorate and university leadership, and receives faculty students as well as university delegations and visitors.';

  @override
  String get aboutOverviewContentTitle => 'Historical content';

  @override
  String get aboutOverviewContentBody =>
      'It houses educational archaeological models and artefacts spanning various periods of Egyptian history — the Ancient Egyptian, Greco-Roman, and Islamic eras — helping students draw historical and artistic comparisons.';

  @override
  String get aboutOverviewLocationTitle => 'Location';

  @override
  String get aboutOverviewLocationBody =>
      'It is located inside the Faculty of Arts building on the Kafr El-Sheikh University campus.';

  @override
  String get aboutOverviewNoteTitle => 'A note for visitors';

  @override
  String get aboutOverviewNoteBody =>
      'The museum is educational and primarily intended for students and academic purposes; external visits require prior coordination with the Faculty administration and the Department of Archaeology.';
}
