// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'المتحف التعليمي لقسم الآثار';

  @override
  String get institutionName => 'كلية الآداب — جامعة كفر الشيخ';

  @override
  String get foundationHeadline => 'معاينة التطوير — المرحلتان الأولى والثانية';

  @override
  String get foundationIntro =>
      'شاشة بداية مؤقتة لمراجعة أساس التطبيق ونظام التصميم. تُبنى الصفحات العامة بدءاً من المرحلة الثالثة.';

  @override
  String get previewModeTitle => 'وضع المعاينة المحلية';

  @override
  String get previewModeBody =>
      'لم يُعدّ Firebase بعد. تسجيل الدخول ولوحة التحكم يُبنيان في مراحل لاحقة (الرابعة والخامسة)، ولا وجود لهما في هذه المعاينة.';

  @override
  String get languageLabel => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get themeLabel => 'المظهر';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'زجاج المتحف الفاتح';

  @override
  String get themeDark => 'زجاج المتحف الداكن';

  @override
  String get themeMidnight => 'زجاج منتصف الليل';

  @override
  String get renderingSamplesTitle => 'فحص عرض النص العربي';

  @override
  String get renderingSamplesNote =>
      'نصوص مطابقة تماماً لبيانات القطع: التشكيل والشدة والتنوين وتاريخ مختلط الاتجاه.';

  @override
  String sampleSource(String workingId) {
    return 'المصدر: $workingId';
  }

  @override
  String get plannedPagesTitle => 'الصفحات المخططة (هيكل التوجيه)';

  @override
  String get pageCollection => 'المجموعة';

  @override
  String get pageArtifact => 'تفاصيل القطعة';

  @override
  String get pageCategories => 'التصنيفات';

  @override
  String get pageSearch => 'البحث';

  @override
  String get pageFavorites => 'المفضلة';

  @override
  String get pageAbout => 'عن المتحف';

  @override
  String get pageExplore => 'استكشف المزيد';

  @override
  String get pageSettings => 'الإعدادات';

  @override
  String plannedInPhase(int phase) {
    return 'مخطط لها في المرحلة $phase';
  }

  @override
  String placeholderBody(int phase) {
    return 'لم تُبنَ هذه الصفحة بعد. موعدها في المرحلة $phase من خطة التطوير.';
  }

  @override
  String artifactIdValue(String artifactId) {
    return 'الرقم الدائم: $artifactId';
  }

  @override
  String get backToStart => 'العودة إلى البداية';

  @override
  String get notFoundTitle => 'الصفحة غير موجودة';

  @override
  String notFoundBody(String path) {
    return 'لا توجد صفحة على العنوان $path.';
  }

  @override
  String get loadingLabel => 'جارٍ التحميل';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get close => 'إغلاق';

  @override
  String get done => 'تم';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get changeLanguage => 'تغيير اللغة';

  @override
  String get languageShortArabic => 'ع';

  @override
  String get languageShortEnglish => 'EN';

  @override
  String get displayOptions => 'خيارات العرض';

  @override
  String copiedValue(String value) {
    return 'تم نسخ $value';
  }

  @override
  String get stateOn => 'مفعّل';

  @override
  String get stateOff => 'معطّل';

  @override
  String get reduceMotionLabel => 'تقليل الحركة';

  @override
  String get reduceMotionHint => 'استبدال الحركة بتلاشٍ قصير';

  @override
  String get reduceTransparencyLabel => 'تقليل الشفافية';

  @override
  String get reduceTransparencyHint =>
      'زجاج معتم دون ضبابية — أخفّ على الأجهزة الأقدم';

  @override
  String get systemReducedMotion =>
      'جهازك يطلب تقليل الحركة، لذا تبقى الحركة مخففة.';

  @override
  String get themeShortSystem => 'النظام';

  @override
  String get themeShortLight => 'فاتح';

  @override
  String get themeShortDark => 'داكن';

  @override
  String get themeShortMidnight => 'منتصف الليل';

  @override
  String get splashSecondaryLine =>
      'Archaeology Educational Museum · Kafr El-Sheikh University';

  @override
  String get skipIntro => 'تخطٍّ';

  @override
  String get onboardingSkip => 'تخطٍّ';

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get onboardingBack => 'السابق';

  @override
  String get onboardingStart => 'ابدأ الجولة';

  @override
  String onboardingStepLabel(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get onboarding1Title => 'اكتشف التراث المصري';

  @override
  String get onboarding1Body =>
      'مجموعة مختارة من القطع الأثرية المصرية، موثّقة كما وردت في مصادرها، ومعروضة بعناية أكاديمية.';

  @override
  String get onboarding2Title => 'استكشف القطع الأثرية';

  @override
  String get onboarding2Body =>
      'تصفّح المجموعة حسب الفئة والمتحف والحقبة، واقرأ تفاصيل كل قطعة كما وثّقها المصدر.';

  @override
  String get onboardingPreviewModel => 'نموذج معاينة';

  @override
  String get reviewToolsTitle => 'مراجعة المرحلة الثانية';

  @override
  String get reviewToolsBody =>
      'معاينة نظام التصميم وشاشات التعريف، لمراجعة تصميم المرحلة الثانية.';

  @override
  String get openDesignSystem => 'افتح نظام التصميم';

  @override
  String get replayIntroduction => 'إعادة عرض المقدّمة';

  @override
  String get dsTitle => 'نظام التصميم';

  @override
  String get dsVersion => 'خزانة العرض · المرحلة الثانية';

  @override
  String get dsSectionFoundations => 'الأساسيات';

  @override
  String get dsSectionComponents => 'المكونات';

  @override
  String get dsSectionMotion => 'الحركة';

  @override
  String get dsFoundationsEyebrow => 'الأساسيات البصرية';

  @override
  String get dsFoundationsTitle => 'عمارة خزانة العرض المتحفية';

  @override
  String get dsFoundationsIntro =>
      'مبادئ اللون والخطوط والزجاج المعماري الطبيعي والمسافات التي تشكّل الهوية البصرية للمتحف التعليمي لقسم الآثار.';

  @override
  String get dsPaletteEyebrow => 'الهوية اللونية';

  @override
  String get dsPaletteTitle => 'لوحة الألوان';

  @override
  String get dsPaletteHint =>
      'اختر لوناً لنسخ رمزه. تبيّن الشارة تباين أفضل لون نص عليه.';

  @override
  String get colorDeepGreen => 'أخضر المتحف العميق';

  @override
  String get colorDarkGreen => 'أخضر داكن';

  @override
  String get colorGold => 'ذهب عتيق مطفأ';

  @override
  String get colorSand => 'رمال دافئة';

  @override
  String get colorIvory => 'عاج المتحف';

  @override
  String get colorBrown => 'بني أثري';

  @override
  String get colorDeepGreenRole => 'الهوية والأزرار الرئيسية';

  @override
  String get colorDarkGreenRole => 'النص وقاعة المساء';

  @override
  String get colorGoldRole => 'لمسات دقيقة، أقل من 5% من الشاشة';

  @override
  String get colorSandRole => 'بقع الضوء والأسطح الدافئة';

  @override
  String get colorIvoryRole => 'قاعة النهار والنص على الداكن';

  @override
  String get colorBrownRole => 'النص الثانوي والظلال الدافئة';

  @override
  String get contrastFail => 'أقل من AA';

  @override
  String get contrastLargeOnly => 'AA للنص الكبير';

  @override
  String get dsContrastEyebrow => 'إمكانية الوصول';

  @override
  String get dsContrastTitle => 'فحص التباين المباشر';

  @override
  String get dsContrastIntro =>
      'محسوبة من المظهر الحالي. يتطلب WCAG 2.2 نسبة 4.5:1 للنص و3:1 للنص الكبير والأيقونات.';

  @override
  String get contrastBodyText => 'النص الأساسي على الصفحة';

  @override
  String get contrastMutedText => 'النص الثانوي على الصفحة';

  @override
  String get contrastAccent => 'العنوان التمهيدي الذهبي على الصفحة';

  @override
  String get contrastPrimaryButton => 'نص الزر الرئيسي';

  @override
  String get contrastGlassText => 'النص الأساسي على الزجاج العادي';

  @override
  String get dsTypeEyebrow => 'الخطوط العربية واللاتينية';

  @override
  String get dsTypeTitle => 'الخطوط والمقياس الطباعي';

  @override
  String get typeSampleHeadline => 'عنوان القسم';

  @override
  String get typeSampleBody =>
      'نص فقرة تجريبي يوضح مقاس النص الأساسي وتباعد الأسطر وعرض القراءة.';

  @override
  String get typeSampleCaption => 'تعليق توضيحي';

  @override
  String get typeDiacriticsTitle =>
      'التشكيل والاتجاه المختلط — نصوص مطابقة لبيانات القطع';

  @override
  String get dsGlassEyebrow => 'العمق والشفافية';

  @override
  String get dsGlassTitle => 'مستويات الزجاج';

  @override
  String get glassSubtle => 'خفيف';

  @override
  String get glassRegular => 'عادي';

  @override
  String get glassElevated => 'مرتفع';

  @override
  String get glassSubtleUse => 'اللوحات المضمّنة والعناصر المجمّعة';

  @override
  String get glassRegularUse => 'البطاقات';

  @override
  String get glassElevatedUse => 'التنقل والنوافذ والأوراق السفلية';

  @override
  String glassSpec(int fill, int blur) {
    return 'تعبئة $fill% · ضبابية $blur';
  }

  @override
  String get glassReducedNote =>
      'الشفافية مخففة: يُرسم الزجاج معتماً دون ضبابية.';

  @override
  String get dsSpaceEyebrow => 'الإيقاع الهندسي';

  @override
  String get dsSpaceTitle => 'المسافات والزوايا ونقاط التحوّل';

  @override
  String get spacingScale => 'مقياس المسافات (بكسل)';

  @override
  String get radiusScale => 'استدارة الزوايا';

  @override
  String get radiusUse8 => 'الشرائح والعناصر الصغيرة';

  @override
  String get radiusUse12 => 'مربعات الأيقونات';

  @override
  String get radiusUse16 => 'الأزرار والحقول';

  @override
  String get radiusUse24 => 'البطاقات';

  @override
  String get radiusUse32 => 'اللوحات والأوراق ومنصة العرض';

  @override
  String get radiusUseFull => 'الأزرار الدائرية والشارات';

  @override
  String get breakpointsTitle => 'نقاط التحوّل';

  @override
  String get windowMobile => 'جوال';

  @override
  String get windowTablet => 'جهاز لوحي';

  @override
  String get windowLaptop => 'حاسوب محمول';

  @override
  String get windowDesktop => 'حاسوب مكتبي';

  @override
  String currentWindow(String name, int width) {
    return 'النافذة الحالية: $name · $width بكسل';
  }

  @override
  String get dsComponentsEyebrow => 'مكونات الواجهة';

  @override
  String get dsComponentsTitle => 'المكونات';

  @override
  String get dsComponentsIntro =>
      'كل مكوّن أدناه تفاعلي: جرّبه بالفأرة واللمس ولوحة المفاتيح.';

  @override
  String get compButtons => 'الأزرار';

  @override
  String get btnPrimary => 'إجراء أساسي';

  @override
  String get btnSecondary => 'إجراء ثانوي';

  @override
  String get btnQuiet => 'إجراء هادئ';

  @override
  String get btnDisabled => 'غير متاح';

  @override
  String get btnLoading => 'تشغيل مهمة توضيحية';

  @override
  String get btnDestructive => 'إعادة الضبط';

  @override
  String get iconButtonsLabel => 'أزرار الأيقونات';

  @override
  String actionTriggered(String label) {
    return 'عرض توضيحي: تم الضغط على «$label». لا ينفّذ هذا النموذج أي إجراء.';
  }

  @override
  String get savedMessage => 'انتهت المهمة التوضيحية: لم يُحفظ أي شيء.';

  @override
  String get tipZoomIn => 'تكبير';

  @override
  String get tipZoomOut => 'تصغير';

  @override
  String get tipResetView => 'إعادة ضبط العرض';

  @override
  String get tipFullscreen => 'ملء الشاشة';

  @override
  String get tipExitFullscreen => 'الخروج من ملء الشاشة';

  @override
  String get tipAutoRotate => 'تدوير تلقائي';

  @override
  String get compCards => 'البطاقات';

  @override
  String get cardInteractiveTitle => 'بطاقة تفاعلية';

  @override
  String get cardInteractiveBody =>
      'مرّر فوقها أو ركّز عليها أو اضغطها: ترتفع البطاقة بهدوء.';

  @override
  String get cardStaticTitle => 'بطاقة ثابتة';

  @override
  String get cardStaticBody => 'للمحتوى المجمّع دون إجراء.';

  @override
  String get compDashboard => 'بطاقات لوحة التحكم';

  @override
  String get metricThemes => 'مظاهر بصرية';

  @override
  String get metricComponents => 'مكوّنات زجاجية';

  @override
  String get metricBreakpoints => 'نقاط تحوّل التخطيط';

  @override
  String get metricCaption => 'محسوبة من نظام التصميم هذا';

  @override
  String get compNavigation => 'التنقل';

  @override
  String get navigationNote =>
      'عرض توضيحي: يُستخدم الشريط السفلي على الجوال، وتستخدم الأجهزة اللوحية والحواسيب الشريط الجانبي لهذه الصفحة.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get compInputs => 'البحث والاختيار';

  @override
  String get searchHint => 'ابحث في الأمثلة';

  @override
  String searchEcho(String query) {
    return 'كتبت: $query';
  }

  @override
  String get sortLabel => 'الترتيب حسب';

  @override
  String get sortNewest => 'الأحدث أولاً';

  @override
  String get sortOldest => 'الأقدم أولاً';

  @override
  String get sortAlphabetical => 'أبجدياً';

  @override
  String get compForm => 'عناصر النماذج';

  @override
  String get formDemoNote => 'نموذج توضيحي — لا يُرسَل أو يُحفَظ أي شيء.';

  @override
  String get formNameLabel => 'الاسم الكامل';

  @override
  String get formNameHint => 'اسمك';

  @override
  String get formNameRequired => 'يرجى إدخال الاسم.';

  @override
  String get formNameTooShort => 'يجب أن يتكون الاسم من حرفين على الأقل.';

  @override
  String get formEmailLabel => 'البريد الإلكتروني';

  @override
  String get formEmailHelper =>
      'نص مساعد توضيحي: لا يرسل هذا النموذج التوضيحي أي شيء.';

  @override
  String get formEmailInvalid => 'أدخل بريداً إلكترونياً صحيحاً.';

  @override
  String get formTopicLabel => 'الموضوع';

  @override
  String get formTopicHint => 'اختر موضوعاً';

  @override
  String get formTopicResearch => 'خيار توضيحي 1';

  @override
  String get formTopicEducation => 'خيار توضيحي 2';

  @override
  String get formTopicOther => 'أخرى';

  @override
  String get formTopicRequired => 'اختر موضوعاً.';

  @override
  String get formGroupVisit => 'زيارة جماعية';

  @override
  String get formAgree => 'أؤكد خانة الاختيار التوضيحية هذه';

  @override
  String get formAgreeRequired => 'يرجى تأكيد قراءة الإرشادات.';

  @override
  String get formSubmit => 'تحقّق من النموذج';

  @override
  String get formReset => 'مسح';

  @override
  String get formSuccessTitle => 'النموذج صالح';

  @override
  String get formSuccessBody => 'اجتازت جميع الحقول التحقق. لم يُرسَل أي شيء.';

  @override
  String get compSettings => 'عناصر الإعدادات';

  @override
  String get settingsTilesNote =>
      'تغيّر هذه العناصر الإعدادات الفعلية لهذا المتصفح.';

  @override
  String get compOverlays => 'النوافذ والأوراق';

  @override
  String get openDialog => 'فتح نافذة';

  @override
  String get openConfirm => 'فتح نافذة تأكيد';

  @override
  String get openSheet => 'فتح ورقة سفلية';

  @override
  String get dialogDemoTitle => 'عن هذه النافذة';

  @override
  String get dialogDemoBody =>
      'تُضبّب النوافذ الصفحة خلفها وتُعتّمها. اضغط Escape أو اختر خارج النافذة لإغلاقها.';

  @override
  String get confirmDemoTitle => 'إعادة ضبط إعدادات العرض؟';

  @override
  String get confirmDemoBody =>
      'يعود المظهر والحركة والشفافية إلى القيم الافتراضية، وتبقى اللغة كما هي.';

  @override
  String get confirmResultYes => 'أُعيد ضبط إعدادات العرض.';

  @override
  String get confirmResultNo => 'لم يتغيّر شيء.';

  @override
  String get compHeaders => 'ترويسة القسم';

  @override
  String get headerSampleEyebrow => 'عنوان تمهيدي';

  @override
  String get headerSampleSubtitle =>
      'عنوان فرعي اختياري يشرح القسم في سطر أو سطرين.';

  @override
  String get compStates => 'حالات التغذية الراجعة';

  @override
  String get stateLoading => 'التحميل';

  @override
  String get stateSkeleton => 'الهيكل المؤقت';

  @override
  String get stateEmptyTitle => 'لا توجد نتائج';

  @override
  String get stateEmptyBody => 'جرّب بحثاً آخر أو امسح عوامل التصفية.';

  @override
  String get stateErrorTitle => 'تعذّر الاتصال';

  @override
  String get stateErrorBody => 'خطأ توضيحي. أعد المحاولة لترى الاسترداد.';

  @override
  String get stateSuccessTitle => 'اكتمل الإجراء';

  @override
  String get stateSuccessBody => 'انتهى الإجراء بنجاح.';

  @override
  String get dsMotionEyebrow => 'الحركة';

  @override
  String get dsMotionTitle => 'الحركة';

  @override
  String get dsMotionIntro =>
      'حركة هادئة وهادفة. عند تقليل الحركة تتحول إلى تلاشٍ قصير.';

  @override
  String get motionStatusTitle => 'تقليل الحركة';

  @override
  String motionDeviceSetting(String state) {
    return 'إعداد الجهاز: $state';
  }

  @override
  String get motionEffectiveOn => 'الحركة مخففة الآن.';

  @override
  String get motionEffectiveOff => 'الحركة الكاملة مفعّلة.';

  @override
  String get motionTokensTitle => 'المدد والمنحنيات';

  @override
  String get play => 'تشغيل';

  @override
  String get replay => 'إعادة التشغيل';

  @override
  String get tokenMicro => 'دقيقة — التمرير والضغط';

  @override
  String get tokenFast => 'سريعة — المفاتيح والأيقونات';

  @override
  String get tokenMedium => 'قياسية — المكونات';

  @override
  String get tokenEmphasis => 'مؤكدة — الصفحات';

  @override
  String get tokenCinematic => 'سينمائية — الظهور';

  @override
  String get motionEntranceTitle => 'الظهور المتتابع';

  @override
  String get motionParallaxTitle => 'اختلاف المنظر';

  @override
  String get motionParallaxPointer => 'حرّك الفأرة فوق المشهد (الحاسوب).';

  @override
  String get motionParallaxScroll =>
      'مرّر الصفحة: تتحرك الخلفية أبطأ من النافذة.';

  @override
  String get motionHoverTitle => 'التمرير والتفاعل المغناطيسي';

  @override
  String get motionHoverNote =>
      'على الحاسوب يميل الزر قليلاً نحو المؤشر، ولا يتأثر اللمس.';

  @override
  String get magneticButton => 'زر مغناطيسي';

  @override
  String get motionRevealTitle => 'الظهور عند التمرير';

  @override
  String get motionRevealNote =>
      'تظهر هذه البطاقات أول مرة تدخل فيها مجال الرؤية.';

  @override
  String revealCard(int number) {
    return 'بطاقة $number';
  }

  @override
  String get motionTransitionTitle => 'انتقال الصفحات';

  @override
  String get motionTransitionNote =>
      'تلاشٍ متتابع مع ارتفاع طفيف. افتح قسماً آخر لتراه.';

  @override
  String get motionTokensNote =>
      'اضغط «تشغيل» لترى علامةً تعبر المسار بهذه المدة وهذا المنحنى. وعند تقليل الحركة تظهر العلامة في نهاية المسار بتلاشٍ قصير بدلاً من التنقّل.';

  @override
  String get motionCurveStandard => 'منحنى قياسي';

  @override
  String get motionCurveEmphasized => 'منحنى تباطؤ مؤكَّد';

  @override
  String motionDurationSemantics(int ms) {
    return '$ms ملّي ثانية';
  }

  @override
  String motionEntranceNote(int step, int max) {
    return 'يبدأ كل مربع بعد الذي قبله بـ$step ملّي ثانية، ولا يتجاوز انتظار التتابع كله $max ملّي ثانية.';
  }

  @override
  String motionStaggerTile(int number, int ms) {
    return 'المربع $number، يبدأ بعد $ms ملّي ثانية';
  }

  @override
  String get motionDemoStill =>
      'تقليل الحركة مفعّل، لذا تبقى هذه العيّنة ثابتة.';

  @override
  String get headerSampleTitle => 'عنوان القسم';

  @override
  String zoomLevel(int percent) {
    return 'مستوى التكبير: $percent%';
  }

  @override
  String get compBtnVariants => 'الأنواع';

  @override
  String get compBtnStates => 'الحالات';

  @override
  String get compBtnLarge => 'الحجم الكبير';

  @override
  String paletteCopyFailed(String value) {
    return 'تعذّر نسخ $value في هذا المتصفح.';
  }

  @override
  String contrastRatioSpoken(String ratio, String rating) {
    return 'نسبة التباين $ratio إلى 1، $rating';
  }

  @override
  String get contrastSampleGlyph => 'أب';

  @override
  String contrastSummary(int passed, int total) {
    return 'الأزواج التي تحقق مستوى AA للنص الأساسي: $passed من $total';
  }

  @override
  String get typeRoleDisplay => 'نص العرض';

  @override
  String get typeRoleHeadline => 'عنوان رئيسي';

  @override
  String get typeRoleTitle => 'عنوان';

  @override
  String get typeRoleBody => 'نص أساسي';

  @override
  String get typeRoleLabel => 'تسمية';

  @override
  String typeRoleSpec(int size, int weight) {
    return '$size بكسل · وزن $weight';
  }

  @override
  String get typeSampleTitle => 'عنوان فرعي';

  @override
  String get typeFontsHeadings => 'العناوين';

  @override
  String get typeFontsText => 'النصوص';

  @override
  String get glassLevelsNote =>
      'يضبّب كل مستوى النقش الذي خلفه. المستويات الأعلى أكثر عتامة قليلاً، ولا تزداد حوافها سطوعاً.';

  @override
  String breakpointFrom(int width) {
    return 'من $width بكسل';
  }

  @override
  String get windowCurrent => 'الحالية';

  @override
  String get componentsDemoNotice =>
      'هذه نماذج توضيحية. تستجيب للفأرة واللمس ولوحة المفاتيح، لكن الأزرار والبطاقات والبحث والنماذج هنا تكتفي بالإشارة إلى ما ضُغط: لا يُحفظ شيء ولا يُفتح ولا يُبحث ولا يُرسل. إعدادات العرض وحدها حقيقية (السمة واللغة والحركة والشفافية، وزر إعادة الضبط الذي يستعيدها بعد التأكيد).';

  @override
  String get demoToggleTip => 'زر تبديل (عرض توضيحي)';

  @override
  String get demoIconTip => 'زر أيقونة (عرض توضيحي)';

  @override
  String get demoChip => 'عرض توضيحي';

  @override
  String get contrastMutedGlass => 'النص الثانوي على الزجاج العادي';

  @override
  String get contrastAccentGlass => 'العنوان التمهيدي الذهبي على الزجاج العادي';

  @override
  String get dsContrastWorstCase =>
      'يُقاس كل زوج على لون الصفحة المسطّح وحيث تبلغ بقع الضوء في خلفية المعرض أشدّها (وللزجاج: على الزجاج فوقها). تُعرض أدنى نسبة مع الخلفية التي قيست عليها.';

  @override
  String get navHomePublic => 'الرئيسية';

  @override
  String get navMore => 'المزيد';

  @override
  String get navMenu => 'القائمة';

  @override
  String get siteName => 'المتحف التعليمي لقسم الآثار';

  @override
  String get siteFullName =>
      'المتحف التعليمي لقسم الآثار - كلية الآداب - جامعة كفر الشيخ';

  @override
  String get facultyName => 'كلية الآداب';

  @override
  String get universityName => 'جامعة كفر الشيخ';

  @override
  String get skipToContent => 'تخطَّ إلى المحتوى';

  @override
  String get fieldName => 'اسم القطعة';

  @override
  String get fieldCurrentCity => 'المدينة الحالية';

  @override
  String get fieldMuseum => 'المتحف الذي يحوي القطعة';

  @override
  String get fieldDate => 'تاريخ القطعة';

  @override
  String get fieldMuseumNumber => 'الرقم المتحفي للقطعة';

  @override
  String get fieldMaterialsTechniques => 'مواد وتقنيات صنع القطعة';

  @override
  String get fieldDimensions => 'ابعاد القطعة';

  @override
  String get fieldPeriodDynasty => 'الفترة ، الاسرة الحاكمة';

  @override
  String get fieldProvenance => 'مكان صنع القطعة او العثور عليها';

  @override
  String get fieldDescription => 'وصف القطعة';

  @override
  String get notProvided => 'غير متوفر';

  @override
  String get englishNotAvailable => 'الترجمة الإنجليزية غير متوفرة بعد';

  @override
  String get englishNotAvailableBody =>
      'النص أدناه هو النص العربي الأصلي من كتالوج المتحف. تُضاف الترجمة الإنجليزية عند توفر ترجمة مراجَعة فقط، ولا تُستخدم الترجمة الآلية.';

  @override
  String get photoPending => 'صورة القطعة قيد الإعداد';

  @override
  String get photoPendingSemantics => 'لا توجد صورة لهذه القطعة بعد';

  @override
  String get proposedCategory => 'تصنيف مقترح';

  @override
  String get categoriesProposedNote => 'تصنيف أولي مقترح، يخضع لمراجعة المتحف.';

  @override
  String get categoryRoyalSculpture => 'تماثيل ورؤوس ملكية';

  @override
  String get categoryDeities => 'المعبودات والآلهة';

  @override
  String get categoryPrivateIndividuals =>
      'تماثيل الأفراد (كهنة وكتبة وموظفون)';

  @override
  String get categoryFunerary => 'آثار جنائزية';

  @override
  String get categoryStelae => 'لوحات ونقوش';

  @override
  String get periodOldKingdom => 'الدولة القديمة';

  @override
  String get periodNewKingdom => 'الدولة الحديثة';

  @override
  String get periodLatePeriod => 'العصر المتأخر';

  @override
  String get periodPtolemaic => 'العصر البطلمي';

  @override
  String get periodRoman => 'العصر الروماني';

  @override
  String artifactCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطعة',
      many: '$count قطعة',
      few: '$count قطع',
      two: 'قطعتان',
      one: 'قطعة واحدة',
      zero: 'لا توجد قطع',
    );
    return '$_temp0';
  }

  @override
  String get addToFavorites => 'أضف إلى المفضلة';

  @override
  String get removeFromFavorites => 'أزل من المفضلة';

  @override
  String get addedToFavorites => 'حُفظت في المفضلة';

  @override
  String get removedFromFavorites => 'أُزيلت من المفضلة';

  @override
  String get viewArtifact => 'عرض القطعة';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get exploreCollection => 'استكشف المجموعة';

  @override
  String get collectionLoadErrorTitle => 'تعذّر تحميل المجموعة';

  @override
  String get collectionLoadErrorBody =>
      'يُرجى المحاولة مرة أخرى. إذا استمرت المشكلة فأعد تحميل الصفحة.';

  @override
  String get collectionIntegrityError =>
      'لم تجتز بيانات المجموعة فحص السلامة، لذلك لا تُعرض.';

  @override
  String get footerNavigationTitle => 'استكشف';

  @override
  String get footerAboutTitle => 'المتحف';

  @override
  String get footerSourceNote => 'تُعرض نصوص القطع كما وردت في كتالوج المتحف.';

  @override
  String get footerPreviewNote =>
      'معاينة محلية: تُقرأ المجموعة من ملف الكتالوج (مُتحقَّق من سلامته؛ بيانات أولية قيد المراجعة).';

  @override
  String get backToTop => 'العودة إلى الأعلى';

  @override
  String get favoritesEyebrow => 'خزانتك الخاصة';

  @override
  String get favoritesLead => 'القطع التي حفظتها، مرتبةً من الأحدث حفظًا.';

  @override
  String favoritesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطعة محفوظة',
      many: '$count قطعة محفوظة',
      few: '$count قطع محفوظة',
      two: 'قطعتان محفوظتان',
      one: 'قطعة محفوظة واحدة',
      zero: 'لا توجد قطع محفوظة',
    );
    return '$_temp0';
  }

  @override
  String get favoritesClearAll => 'مسح الكل';

  @override
  String get favoritesClearTitle => 'هل تريد مسح جميع المفضلة؟';

  @override
  String get favoritesClearMessage =>
      'ستُزال جميع القطع المحفوظة من هذا المتصفح، ولا يمكن التراجع عن ذلك.';

  @override
  String get favoritesCleared => 'تم مسح المفضلة';

  @override
  String get favoritesEmptyTitle => 'خزانتك لا تزال فارغة';

  @override
  String get favoritesEmptyBody =>
      'اضغط على أيقونة القلب في أي قطعة لتحتفظ بها هنا لزيارتك القادمة.';

  @override
  String get favoritesLocalNote =>
      'تُحفظ المفضلة في هذا المتصفح على هذا الجهاز فقط، ولا ترتبط بأي حساب ولا تُزامَن.';

  @override
  String get favoritesUnavailableNote =>
      'بعض العناصر المحفوظة لم تعد ضمن المجموعة، لذلك لا تُعرض.';

  @override
  String get aboutEyebrow => 'عن المتحف';

  @override
  String get aboutHeroLead =>
      'يعرض هذا الموقع قطع ملف كتالوج كلية الآداب كما وردت فيه تمامًا.';

  @override
  String get aboutChaptersEyebrow => 'حكاية المتحف';

  @override
  String get aboutChaptersTitle => 'أربعة فصول من حكاية المتحف';

  @override
  String get aboutChaptersLead => 'النصوص الرسمية التي قدّمتها كلية الآداب.';

  @override
  String aboutChapterNumber(int number) {
    return 'الفصل $number';
  }

  @override
  String get aboutChapterIntroduction => 'مقدمة';

  @override
  String get aboutChapterMission => 'الرسالة';

  @override
  String get aboutChapterEducation => 'الأهمية التعليمية';

  @override
  String get aboutChapterFaculty => 'الكلية والجامعة';

  @override
  String get aboutFactsEyebrow => 'الموقع بالأرقام';

  @override
  String get aboutFactsTitle => 'ما يضمّه الكتالوج';

  @override
  String get aboutFactsLead =>
      'أرقام محسوبة من ملف الكتالوج المحمَّل في هذه الصفحة.';

  @override
  String get aboutStatArtifacts => 'القطع الأثرية';

  @override
  String get aboutStatMuseums => 'المتاحف';

  @override
  String get aboutStatCities => 'المدن';

  @override
  String get aboutStatCategories => 'التصنيفات المقترحة';

  @override
  String get aboutPrinciplesEyebrow => 'كيف يُعرض المحتوى';

  @override
  String get aboutPrinciplesTitle => 'أمانة في النقل عن المصدر';

  @override
  String get aboutFactVerbatimTitle => 'تُعرض كما وردت';

  @override
  String get aboutFactVerbatimBody =>
      'تُعرض نصوص كل قطعة حرفيًا كما وردت في ملف كتالوج كلية الآداب، دون تحرير أو تصحيح أو تلخيص.';

  @override
  String get aboutFactCategoriesTitle => 'تصنيفات مقترحة';

  @override
  String get aboutFactCategoriesBody =>
      'التصنيفات المستخدمة في التصفح اقتراح أولي لتيسير الوصول إلى القطع، وهي خاضعة للمراجعة.';

  @override
  String get aboutFactMediaTitle => 'الصور والتسجيلات الصوتية';

  @override
  String get aboutFactMediaBody =>
      'ستُضاف الصور والأدلة الصوتية بالعربية والإنجليزية تدريجيًا، وحتى ذلك الحين تُعرض لكل قطعة صورة بديلة تحمل علامة واضحة.';

  @override
  String get aboutFactEnglishTitle => 'النص الإنجليزي';

  @override
  String get aboutFactEnglishBody =>
      'لا يظهر النص الإنجليزي إلا عند توفر ترجمة مراجَعة، ولا تُستخدم الترجمة الآلية؛ وإلى ذلك الحين يُعرض النص العربي الأصلي.';

  @override
  String get aboutHowEyebrow => 'دليل الزيارة';

  @override
  String get aboutHowTitle => 'كيف تستخدم هذا المتحف';

  @override
  String get aboutHowBrowseTitle => 'تصفّح المجموعة';

  @override
  String get aboutHowBrowseBody =>
      'شاهد جميع القطع بترتيب الكتالوج، أو تصفّحها حسب التصنيف المقترح.';

  @override
  String get aboutHowSearchTitle => 'ابحث';

  @override
  String get aboutHowSearchBody =>
      'ابحث في نصوص الكتالوج العربية وضيّق النتائج باستخدام عوامل التصفية.';

  @override
  String get aboutHowFavoritesTitle => 'احفظ المفضلة';

  @override
  String get aboutHowFavoritesBody =>
      'اضغط على أيقونة القلب لتحتفظ بالقطع في هذا المتصفح لزيارة لاحقة.';

  @override
  String get aboutHowLinksTitle => 'روابط دائمة ورموز QR';

  @override
  String aboutHowLinksBody(String example) {
    return 'لكل قطعة معرّف دائم، مثل $example، وعنوان خاص بها يمكن لرمز QR أن يفتحه مباشرة.';
  }

  @override
  String get aboutBrowseCategories => 'تصفّح حسب التصنيف';

  @override
  String get aboutOpenSearch => 'افتح البحث';

  @override
  String get aboutOpenFavorites => 'افتح المفضلة';

  @override
  String get aboutClosingTitle => 'ابدأ زيارتك';

  @override
  String get settingsEyebrow => 'التفضيلات';

  @override
  String get settingsLead =>
      'اختر طريقة عرض المتحف وقراءته في هذا المتصفح، وتُحفظ التغييرات على هذا الجهاز.';

  @override
  String get settingsDisplaySection => 'اللغة والمظهر';

  @override
  String get settingsLanguageHint =>
      'تبقى نصوص القطع بالعربية الأصلية في كلتا اللغتين.';

  @override
  String get settingsThemeHint =>
      'خيار «النظام» يتبع إعداد الوضع الفاتح أو الداكن في جهازك.';

  @override
  String get settingsComfortSection => 'الراحة وإمكانية الوصول';

  @override
  String get settingsAccountSection => 'الحساب';

  @override
  String get settingsAccountTitle => 'تسجيل الدخول غير متاح بعد';

  @override
  String get settingsAccountBody =>
      'سيُتاح تسجيل الدخول في مرحلة لاحقة. لا تحتاج إلى حساب لزيارة المتحف، وتُحفظ تفضيلاتك ومفضلتك في هذا المتصفح.';

  @override
  String get settingsAppInfoSection => 'معلومات التطبيق';

  @override
  String get settingsAppNameLabel => 'التطبيق';

  @override
  String get settingsVersionLabel => 'الإصدار';

  @override
  String get settingsModeLabel => 'وضع التشغيل';

  @override
  String get settingsModeValue => 'معاينة محلية — Firebase غير مُهيَّأ';

  @override
  String get settingsDataSourceLabel => 'مصدر البيانات';

  @override
  String get settingsDataSourceValue =>
      'ملف الكتالوج (مُتحقَّق من سلامته؛ نسخة أولية قيد المراجعة)';

  @override
  String get settingsCatalogueLabel => 'الكتالوج';

  @override
  String get homeHeroEyebrow => 'قاعة العرض';

  @override
  String get homeHeroLead =>
      'مجموعة رقمية للقطع الأثرية الواردة في كتالوج الكلية، تُعرض نصوصها كما وردت تمامًا.';

  @override
  String get homeSearchArtifacts => 'ابحث في القطع';

  @override
  String get homeHeroArtLabel => 'صورة فوتوغرافية لمبنى كلية الآداب';

  @override
  String get homeStatsTitle => 'المجموعة بالأرقام';

  @override
  String homeStatArtifacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قطعة أثرية',
      many: 'قطعة أثرية',
      few: 'قطع أثرية',
      two: 'قطعتان أثريتان',
      one: 'قطعة أثرية',
      zero: 'قطعة أثرية',
    );
    return '$_temp0';
  }

  @override
  String homeStatMuseums(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متحف حافظ',
      many: 'متحفًا حافظًا',
      few: 'متاحف حافظة',
      two: 'متحفان حافظان',
      one: 'متحف حافظ',
      zero: 'متحف حافظ',
    );
    return '$_temp0';
  }

  @override
  String homeStatCities(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مدينة',
      many: 'مدينة',
      few: 'مدن',
      two: 'مدينتان',
      one: 'مدينة',
      zero: 'مدينة',
    );
    return '$_temp0';
  }

  @override
  String homeStatCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تصنيف مقترح',
      many: 'تصنيفًا مقترحًا',
      few: 'تصنيفات مقترحة',
      two: 'تصنيفان مقترحان',
      one: 'تصنيف مقترح',
      zero: 'تصنيف مقترح',
    );
    return '$_temp0';
  }

  @override
  String get homeStatsNote =>
      'أرقام محسوبة من بيانات الكتالوج المعروضة في هذا الموقع.';

  @override
  String get homeFeaturedEyebrow => 'من الكتالوج';

  @override
  String get homeFeaturedTitle => 'مختارات من المجموعة';

  @override
  String get homeFeaturedLead =>
      'اختيار تحريري أوّلي، إلى أن يحدد المتحف مختاراته.';

  @override
  String get homeCategoriesEyebrow => 'تصفّح حسب الموضوع';

  @override
  String get homeCategoriesTitle => 'التصنيفات المقترحة';

  @override
  String get homeCategoryOpenHint => 'افتح في المجموعة';

  @override
  String get homeStoryEyebrow => 'كيف يُعرض المتحف';

  @override
  String get homeStoryTitle => 'من صفحات الكتالوج إلى قاعة عرض رقمية';

  @override
  String get homeStoryLead =>
      'يعرض هذا الموقع الكتالوج كما كُتب، ولا يضيف إلا ما يساعدك على الوصول إلى كل قطعة والعودة إليها.';

  @override
  String get homeStoryVerbatimTitle => 'النصوص كما وردت';

  @override
  String get homeStoryVerbatimBody =>
      'يظهر كل اسم وتاريخ ووصف كما ورد في الكتالوج العربي تمامًا، دون أي تعديل.';

  @override
  String get homeStoryIdsTitle => 'عنوان دائم لكل قطعة';

  @override
  String homeStoryIdsBody(String id) {
    return 'لكل قطعة رقم تعريف دائم، مثل $id، وصفحة خاصة بها جاهزة للربط برمز QR.';
  }

  @override
  String get homeStoryCategoriesTitle => 'تصنيف أوّلي';

  @override
  String get homeStoryCategoriesBody =>
      'جُمعت القطع في تصنيفات مقترحة لتيسير التصفح، إلى أن يراجعها المتحف.';

  @override
  String get homeStoryLanguagesTitle => 'واجهة عربية وإنجليزية';

  @override
  String get homeStoryLanguagesBody =>
      'الواجهة متاحة باللغتين، وتبقى نصوص القطع بالعربية الأصلية إلى أن تتوفر ترجمة مراجَعة، ولا تُستخدم الترجمة الآلية.';

  @override
  String get homeStoryMediaTitle => 'الصور والتسجيلات الصوتية تباعًا';

  @override
  String get homeStoryMediaBody =>
      'ستُضاف الصور والأدلة الصوتية تباعًا كلما وفّرها المتحف، وحتى ذلك الحين تظهر لكل قطعة علامة واضحة تدل على أنها قيد الإعداد.';

  @override
  String get homeIntroPlaceholderTag => 'محتوى مؤقت';

  @override
  String get homeIntroPlaceholderTitle => 'تعريف المتحف';

  @override
  String get homeIntroPlaceholderBody =>
      'سيظهر هنا التعريف الرسمي للمتحف حين توفّره الكلية.';

  @override
  String get homeMuseumsEyebrow => 'أماكن حفظ القطع';

  @override
  String get homeMuseumsTitle => 'تصفّح حسب المتحف';

  @override
  String get homeMuseumsLead =>
      'المتاحف الحافظة للقطع كما وردت أسماؤها في الكتالوج، مع عدد القطع في كل منها.';

  @override
  String get homeClosingEyebrow => 'المجموعة كاملة';

  @override
  String get homeClosingTitle => 'ابدأ زيارتك';

  @override
  String get homeClosingBody =>
      'تصفّح جميع قطع الكتالوج، ورشّحها حسب التصنيف أو المتحف أو الفترة، واحفظ ما تودّ العودة إليه.';

  @override
  String get artifactBack => 'رجوع';

  @override
  String get artifactBreadcrumbLabel => 'أنت هنا';

  @override
  String get artifactTabPhotos => 'الصور';

  @override
  String get artifactStageTabsLabel => 'وسائط القطعة';

  @override
  String artifactPhotoSemantics(String index, String count, String name) {
    return 'الصورة $index من $count: $name';
  }

  @override
  String artifactPhotoShow(String index) {
    return 'اعرض الصورة $index';
  }

  @override
  String get artifactPhotoError => 'تعذّر تحميل هذه الصورة';

  @override
  String get artifactShare => 'مشاركة الرابط';

  @override
  String get artifactLinkCopied => 'نُسخ الرابط';

  @override
  String get artifactLinkShared => 'تمت مشاركة الرابط';

  @override
  String get artifactShareFailed => 'تعذّرت مشاركة الرابط';

  @override
  String get artifactDetailsTitle => 'بيانات الكتالوج';

  @override
  String get artifactCatalogueReference => 'مرجع الكتالوج';

  @override
  String artifactCatalogueReferenceBody(String id, String page) {
    return 'الرقم الدائم $id · الصفحة $page من الكتالوج المصدر';
  }

  @override
  String get artifactAudioTitle => 'الدليل الصوتي';

  @override
  String get artifactAudioLead =>
      'تسجيلات بالعربية والإنجليزية، ويمكن تشغيل كلٍّ منها أيًّا كانت لغة الواجهة.';

  @override
  String get artifactAudioArabic => 'العربية';

  @override
  String get artifactAudioEnglish => 'الإنجليزية';

  @override
  String get artifactAudioArabicRecording => 'التسجيل العربي';

  @override
  String get artifactAudioEnglishRecording => 'التسجيل الإنجليزي';

  @override
  String get artifactAudioUnavailable => 'التسجيل غير متوفر بعد';

  @override
  String artifactAudioPlay(String title) {
    return 'تشغيل $title';
  }

  @override
  String artifactAudioPause(String title) {
    return 'إيقاف $title مؤقتًا';
  }

  @override
  String artifactAudioSeek(String title) {
    return 'موضع التشغيل في $title';
  }

  @override
  String artifactAudioTime(String elapsed, String total) {
    return '$elapsed من $total';
  }

  @override
  String get artifactAudioLoading => 'جارٍ تحميل التسجيل';

  @override
  String get artifactAudioError => 'تعذّر تشغيل التسجيل';

  @override
  String get artifactRelatedTitle => 'قطع ذات صلة';

  @override
  String get artifactRelatedLead =>
      'اختيرت لاشتراكها في التصنيف المقترح أو المتحف أو الفترة.';

  @override
  String get artifactPrevious => 'القطعة السابقة';

  @override
  String get artifactNext => 'القطعة التالية';

  @override
  String artifactCataloguePosition(String index, String count) {
    return 'القطعة $index من $count بترتيب الكتالوج';
  }

  @override
  String get artifactNotFoundTitle => 'لم يُعثر على القطعة';

  @override
  String artifactNotFoundBody(String id) {
    return 'لا توجد في المجموعة قطعة تحمل الرقم $id.';
  }

  @override
  String get artifactBrowseCollection => 'تصفّح المجموعة';

  @override
  String get collectionEyebrow => 'المجموعة';

  @override
  String get collectionTitle => 'مجموعة القطع الأثرية';

  @override
  String get collectionLead =>
      'كل قطعة كما وردت في كتالوج المتحف. ابحث وصفِّ ورتِّب كما تشاء؛ يتبع عنوان الصفحة طريقة العرض الحالية، فيمكنك حفظه أو مشاركته.';

  @override
  String collectionOutOfTotal(int total) {
    return 'من أصل $total';
  }

  @override
  String get collectionSearchHint => 'ابحث بالاسم أو المتحف أو الرقم المتحفي';

  @override
  String get collectionFilterCategory => 'التصنيف (مقترح)';

  @override
  String get collectionFilterMuseum => 'المتحف';

  @override
  String get collectionFilterCity => 'المدينة';

  @override
  String get collectionFilterPeriod => 'الفترة';

  @override
  String get collectionFilterSort => 'الترتيب';

  @override
  String get collectionFilterAll => 'الكل';

  @override
  String get collectionSortCatalogue => 'ترتيب الكتالوج';

  @override
  String get collectionSortName => 'الاسم';

  @override
  String get collectionSortOldest => 'الأقدم أولًا';

  @override
  String get collectionSortNewest => 'الأحدث أولًا';

  @override
  String get collectionUndatedLast =>
      'تُدرج في النهاية القطع التي لا يتوفر لها تاريخ يمكن الترتيب به.';

  @override
  String get collectionLayoutLabel => 'طريقة العرض';

  @override
  String get collectionLayoutGrid => 'عرض شبكي';

  @override
  String get collectionLayoutList => 'عرض قائمة';

  @override
  String collectionFiltersButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'التصفية والترتيب ($count)',
      zero: 'التصفية والترتيب',
    );
    return '$_temp0';
  }

  @override
  String get collectionFiltersSheetTitle => 'التصفية والترتيب';

  @override
  String collectionShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'عرض $count نتيجة',
      many: 'عرض $count نتيجة',
      few: 'عرض $count نتائج',
      two: 'عرض نتيجتين',
      one: 'عرض نتيجة واحدة',
      zero: 'لا توجد نتائج',
    );
    return '$_temp0';
  }

  @override
  String get collectionResetFilters => 'إعادة الضبط';

  @override
  String get collectionActiveFilters => 'عوامل التصفية المفعّلة';

  @override
  String collectionSearchChip(String text) {
    return 'البحث: $text';
  }

  @override
  String collectionRemoveFilter(String label) {
    return 'إزالة عامل التصفية: $label';
  }

  @override
  String get collectionClearAll => 'مسح الكل';

  @override
  String get collectionEmptyTitle => 'لا توجد قطع تطابق هذا العرض';

  @override
  String get collectionEmptyBody => 'جرّب كلمات أخرى أو أزل بعض عوامل التصفية.';

  @override
  String get collectionClearFilters => 'مسح عوامل التصفية';

  @override
  String get collectionCategoriesLabel => 'تصفّح حسب التصنيف المقترح';

  @override
  String collectionOptionWithCount(String label, String count) {
    return '$label، $count';
  }

  @override
  String get collectionResultsHeading => 'النتائج';

  @override
  String get categoriesEyebrow => 'التصنيفات';

  @override
  String get categoriesTitle => 'تصفّح حسب التصنيف';

  @override
  String categoriesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تصنيف مقترح',
      many: '$count تصنيفًا مقترحًا',
      few: '$count تصنيفات مقترحة',
      two: 'تصنيفان مقترحان',
      one: 'تصنيف مقترح واحد',
      zero: 'لا توجد تصنيفات مقترحة',
    );
    return '$_temp0';
  }

  @override
  String get categoriesViewArtifacts => 'عرض القطع';

  @override
  String categoriesPanelSemantics(String name, String count) {
    return '$name، $count. يفتح المجموعة مصفّاةً بهذا التصنيف.';
  }

  @override
  String get categoriesSamplesLabel => 'من قطع هذا التصنيف';

  @override
  String get categoriesArabicName => 'الاسم العربي المقترح';

  @override
  String get categoriesEmptyTitle => 'لا توجد تصنيفات بعد';

  @override
  String get searchEyebrow => 'البحث';

  @override
  String get searchTitle => 'ابحث في المجموعة';

  @override
  String get searchFieldHint =>
      'الاسم أو المتحف أو الرقم المتحفي أو المدينة أو الفترة';

  @override
  String get searchFieldsLabel => 'الحقول التي يشملها البحث';

  @override
  String get searchAlsoFields =>
      'يشمل البحث أيضًا التواريخ والمواد والتقنيات وأماكن الصنع أو العثور والأرقام الدائمة، ولا يتأثر بالتشكيل ولا باختلاف صور الهمزة.';

  @override
  String get searchPrompt =>
      'ابدأ الكتابة للبحث في المجموعة، أو اختر أحد الاقتراحات.';

  @override
  String get searchSuggestionsTitle => 'اقتراحات من المجموعة';

  @override
  String get searchSuggestMuseums => 'المتاحف';

  @override
  String get searchSuggestPeriods => 'الفترات';

  @override
  String get searchSuggestNames => 'القطع';

  @override
  String searchSuggestionSemantics(String text, String count) {
    return 'ابحث عن $text، $count';
  }

  @override
  String get searchNameMatches => 'تطابق في اسم القطعة';

  @override
  String get searchOtherMatches => 'تطابق في حقول أخرى';

  @override
  String searchMatchedIn(String field) {
    return 'وُجد في: $field';
  }

  @override
  String get searchPermanentId => 'الرقم الدائم';

  @override
  String get searchNoResultsTitle => 'لا توجد نتائج لهذا البحث';

  @override
  String get searchNoResultsBody =>
      'تحقّق من الكتابة أو جرّب عددًا أقل من الكلمات.';

  @override
  String get searchOpenInCollection => 'افتح في المجموعة';

  @override
  String get artifactQrTitle => 'الرابط الدائم ورمز QR';

  @override
  String get artifactQrBody =>
      'امسح الرمز لفتح صفحة هذه القطعة. يحمل الرمز العنوان الدائم الذي لا يتغيّر عند تحديث المحتوى.';

  @override
  String get artifactQrPreviewNote =>
      'معاينة: يستخدم الرمز العنوان الحالي للموقع. تُولَّد الرموز النهائية لبطاقات المتحف بعد نشر الموقع على نطاقه الخاص.';

  @override
  String artifactQrSemantics(String url) {
    return 'رمز QR للرابط $url';
  }

  @override
  String get artifactAudioLeadPending =>
      'لا توجد تسجيلات لهذه القطعة بعد. سيُضاف هنا الدليل الصوتي بالعربية والإنجليزية عند توفيره.';

  @override
  String get pageCompare => 'المقارنة';

  @override
  String get pageGallery => 'معرض الصور';

  @override
  String get pageReading => 'وضع القراءة';

  @override
  String get pageAppearance => 'المظهر';

  @override
  String get compareAdd => 'أضف إلى المقارنة';

  @override
  String get compareRemove => 'أزل من المقارنة';

  @override
  String get compareAdded => 'أُضيفت القطعة إلى المقارنة';

  @override
  String get compareRemoved => 'أُزيلت القطعة من المقارنة';

  @override
  String compareFull(int max) {
    return 'يمكنك مقارنة $max قطع على الأكثر. أزل قطعة لتضيف أخرى.';
  }

  @override
  String compareTrayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطعة للمقارنة',
      few: '$count قطع للمقارنة',
      two: 'قطعتان للمقارنة',
      one: 'قطعة واحدة للمقارنة',
    );
    return '$_temp0';
  }

  @override
  String get compareTrayOpen => 'قارن';

  @override
  String get compareTrayClear => 'مسح المقارنة';

  @override
  String get compareTitle => 'قارن بين القطع';

  @override
  String get compareLead =>
      'جنبًا إلى جنب، كما وردت في الفهرس تمامًا. وما لم يُسجَّل من بيانات يُشار إليه بوضوح.';

  @override
  String get compareEmptyTitle => 'لا توجد قطع للمقارنة بعد';

  @override
  String get compareEmptyBody =>
      'اختر «أضف إلى المقارنة» على ما يصل إلى أربع قطع لتعرضها جنبًا إلى جنب.';

  @override
  String get compareBrowse => 'تصفّح المجموعة';

  @override
  String compareMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطعة مختارة غير موجودة في المجموعة فلم تُعرض.',
      few: '$count قطع مختارة غير موجودة في المجموعة فلم تُعرض.',
      two: 'قطعتان مختارتان غير موجودتين في المجموعة فلم تُعرضا.',
      one: 'قطعة واحدة مختارة غير موجودة في المجموعة فلم تُعرض.',
    );
    return '$_temp0';
  }

  @override
  String get compareCategory => 'التصنيف';

  @override
  String get compareOpenArtifact => 'افتح القطعة';

  @override
  String get galleryClose => 'أغلق المعرض';

  @override
  String get galleryPrevious => 'الصورة السابقة';

  @override
  String get galleryNext => 'الصورة التالية';

  @override
  String galleryCounter(int current, int total) {
    return 'الصورة $current من $total';
  }

  @override
  String get galleryNoImagesTitle => 'لا توجد صور بعد';

  @override
  String get galleryNoImagesBody =>
      'صور هذه القطعة قيد الإعداد، ولا تُعرض أي صورة أخرى بدلًا منها.';

  @override
  String get readingClose => 'أغلق وضع القراءة';

  @override
  String get readingTextSmaller => 'تصغير النص';

  @override
  String get readingTextLarger => 'تكبير النص';

  @override
  String get readingLineSpacingLabel => 'تباعد الأسطر';

  @override
  String get readingLineSpacingCompact => 'متقارب';

  @override
  String get readingLineSpacingComfortable => 'مريح';

  @override
  String get readingLineSpacingAiry => 'متباعد';

  @override
  String get readingNoDescription => 'لم يُسجِّل الفهرس وصفًا لهذه القطعة.';

  @override
  String get appearanceTitle => 'المظهر';

  @override
  String get appearanceLead =>
      'اختر مظهر المتحف. تُطبَّق التغييرات فورًا وتُحفظ في هذا المتصفح.';

  @override
  String get appearanceStyleLabel => 'نمط المظهر';

  @override
  String get appearanceStyleNaturalCalm => 'هدوء طبيعي';

  @override
  String get appearanceStyleNaturalCalmHint =>
      'عاجي دافئ وكريمي وأخضر مريمي هادئ. النمط المُوصى به.';

  @override
  String get appearanceStyleSoftMinimal => 'بساطة ناعمة';

  @override
  String get appearanceStyleSoftMinimalHint =>
      'أبيض دافئ ورمادي ناعم وبيج خفيف.';

  @override
  String get appearanceStyleBotanical => 'نباتي';

  @override
  String get appearanceStyleBotanicalHint =>
      'أخضر مريمي وزيتوني هادئ ودرجات ترابية.';

  @override
  String get appearanceStyleWarmHeritage => 'تراث دافئ';

  @override
  String get appearanceStyleWarmHeritageHint => 'رملي دافئ وبيج وطيني هادئ.';

  @override
  String get appearanceStyleMidnightCalm => 'سكينة الليل';

  @override
  String get appearanceStyleMidnightCalmHint =>
      'أخضر غابي عميق وفحمي ناعم، داكن دائمًا.';

  @override
  String get appearanceDirectionLabel => 'اتجاه الألوان';

  @override
  String get appearanceDirectionNatural => 'ألوان طبيعية';

  @override
  String get appearanceDirectionClassic => 'ألوان المتحف الكلاسيكية';

  @override
  String get appearanceRestoreRecommended => 'استعادة المظهر المُوصى به';

  @override
  String get appearanceForcedDarkStyle =>
      'نمط «سكينة الليل» داكن دائمًا. يبقى اختيارك للسمة محفوظًا ويعود عند اختيار نمط آخر.';

  @override
  String get appearanceForcedDarkMode =>
      'الوضع السينمائي داكن دائمًا. يبقى اختيارك للسمة محفوظًا ويعود عند اختيار وضع آخر.';

  @override
  String get appearanceOpen => 'خصّص المظهر';

  @override
  String get accentLabel => 'لون التمييز';

  @override
  String get accentAuto => 'لون النمط';

  @override
  String get accentSage => 'مريمي';

  @override
  String get accentForest => 'غابي';

  @override
  String get accentGold => 'ذهبي';

  @override
  String get accentTerracotta => 'طيني';

  @override
  String get accentOlive => 'زيتوني';

  @override
  String get accentSlate => 'أردوازي';

  @override
  String get backgroundToneLabel => 'الخلفية';

  @override
  String get backgroundToneAuto => 'خلفية النمط';

  @override
  String get backgroundToneWarm => 'دافئة';

  @override
  String get backgroundToneNeutral => 'محايدة';

  @override
  String get backgroundToneDeep => 'عميقة';

  @override
  String get surfaceToneLabel => 'لون الزجاج';

  @override
  String get surfaceToneClear => 'شفاف';

  @override
  String get surfaceTonePearl => 'لؤلؤي';

  @override
  String get surfaceToneTinted => 'مُلوَّن';

  @override
  String get glassClarityLabel => 'شفافية الزجاج';

  @override
  String get glassClarityClear => 'صافٍ';

  @override
  String get glassClarityBalanced => 'متوازن';

  @override
  String get glassClarityFrosted => 'مُصنفَر';

  @override
  String get glassIntensityLabel => 'انعكاسات الزجاج';

  @override
  String get glassIntensitySoft => 'خفيفة';

  @override
  String get glassIntensityStandard => 'عادية';

  @override
  String get glassIntensityRich => 'غنية';

  @override
  String get highContrastTextLabel => 'نص عالي التباين';

  @override
  String get highContrastTextHint => 'نص أدكن نهارًا وأسطع ليلًا لقراءة أيسر.';

  @override
  String get textSizeLabel => 'حجم النص';

  @override
  String get textSizeSmall => 'صغير';

  @override
  String get textSizeStandard => 'عادي';

  @override
  String get textSizeLarge => 'كبير';

  @override
  String get textSizeExtraLarge => 'كبير جدًا';

  @override
  String get imagePresentationLabel => 'حجم الصور';

  @override
  String get imagePresentationEditorial => 'كبيرة متوازنة';

  @override
  String get imagePresentationDominant => 'كبيرة جدًا';

  @override
  String get modeLabel => 'وضع التجربة';

  @override
  String get modeSheetTitle => 'كيف تودّ أن تزور المتحف؟';

  @override
  String modeButtonTooltip(String mode) {
    return 'وضع التجربة: $mode';
  }

  @override
  String get modeCinematic => 'سينمائي';

  @override
  String get modeCinematicHint =>
      'قاعة داكنة غامرة بصور كبيرة وأقل قدر من المشتتات.';

  @override
  String get modeClassic => 'المتحف الكلاسيكي';

  @override
  String get modeClassicHint => 'صفحات تحريرية دافئة لقراءة مريحة.';

  @override
  String get modeGallery => 'المعرض';

  @override
  String get modeGalleryHint => 'صور كبيرة جدًا مع أقل قدر من النصوص.';

  @override
  String get modeExplore => 'استكشاف';

  @override
  String get modeExploreHint => 'تصفّح غني بالبحث والتصنيفات وعوامل التصفية.';

  @override
  String get modeSelected => 'محدَّد';

  @override
  String get srchHint => 'ابحث في الأسماء والأوصاف والمتاحف والأرقام';

  @override
  String get srchScopeLabel => 'البحث في';

  @override
  String get srchScopeAll => 'كل الحقول';

  @override
  String get srchScopeName => 'الاسم';

  @override
  String get srchScopeDescription => 'الوصف';

  @override
  String get srchScopeMaterials => 'المواد';

  @override
  String srchChipInScope(String text, String scope) {
    return 'البحث: $text (في $scope)';
  }

  @override
  String get srchFilterDynasty => 'الأسرة';

  @override
  String srchDynastyLabel(int number) {
    return 'الأسرة $number';
  }

  @override
  String get srchSortRelevance => 'الأكثر تطابقًا';

  @override
  String get srchSidebarTitle => 'تنقية العرض';

  @override
  String srchSidebarActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عامل تصفية',
      few: '$count عوامل تصفية',
      two: 'عاملا تصفية',
      one: 'عامل تصفية واحد',
      zero: 'بلا تصفية',
    );
    return '$_temp0';
  }

  @override
  String get srchEmptyFilters =>
      'لا توجد قطعة تطابق كل عوامل التصفية هذه معًا. أزل أحدها، أو أبقِ على نص البحث وحده.';

  @override
  String get srchEmptyKeepText => 'أبقِ البحث وأزل عوامل التصفية';

  @override
  String get srchEmptyAllFields => 'ابحث في كل الحقول';

  @override
  String get srchEmptyArabicNote =>
      'نصوص الفهرس باللغة العربية الأصلية. ويمكن البحث أيضًا بأسماء التصنيفات والفترات بالإنجليزية (مثل «Deities» أو «New Kingdom»)، أما غيرها من الكلمات فجرّبها بالعربية.';

  @override
  String get srchAlsoEnglish =>
      'تعمل أسماء التصنيفات والفترات بالإنجليزية أيضًا، مثل «Deities» أو «New Kingdom».';

  @override
  String get srchDescriptionMatches => 'وُجدت في الوصف';

  @override
  String get srchFieldCategory => 'التصنيف المقترح';

  @override
  String get srchFieldPeriod => 'الفترة';

  @override
  String get srchRefineInCollection => 'صفِّ هذه النتائج ورتّبها';

  @override
  String get cmpHighlightDifferences => 'إبراز الاختلافات';

  @override
  String cmpDifferencesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صفًا مختلفًا',
      few: '$count صفوف مختلفة',
      two: 'صفان مختلفان',
      one: 'صف واحد مختلف',
      zero: 'لا توجد صفوف مختلفة',
    );
    return '$_temp0';
  }

  @override
  String cmpRowDiffers(String label) {
    return '$label: مختلف';
  }

  @override
  String get cmpPreviewRow => 'معاينة القطعة';

  @override
  String get cmpAddArtifact => 'أضف قطعة للمقارنة';

  @override
  String get cmpAddSheetTitle => 'أضف إلى المقارنة';

  @override
  String get cmpAddSearchHint => 'ابحث عن قطعة بالاسم أو الرقم';

  @override
  String get cmpAddNoResults => 'لا توجد قطعة تطابق هذا البحث.';

  @override
  String cmpSlotsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يمكن إضافة $count قطعة أخرى',
      few: 'يمكن إضافة $count قطع أخرى',
      two: 'يمكن إضافة قطعتين أخريين',
      one: 'يمكن إضافة قطعة واحدة أخرى',
      zero: 'اكتملت المقارنة',
    );
    return '$_temp0';
  }

  @override
  String cmpUnknownIds(String ids) {
    return 'غير موجودة في المجموعة فلم تُقارن: $ids';
  }

  @override
  String cmpTooMany(int max) {
    return 'يذكر الرابط أكثر من $max قطع؛ فتُقارن أول $max قطع فقط.';
  }

  @override
  String get cmpInvalid => 'تعذّرت إضافة هذه القطعة إلى المقارنة.';

  @override
  String get cmpOneMore =>
      'أضف قطعة أخرى على الأقل لتقارن بينها جنبًا إلى جنب.';

  @override
  String cmpRemoveNamed(String name) {
    return 'أزل «$name» من المقارنة';
  }

  @override
  String get cmpScrollHint => 'مرّر جانبًا لرؤية كل القطع.';

  @override
  String cmpTraySlots(int count, int max) {
    return '$count من $max مختارة';
  }

  @override
  String get artifactViewFullscreen => 'عرض بملء الشاشة';

  @override
  String artifactViewPhotoFullscreen(String index) {
    return 'اعرض الصورة $index بملء الشاشة';
  }

  @override
  String get artifactOpenReading => 'وضع القراءة';

  @override
  String get artifactActionsLabel => 'إجراءات القطعة';

  @override
  String get artifactInfoPanelLabel => 'معلومات القطعة';

  @override
  String artifactFieldsRecorded(int recorded, int total) {
    return '$recorded من $total من حقول الكتالوج مسجّلة';
  }

  @override
  String get artifactAllFieldsTitle => 'بيانات الكتالوج كاملة';

  @override
  String get artifactScrollForDetails => 'مرّر لأسفل لقراءة بيانات القطعة';

  @override
  String get galleryZoomIn => 'تكبير';

  @override
  String get galleryZoomOut => 'تصغير';

  @override
  String get galleryZoomReset => 'إعادة الحجم الأصلي';

  @override
  String galleryZoomLevel(int percent) {
    return '$percent٪';
  }

  @override
  String get galleryThumbnails => 'صور القطعة';

  @override
  String get galleryLoading => 'جارٍ تحميل الصورة…';

  @override
  String get galleryErrorBody => 'تحقّق من الاتصال ثم حاول مرة أخرى.';

  @override
  String get galleryBackToArtifact => 'العودة إلى القطعة';

  @override
  String get galleryKeyboardHint =>
      'الأسهم: السابقة / التالية · + −: التكبير · Esc: الإغلاق';

  @override
  String get readingTextSizeLabel => 'حجم النص';

  @override
  String readingTextSizeValue(int percent) {
    return '$percent٪';
  }

  @override
  String get readingTextSizeReset => 'الحجم الافتراضي';

  @override
  String get readingLanguageLabel => 'لغة الواجهة';

  @override
  String get readingSourceNote => 'يُعرض النص كما ورد في كتالوج المتحف تمامًا.';

  @override
  String get readingControlsLabel => 'إعدادات القراءة';

  @override
  String get apStudioEyebrow => 'تفضيلات الزائر';

  @override
  String get apStudioLead =>
      'جرّب مظهرًا وشاهده في المعاينة المباشرة. يحتفظ المتحف بمظهرك المحفوظ حتى تختار «تطبيق».';

  @override
  String get apStudioPreviewTitle => 'معاينة مباشرة';

  @override
  String get apStudioPreviewHint =>
      'مكوّنات حقيقية من المتحف مرسومة بالمظهر الذي تجرّبه.';

  @override
  String apStudioPreviewSemantics(String style, String direction) {
    return 'معاينة مباشرة لنمط $style، $direction';
  }

  @override
  String get apStudioPreviewVariantLabel => 'عاين في';

  @override
  String get apStudioShowPreview => 'أظهر المعاينة';

  @override
  String get apStudioHidePreview => 'أخفِ المعاينة';

  @override
  String get apStudioApply => 'تطبيق';

  @override
  String get apStudioDiscard => 'تجاهل التغييرات';

  @override
  String get apStudioUnsaved =>
      'تغييرات غير مطبّقة. ما زال المتحف يعرض مظهرك المحفوظ.';

  @override
  String get apStudioSaved => 'تعرض المعاينة مظهرك المحفوظ.';

  @override
  String get apStudioApplied => 'طُبِّق المظهر وحُفظ في هذا المتصفح.';

  @override
  String get apStudioRestored => 'استُعيد المظهر المُوصى به.';

  @override
  String get apStudioRestoreHint =>
      'تُطبِّق الاستعادة فورًا نمط «هدوء طبيعي» بألوان طبيعية وزجاج صافٍ.';

  @override
  String get apStudioDirectionHint => 'يحتفظ بالنمط ويغيّر عائلة ألوانه.';

  @override
  String get apStudioCustomiseTitle => 'الألوان';

  @override
  String get apStudioCustomiseHint =>
      'خيارات منتقاة فقط. يُفحص تباين النص ويُضبط تلقائيًا في كل تركيبة.';

  @override
  String get apStudioGlassTitle => 'الزجاج السائل';

  @override
  String get apStudioClarityHint =>
      '«صافٍ» يُظهر المتحف من خلفه كالماء النقي، و«مُصنفَر» ينشر الضوء أكثر.';

  @override
  String get apStudioIntensityHint =>
      'قوة الحافة المضيئة واللمعات الخفيفة على الزجاج.';

  @override
  String get apStudioReduceTransparencyNote =>
      'خيار «تقليل الشفافية» مُفعَّل، لذا يُرسم الزجاج شبه معتم. أوقفه من الإعدادات لترى هذه الخيارات كاملة.';

  @override
  String get apStudioThemeNote =>
      'تُختار السمة (فاتحة أو داكنة أو منتصف الليل أو النظام) من الإعدادات. المفتاح أعلاه يغيّر المعاينة فقط.';

  @override
  String get apStudioBackToSettings => 'كل الإعدادات';

  @override
  String get apStudioSampleTitle => 'القراءة على الزجاج';

  @override
  String get apStudioSampleBody =>
      'يبقى النص على الزجاج الشفاف مقروءًا في كل نمط.';

  @override
  String get apStudioSampleMuted => 'نص ثانوي';

  @override
  String get apStudioSamplePrimary => 'عرض التفاصيل';

  @override
  String get apStudioSampleSecondary => 'حفظ في المفضلة';

  @override
  String get apStudioSampleChipAll => 'الكل';

  @override
  String get stgExperienceHint =>
      'يغيّر التخطيطات وطريقة التصفّح، مع الاحتفاظ بمكانك في المتحف.';

  @override
  String get stgAppearanceHint =>
      'خمسة أنماط واتجاهان للألوان وألوان منتقاة وتفضيلات الزجاج السائل، مع معاينة مباشرة.';

  @override
  String stgAppearanceGlass(String clarity) {
    return 'الزجاج: $clarity';
  }

  @override
  String stgAppearanceAccent(String accent) {
    return 'التمييز: $accent';
  }

  @override
  String get stgImagesHintEditorial => 'صور كبيرة متوازنة مع معلومات القطعة.';

  @override
  String get stgImagesHintDominant => 'تملأ الصور معظم الشاشة مع نص أقل حولها.';

  @override
  String get stgImagesNote =>
      'يبقى العرض بملء الشاشة متاحًا في الحجمين. صور القطع قيد الإعداد، وكل مساحة صورة تُشير إلى ذلك.';

  @override
  String get stgTextSizeHint => 'يُطبَّق على المتحف كله مع حجم النص في جهازك.';

  @override
  String get stgReadingTitle => 'تفضيلات القراءة';

  @override
  String get stgReadingHint => 'يستخدمها وضع القراءة في صفحات القطع.';

  @override
  String get stgReadingScaleLabel => 'حجم نص القراءة';

  @override
  String stgReadingScaleValue(int percent) {
    return '$percent٪';
  }

  @override
  String get stgReadingSample => 'عرض قراءة مريح وتسلسل واضح وتباعد هادئ.';

  @override
  String get stgRestoreDefaults => 'استعادة التفضيلات الافتراضية';

  @override
  String get stgRestoreDefaultsTitle => 'استعادة التفضيلات الافتراضية؟';

  @override
  String get stgRestoreDefaultsBody =>
      'يعود وضع التجربة والمظهر والسمة وحجم الصور وحجم النص وتفضيلات القراءة وإمكانية الوصول إلى إعداداتها الافتراضية. وتبقى لغتك كما هي.';

  @override
  String get stgRestoreDefaultsConfirm => 'استعادة';

  @override
  String get stgRestoreDefaultsDone => 'استُعيدت التفضيلات الافتراضية.';

  @override
  String get stgHighContrastHint =>
      'يرفع تباين النص إلى 7:1 على الأقل في كل نمط.';

  @override
  String get navPrimaryLabel => 'التنقل الرئيسي';

  @override
  String get navMoreTooltip => 'مزيد من الصفحات والإعدادات';

  @override
  String navMoreCurrent(String page) {
    return 'الصفحة الحالية: $page';
  }

  @override
  String get navMoreExplore => 'استكشف المتحف';

  @override
  String get navMorePersonalize => 'خصّص زيارتك';

  @override
  String get navSearchTooltip => 'ابحث في المجموعة';

  @override
  String get browseCardPeriodLabel => 'العصر';

  @override
  String get browseStageEyebrow => 'على المنصّة';

  @override
  String get browseStagePrevious => 'القطعة السابقة';

  @override
  String get browseStageNext => 'القطعة التالية';

  @override
  String browseStageCounter(int current, int total) {
    return '$current من $total';
  }

  @override
  String get browseStageOpen => 'افتح صفحة القطعة';

  @override
  String get browseStageHint =>
      'اسحب أو استخدم مفاتيح الأسهم للتنقّل بين القطع.';

  @override
  String get browseWallEyebrow => 'المعرض';

  @override
  String get browseWallTitle => 'المجموعة على الجدار';

  @override
  String get browseWallNote =>
      'لم تُورَّد صور القطع بعد: يعرض كل إطار محرابًا فارغًا موسومًا، ولا تُستخدم أي صورة بديلة.';

  @override
  String get browseDiscoverEyebrow => 'الاستكشاف';

  @override
  String get browseDiscoverTitle => 'اكتشف المجموعة';

  @override
  String get browseDiscoverSearchHint => 'ابحث في الأسماء والأوصاف والمتاحف…';

  @override
  String get browseDiscoverAdvanced => 'البحث المتقدّم والتصفية';

  @override
  String get browseDiscoverCategories => 'تصفّح حسب التصنيف المقترح';

  @override
  String get browseDiscoverMuseums => 'تصفّح حسب المتحف';

  @override
  String get browseDiscoverAll => 'كل القطع';

  @override
  String get browseDiscoverSearchAction => 'ابحث';

  @override
  String get glassNotFoundEyebrow => 'خطأ 404';

  @override
  String get glassNotFoundLead =>
      'ربما كُتب العنوان بشكل غير صحيح، أو نُقلت الصفحة. يمكنك المتابعة من إحدى هذه القاعات:';

  @override
  String get glassNotFoundSearch => 'ابحث في المجموعة';

  @override
  String get enterMuseum => 'ادخل المتحف';

  @override
  String get settingsModeValueConnected => 'متصل — مشروع Firebase مُهيَّأ';

  @override
  String get adminCheckingAccess => 'جارٍ التحقق من صلاحية الإدارة…';

  @override
  String get adminAccessError =>
      'تعذّر التحقق من صلاحية الإدارة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get adminAccessUnauthenticated => 'سجّل الدخول بحساب مدير للمتابعة.';

  @override
  String get adminAccessDenied => 'هذا الحساب لا يملك صلاحية الإدارة.';

  @override
  String get adminSignInAction => 'تسجيل الدخول';

  @override
  String get adminSignInTitle => 'تسجيل دخول المدير';

  @override
  String get adminSignInSubtitle =>
      'سجّل الدخول بحساب المدير الذي تم إنشاؤه في وحدة تحكم Firebase.';

  @override
  String get adminSignInEmailLabel => 'البريد الإلكتروني';

  @override
  String get adminSignInPasswordLabel => 'كلمة المرور';

  @override
  String get adminSignInEmailRequired => 'أدخل بريدك الإلكتروني.';

  @override
  String get adminSignInPasswordRequired => 'أدخل كلمة المرور.';

  @override
  String get adminSignInSubmit => 'تسجيل الدخول';

  @override
  String get adminSignInInvalidEmail => 'عنوان البريد الإلكتروني غير صحيح.';

  @override
  String get adminSignInWrongCredentials =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get adminSignInTooManyRequests =>
      'عدد كبير من المحاولات. انتظر لحظة ثم حاول مرة أخرى.';

  @override
  String get adminSignInUserDisabled => 'تم تعطيل هذا الحساب.';

  @override
  String get adminSignInGenericError =>
      'تعذّر تسجيل الدخول. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get adminSignOut => 'تسجيل الخروج';

  @override
  String get adminDashboardTitle => 'لوحة التحكم';

  @override
  String get adminDashboardSubtitle =>
      'نظرة عامة على الكتالوج واختصارات سريعة.';

  @override
  String get adminDashboardStatsError =>
      'تعذّر تحميل الكتالوج. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get adminStatsTotal => 'إجمالي القطع';

  @override
  String get adminStatsPublished => 'المنشورة';

  @override
  String get adminStatsDrafts => 'المسودات';

  @override
  String get adminStatsNeedsAttention => 'ينقصها محتوى أو صوت';

  @override
  String get adminAddArtifact => 'إضافة قطعة';

  @override
  String get adminManageArtifacts => 'إدارة القطع';

  @override
  String get adminRecentlyUpdated => 'آخر الإضافات أو التعديلات';

  @override
  String get adminNoArtifactsYet => 'لا توجد قطع بعد';

  @override
  String get adminNoArtifactsYetMessage =>
      'أضف أول قطعة إلى الكتالوج لتظهر هنا.';

  @override
  String get adminSearchArtifacts =>
      'ابحث بالاسم أو التصنيف أو الفترة التاريخية';

  @override
  String get adminFilterAll => 'الكل';

  @override
  String get adminFilterPublished => 'منشورة';

  @override
  String get adminFilterDrafts => 'مسودة';

  @override
  String get adminDeleteConfirmTitle => 'حذف هذه القطعة؟';

  @override
  String adminDeleteConfirmMessage(String name) {
    return 'سيتم حذف \"$name\" نهائيًا. لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String get adminDeleteConfirmAction => 'حذف';

  @override
  String get adminEditArtifact => 'تعديل القطعة';

  @override
  String get adminArtifactNotFound => 'تعذّر العثور على هذه القطعة.';

  @override
  String get adminArtifactSaveError =>
      'تعذّر الحفظ. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get adminArtifactFormFields => 'بيانات القطعة';

  @override
  String get adminLanguageArabic => 'العربية';

  @override
  String get adminLanguageEnglish => 'الإنجليزية';

  @override
  String get adminCategoryLabel => 'التصنيف';

  @override
  String get adminCategoryHint => 'مثال: آلهة، ملوك، الحياة اليومية';

  @override
  String get adminArtifactPreview => 'معاينة';

  @override
  String get adminArtifactPreviewEmptyName => 'قطعة بلا اسم';

  @override
  String get adminArtifactNameRequired => 'أدخل الاسم بالعربية.';

  @override
  String get adminSaveDraft => 'حفظ كمسودة';

  @override
  String get adminPublish => 'نشر';

  @override
  String get adminFieldName => 'الاسم';

  @override
  String get adminFieldCurrentCity => 'المدينة الحالية';

  @override
  String get adminFieldMuseum => 'المتحف';

  @override
  String get adminFieldDate => 'التاريخ';

  @override
  String get adminFieldMuseumNumber => 'رقم المتحف';

  @override
  String get adminFieldMaterialsTechniques => 'الخامات والتقنيات';

  @override
  String get adminFieldDimensions => 'الأبعاد';

  @override
  String get adminFieldPeriodDynasty => 'الفترة / الأسرة';

  @override
  String get adminFieldProvenance => 'مصدر القطعة';

  @override
  String get adminFieldDescription => 'الوصف';

  @override
  String get adminAudioSectionTitle => 'الدليل الصوتي';

  @override
  String get adminAudioUnavailableBeforeSave =>
      'احفظ هذه القطعة أولاً لإضافة التسجيلات الصوتية.';

  @override
  String get adminAudioAttached => 'يوجد تسجيل مرفق.';

  @override
  String get adminAudioDelete => 'حذف';

  @override
  String get adminAudioDeleteConfirmTitle => 'هل تريد حذف هذا التسجيل؟';

  @override
  String get adminAudioDeleteConfirmMessage =>
      'لا يمكن التراجع عن هذا الإجراء. سيُحذف الدليل الصوتي لهذه اللغة من القطعة.';

  @override
  String get adminAudioRecordStart => 'تسجيل';

  @override
  String get adminAudioRecordPause => 'إيقاف التسجيل مؤقتًا';

  @override
  String get adminAudioRecordResume => 'استكمال التسجيل';

  @override
  String get adminAudioRecordStop => 'إنهاء التسجيل';

  @override
  String get adminAudioRecording => 'جارٍ التسجيل…';

  @override
  String get adminAudioRecordedClip => 'تسجيل جديد';

  @override
  String get adminAudioRetake => 'إعادة التسجيل';

  @override
  String get adminAudioPreview => 'معاينة';

  @override
  String get adminAudioSave => 'حفظ الصوت';

  @override
  String get adminAudioUploadFile => 'رفع ملف';

  @override
  String get adminAudioMicPermissionDenied =>
      'تم رفض الوصول إلى الميكروفون. اسمح بالوصول إلى الميكروفون للتسجيل.';

  @override
  String get adminAudioRecordingFailed =>
      'حدث خطأ أثناء التسجيل. حاول مرة أخرى.';

  @override
  String get adminAudioPreviewFailed => 'تعذّر تشغيل هذا المقطع.';

  @override
  String get adminAudioFileTooLarge =>
      'حجم الملف كبير جدًا (الحد الأقصى 20 ميغابايت).';

  @override
  String get adminAudioUnsupportedFormat =>
      'صيغة الملف غير مدعومة. استخدم MP3 أو M4A أو WAV.';

  @override
  String get adminAudioStorageNotConfigured =>
      'تخزين الصوتيات غير مُفعّل بعد. سيعمل هذا بمجرد اعتماد مزوّد تخزين.';

  @override
  String artifactAudioStop(String title) {
    return 'إيقاف $title';
  }

  @override
  String get exploreEyebrow => 'مجموعة خارجية';

  @override
  String get exploreTitle => 'الفن المصري في متحف المتروبوليتان';

  @override
  String get exploreLead =>
      'اكتشف قطعًا مصرية يقتنيها متحف المتروبوليتان للفنون في نيويورك، تُحمَّل مباشرةً من واجهة مجموعته العامة.';

  @override
  String get exploreSourceNotice =>
      'مصدر خارجي: واجهة مجموعة متحف المتروبوليتان للفنون. هذه القطع ليست ضمن مجموعة متحف الكلية ولم يتحقق منها المتحف.';

  @override
  String get exploreEnglishOnlyNotice =>
      'تُعرض بيانات القطع بالإنجليزية كما نشرها المصدر، دون ترجمة.';

  @override
  String get exploreSearchHint => 'ابحث في الفن المصري بمتحف المتروبوليتان';

  @override
  String exploreResultsCount(int shown, int total) {
    return 'عرض $shown من $total قطعة';
  }

  @override
  String get exploreLoading => 'جارٍ تحميل القطع من متحف المتروبوليتان';

  @override
  String get exploreEmptyTitle => 'لم يُعثر على قطع';

  @override
  String exploreEmptyBody(String query) {
    return 'لا توجد في المجموعة المصرية بمتحف المتروبوليتان قطعة مصوَّرة تطابق «$query». جرّب كلمة أخرى.';
  }

  @override
  String get exploreEmptyAllBody =>
      'لم يُرجع متحف المتروبوليتان أي قطع. حاول لاحقًا.';

  @override
  String get exploreErrorNoConnectionTitle => 'لا يوجد اتصال بالإنترنت';

  @override
  String get exploreErrorNoConnectionBody =>
      'تحقق من اتصالك ثم أعد المحاولة. تظل مجموعة متحف الكلية متاحة دون إنترنت.';

  @override
  String get exploreErrorConnectionTimeoutTitle => 'انتهت مهلة الاتصال';

  @override
  String get exploreErrorConnectionTimeoutBody =>
      'تعذّر الوصول إلى خادم المتحف في الوقت المحدد. أعد المحاولة بعد قليل.';

  @override
  String get exploreErrorReceiveTimeoutTitle => 'استغرق الرد وقتًا طويلًا';

  @override
  String get exploreErrorReceiveTimeoutBody =>
      'بدأ الخادم في الرد لكنه لم يكمله في الوقت المحدد. ربما يكون اتصالك بطيئًا.';

  @override
  String get exploreErrorServerTitle => 'أعاد خادم المتحف خطأً';

  @override
  String exploreErrorServerBody(String code) {
    return 'فشل الطلب برمز الحالة $code. المشكلة لدى الخادم؛ أعد المحاولة لاحقًا.';
  }

  @override
  String get exploreErrorNotFoundTitle => 'لم يُعثر على القطعة';

  @override
  String get exploreErrorNotFoundBody =>
      'لا توجد لدى متحف المتروبوليتان قطعة بهذا الرقم.';

  @override
  String get exploreErrorInvalidDataTitle => 'رد غير متوقع';

  @override
  String get exploreErrorInvalidDataBody =>
      'تعذّرت قراءة رد الخادم. أعد المحاولة لاحقًا.';

  @override
  String get exploreErrorUnexpectedTitle => 'حدث خطأ غير متوقع';

  @override
  String get exploreErrorUnexpectedBody => 'تعذّر تحميل القطع. أعد المحاولة.';

  @override
  String get exploreLoadMore => 'تحميل المزيد من القطع';

  @override
  String get exploreEndOfResults => 'عرضت جميع القطع المطابقة.';

  @override
  String get exploreUntitled => 'قطعة بلا عنوان';

  @override
  String get exploreNoImage => 'لا توجد صورة منشورة';

  @override
  String exploreOpenArtwork(String title) {
    return 'افتح $title';
  }

  @override
  String get exploreBackToList =>
      'العودة إلى الفن المصري في متحف المتروبوليتان';

  @override
  String get exploreFieldObjectName => 'نوع القطعة';

  @override
  String get exploreFieldDate => 'التاريخ';

  @override
  String get exploreFieldPeriod => 'العصر';

  @override
  String get exploreFieldDynasty => 'الأسرة';

  @override
  String get exploreFieldMedium => 'المواد';

  @override
  String get exploreFieldDimensions => 'الأبعاد';

  @override
  String get exploreFieldFindspot => 'مكان العثور';

  @override
  String get exploreFieldCredit => 'سطر الاعتماد';

  @override
  String get exploreFieldAccession => 'رقم القيد';

  @override
  String get exploreFieldSourcePage => 'صفحة القطعة في متحف المتروبوليتان';

  @override
  String get explorePublicDomain => 'صورة في الملك العام';

  @override
  String get explorePhotographs => 'الصور';

  @override
  String exploreShowPhotograph(int index, int count) {
    return 'اعرض الصورة $index من $count';
  }

  @override
  String adminSignInPasswordTooShort(int min) {
    return 'تتكون كلمة المرور من $min أحرف على الأقل.';
  }

  @override
  String get aboutAdminLoginLabel => 'دخول الإدارة';

  @override
  String get aboutChapterIntroductionBody =>
      'يمثل متحف الآثار التعليمي بكلية الآداب جامعة كفر الشيخ صرحًا علميًا وثقافيًا يجسد عمق التاريخ الإنساني وعراقة الحضارات المتعاقبة، ويحتضن نماذج أثرية تعكس ثراء التراث الحضاري وتنوعه، ليكون نافذة معرفية تربط الحاضر بجذور الماضي، وتجسد قيمة الآثار بوصفها شاهدًا حيًا على إبداع الإنسان عبر العصور.';

  @override
  String get aboutChapterMissionBody =>
      'يسعى المتحف إلى ترسيخ الوعي الأثري والحضاري، وصون التراث الإنساني والتعريف بقيمته التاريخية والثقافية، من خلال تقديم تجربة معرفية تجمع بين أصالة الماضي ومتطلبات البحث العلمي، وتسهم في إعداد جيل واعٍ بأهمية الحفاظ على الهوية الحضارية.';

  @override
  String get aboutChapterEducationBody =>
      'تنبع الأهمية التعليمية للمتحف من دوره في تحويل المعرفة النظرية إلى تجربة علمية وتطبيقية ثرية، تتيح للطلاب دراسة المقتنيات الأثرية والتعرف على خصائصها الفنية والتاريخية، وتنمية مهارات الملاحظة والتحليل والبحث، بما يعزز جودة العملية التعليمية ويرتقي بالمستوى الأكاديمي.';

  @override
  String get aboutChapterFacultyBody =>
      'تُعد جامعة كفر الشيخ من الصروح التعليمية المتميزة التي تسعى إلى تحقيق الريادة في التعليم والبحث العلمي وخدمة المجتمع، وتأتي كلية الآداب باعتبارها منارة للعلوم الإنسانية والحضارية، تسهم في بناء الوعي الثقافي والمعرفي، وإعداد كوادر علمية قادرة على دراسة التاريخ والتراث وصونهما، ويأتي متحف الآثار بالكلية ليعكس هذا الدور، باعتباره حلقة وصل بين المعرفة الأكاديمية والشواهد الحضارية التي تحفظ ذاكرة الماضي للأجيال القادمة.';

  @override
  String get aboutOverviewLead =>
      'متحف الآثار التعليمي داخل كلية الآداب – جامعة كفر الشيخ معملٌ أكاديمي وتدريبي تابع لقسم الآثار بالكلية، وليس متحفًا سياحيًا مفتوحًا للجمهور بشكل يومي.';

  @override
  String get aboutOverviewIdeaTitle => 'الفكرة الأساسية';

  @override
  String get aboutOverviewIdeaBody =>
      'صُمِّم ليكون جسرًا بين الدراسة النظرية والتطبيق العملي لطلاب قسم الآثار، بحيث يتدربون من خلاله على قراءة النقوش، وتصنيف القطع، وفهم أساليب العرض المتحفي.';

  @override
  String get aboutOverviewHistoryTitle => 'النشأة والتطوير';

  @override
  String get aboutOverviewHistoryBody =>
      'بدأ افتتاحه الأول في أغسطس 2014، ثم أُعيد افتتاحه وتطويره في مارس 2022 بحضور قيادات المحافظة والجامعة، ويُستقبل فيه طلاب الكلية ووفود وزوار الجامعة.';

  @override
  String get aboutOverviewContentTitle => 'المحتوى التاريخي';

  @override
  String get aboutOverviewContentBody =>
      'يضم نماذج ومقتنيات أثرية تعليمية تغطي فترات متنوعة من التاريخ المصري، مثل العصر المصري القديم والعصرين اليوناني والروماني، والعصر الإسلامي، لمساعدة الطلاب على عقد المقارنات التاريخية والفنية.';

  @override
  String get aboutOverviewLocationTitle => 'الموقع';

  @override
  String get aboutOverviewLocationBody =>
      'يقع داخل مبنى كلية الآداب بحرم جامعة كفر الشيخ.';

  @override
  String get aboutOverviewNoteTitle => 'ملاحظة للزوار';

  @override
  String get aboutOverviewNoteBody =>
      'المتحف تعليمي ومخصص بالأساس للطلاب والأغراض الأكاديمية، والزيارات الخارجية تكون بالتنسيق المسبق مع إدارة الكلية وقسم الآثار.';
}
