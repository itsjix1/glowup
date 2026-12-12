// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'GlowUp';

  @override
  String get navToday => 'اليوم';

  @override
  String get navCheckIn => 'متابعة';

  @override
  String get navLibrary => 'المكتبة';

  @override
  String get navProgress => 'التقدّم';

  @override
  String get navProfile => 'ملفي';

  @override
  String countOfTotal(int done, int total) {
    return '$done / $total';
  }

  @override
  String percentValue(int value) {
    return '$value%';
  }

  @override
  String get todayHeadline => 'أفضل قليلًا،\nكل يوم.';

  @override
  String get todaySubtitle => 'ابنِ روتينًا يسعدك أن تستمر عليه.';

  @override
  String get todayRhythmLabel => 'إيقاعك اليومي';

  @override
  String todayHabitsDone(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'أنجزت $done من $total عادة',
      many: 'أنجزت $done من $total عادة',
      few: 'أنجزت $done من $total عادات',
      two: 'أنجزت $done من عادتين',
      one: 'أنجزت $done من عادة واحدة',
    );
    return '$_temp0';
  }

  @override
  String todayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم متتالٍ',
      many: '$count يومًا متتاليًا',
      few: '$count أيام متتالية',
      two: 'يومان متتاليان',
      one: 'يوم واحد متتالٍ',
      zero: 'لا أيام متتالية بعد',
    );
    return '$_temp0';
  }

  @override
  String get todayKeepPace => 'حافظ على وتيرتك';

  @override
  String get todayYourPlan => 'خطتك';

  @override
  String planDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String planSummary(int days, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'خطتك لمدة $days يوم · $goal',
      many: 'خطتك لمدة $days يومًا · $goal',
      few: 'خطتك لمدة $days أيام · $goal',
      two: 'خطتك ليومين · $goal',
      one: 'خطتك ليوم واحد · $goal',
    );
    return '$_temp0';
  }

  @override
  String get todayPlanTitle => 'خطة اليوم';

  @override
  String get todayMorning => 'الصباح';

  @override
  String get todayEvening => 'المساء';

  @override
  String get todayWeeklyHabits => 'العادات الأسبوعية';

  @override
  String get todayQuickReset => 'خطوات سريعة';

  @override
  String get quickPostureLabel => 'تفقّد القوام';

  @override
  String get quickPostureDone => 'تم اليوم';

  @override
  String get quickPostureTodo => 'اضغط لتسجيلها';

  @override
  String get quickHydrationLabel => 'شرب الماء';

  @override
  String get quickHydrationDone => 'سجّلت كوبًا اليوم';

  @override
  String get quickHydrationTodo => 'اضغط لتسجيل كوب';

  @override
  String get todayFooter =>
      'العادات الصغيرة المتكررة تدوم أكثر. اختر ما يناسبك.';

  @override
  String get goalClearSkin => 'بشرة أنقى';

  @override
  String get goalReducePuffiness => 'تخفيف الانتفاخ الصباحي';

  @override
  String get goalBetterPosture => 'قوام أفضل';

  @override
  String get goalHairStyle => 'انتظام العناية بالشعر والمظهر';

  @override
  String get habitAmWaterTitle => 'ابدأ بكوب من الماء';

  @override
  String get habitAmWaterTag => 'الترطيب';

  @override
  String get habitAmPostureTitle => 'دقيقتان لتعديل القوام';

  @override
  String get habitAmPostureTag => 'القوام';

  @override
  String get habitAmSkincareTitle => 'عناية لطيفة بالبشرة صباحًا';

  @override
  String get habitAmSkincareTag => 'البشرة';

  @override
  String get habitPmCleanseTitle => 'نظّف بشرتك ورطّبها';

  @override
  String get habitPmCleanseTag => 'العناية بالبشرة';

  @override
  String get habitPmStretchTitle => 'استرخِ بتمديد الرقبة';

  @override
  String get habitPmStretchTag => 'المرونة';

  @override
  String get habitPmPrepTitle => 'جهّز أغراض الغد';

  @override
  String get habitPmPrepTag => 'الروتين';

  @override
  String get habitWkResetTitle => 'رتّب مساحتك وروتينك';

  @override
  String get habitWkResetTag => 'ترتيب أسبوعي';

  @override
  String get habitWkReflectTitle => 'تأمّل ما كان مريحًا لك';

  @override
  String get habitWkReflectTag => 'تأمّل أسبوعي';

  @override
  String get habitWkStyleTitle => 'خطّط لإطلالة تحبها';

  @override
  String get habitWkStyleTag => 'الأسلوب الشخصي';

  @override
  String get checkInTopLine => 'يومياتك الخاصة';

  @override
  String get checkInTitle => 'المتابعة';

  @override
  String get checkInSubtitle =>
      'لقطة هادئة لروتينك مع مرور الوقت. صورك تبقى على هذا الجهاز.';

  @override
  String get photoFrontTitle => 'صورة أمامية';

  @override
  String get photoFrontSubtitle =>
      'من الأمام · الكاميرا أو المعرض · بمستوى العين';

  @override
  String get photoSideTitle => 'صورة جانبية';

  @override
  String get photoSideSubtitle =>
      'من الجانب · الكاميرا أو المعرض · وقفة طبيعية';

  @override
  String get photoAdd => 'إضافة صورة';

  @override
  String get photoTake => 'التقط صورة';

  @override
  String get photoChooseGallery => 'اختر من المعرض';

  @override
  String get checkInTipsTitle => 'لمقارنة مفيدة';

  @override
  String get checkInTipsBody =>
      'قف مقابل نافذة أو استخدم إضاءة ناعمة ومتساوية. اجعل الكاميرا بمستوى عينيك، والتزم بالمسافة نفسها في كل مرة، وأرخِ كتفيك. تجنّب الفلاتر والوضعيات المبالغ فيها.';

  @override
  String get checkInObservationsTitle => 'ملاحظات عملية';

  @override
  String get checkInObservationsIntro =>
      'اختر ما تراه مفيدًا. كل ملاحظة تأتي مع خطوة تالية بسيطة دون ضغط.';

  @override
  String get checkInNotesTitle => 'ملاحظات لك';

  @override
  String get checkInNotesHint =>
      'ما الذي شعرت أنه جيد؟ هل هناك خطوة صغيرة في روتينك أو أسلوبك تودّ تجربتها؟';

  @override
  String get checkInSaving => 'جارٍ الحفظ…';

  @override
  String get checkInSave => 'احفظ المتابعة على الجهاز';

  @override
  String get checkInDisclaimer =>
      'للعناية الشخصية ونمط الحياة فقط، وليست نصيحة طبية أو جلدية. لا يقيّم GlowUp مظهرك.';

  @override
  String checkInPickerUnavailable(String details) {
    return 'أداة اختيار الصور غير متاحة هنا. $details';
  }

  @override
  String get checkInSaveNoteFallback => 'لا يزال بإمكانك حفظ ملاحظة.';

  @override
  String get checkInPhotoToolsMissing =>
      'أدوات الصور غير متاحة على هذا الجهاز. لا يزال بإمكانك حفظ ملاحظة.';

  @override
  String get checkInPhotoSaveFailed =>
      'تعذّر حفظ هذه الصورة على الجهاز. جرّب صورة أخرى من فضلك.';

  @override
  String get checkInNeedsContent => 'أضف صورة أو ملاحظة قصيرة أولًا.';

  @override
  String get checkInSaved => 'حُفظت المتابعة على هذا الجهاز.';

  @override
  String get observationHint => 'اختر ملاحظة تناسبك';

  @override
  String observationNextStep(String step) {
    return 'الخطوة التالية · $step';
  }

  @override
  String observationWithNextStep(String observation, String step) {
    return '$observation · الخطوة التالية: $step';
  }

  @override
  String get obsFaceShapeTitle => 'شكل الوجه وإطاره';

  @override
  String get obsFaceShapeSofter => 'لاحظت ملامح أنعم أو أكثر استدارة';

  @override
  String get obsFaceShapeSofterNext =>
      'احفظ صورة مرجعية لقصة شعر أو نظارة بخطوط مشابهة.';

  @override
  String get obsFaceShapeAngular => 'لاحظت ملامح أطول أو أكثر حدّة';

  @override
  String get obsFaceShapeAngularNext =>
      'جرّب مرجعًا لإطار نظارة أو تسريحة يضيف قليلًا من العرض.';

  @override
  String get obsFaceShapeUnsure => 'ما زلت أستكشف ذلك';

  @override
  String get obsFaceShapeUnsureNext =>
      'التقط في المرة القادمة صورة مريحة بمستوى العين وفي إضاءة متساوية.';

  @override
  String get obsSymmetryTitle => 'ملاحظات حول التناسق';

  @override
  String get obsSymmetryBalanced => 'بدت ملامحي متوازنة في الوضعية الطبيعية';

  @override
  String get obsSymmetryBalancedNext =>
      'أبقِ الكاميرا مستوية وقارن في إضاءة مشابهة في المرة القادمة.';

  @override
  String get obsSymmetrySmallDifferences => 'لاحظت فروقًا طبيعية صغيرة';

  @override
  String get obsSymmetrySmallDifferencesNext =>
      'استخدم وضعية محايدة؛ الفروق الصغيرة طبيعية ولا تحتاج إلى تصحيح.';

  @override
  String get obsSymmetryLighting => 'الإضاءة جعلت الحكم صعبًا';

  @override
  String get obsSymmetryLightingNext =>
      'قف مقابل نافذة وتجنّب الظلال العلوية في المتابعة القادمة.';

  @override
  String get obsPuffinessTitle => 'الانتفاخ أو التعب الصباحي';

  @override
  String get obsPuffinessRested => 'بدوت وشعرت بالراحة';

  @override
  String get obsPuffinessRestedNext =>
      'حافظ على روتين النوم والصباح الذي تستطيع الاستمرار عليه.';

  @override
  String get obsPuffinessTired => 'شعرت بشيء من الانتفاخ أو التعب';

  @override
  String get obsPuffinessTiredNext =>
      'راقب مواعيد نومك وشربك للماء على مدى أيام، ولا تحكم من صباح واحد.';

  @override
  String get obsPuffinessNoPattern => 'لا يوجد نمط واضح بعد';

  @override
  String get obsPuffinessNoPatternNext =>
      'أضف ملاحظة بسيطة (مرتاح / متعب) في متابعتك القادمة.';

  @override
  String get obsGroomingTitle => 'الشعر والحواجب والعناية الشخصية';

  @override
  String get obsGroomingFeelsRight => 'شعرت أن عنايتي المعتادة مناسبة';

  @override
  String get obsGroomingFeelsRightNext =>
      'كرّر الخطوات الصغيرة المريحة والسهلة الاستمرار.';

  @override
  String get obsGroomingRefresh => 'أرغب في تجديد بسيط';

  @override
  String get obsGroomingRefreshNext =>
      'احفظ مرجعًا واحدًا لقصة شعر أو للحواجب، واطلب خيارًا سهل العناية.';

  @override
  String get obsGroomingUnsure => 'لست متأكدًا مما يناسبني';

  @override
  String get obsGroomingUnsureNext =>
      'جرّب تمشيط شعرك أو حاجبيك في اتجاههما، ولاحظ ما يبدو طبيعيًا.';

  @override
  String get obsStyleTitle => 'الملابس وإطارات النظارات';

  @override
  String get obsStyleComfortable => 'شعرت أن المقاس والألوان مريحة';

  @override
  String get obsStyleComfortableNext =>
      'احفظ هذه الإطلالة أو هذا الإطار مرجعًا لك.';

  @override
  String get obsStyleTryAnother => 'أرغب في تجربة مقاس أو لون آخر';

  @override
  String get obsStyleTryAnotherNext =>
      'جرّب لونًا أو شكل إطار واحدًا في كل مرة تحت ضوء طبيعي.';

  @override
  String get obsStyleExploring => 'ما زلت أستكشف';

  @override
  String get obsStyleExploringNext =>
      'انتبه للراحة والمقاس أولًا؛ لا يوجد أسلوب واحد صحيح.';

  @override
  String get libraryTopLine => 'تعلّم على راحتك';

  @override
  String get libraryTitle => 'المكتبة';

  @override
  String get librarySubtitle => 'أدلة مفيدة لما يمكنك التحكم فيه.';

  @override
  String get categoryAll => 'الكل';

  @override
  String get categoryPosture => 'القوام';

  @override
  String get categorySkin => 'البشرة';

  @override
  String get categoryGrooming => 'العناية';

  @override
  String get categoryHair => 'الشعر';

  @override
  String get categoryStyle => 'الأسلوب';

  @override
  String get libraryMoveTitle => 'تحرّك براحة';

  @override
  String get libraryMoveBody =>
      'توقّف عن أي حركة تسبب ألمًا. هذه الأدلة نصائح عامة للعافية، ولا تغني عن استشارة المختصين.';

  @override
  String get guideTimerPause => 'إيقاف المؤقت';

  @override
  String get guideTimerAgain => 'ابدأ من جديد';

  @override
  String get guideTimerStart => 'ابدأ المؤقت';

  @override
  String get guideTimerReset => 'إعادة الضبط';

  @override
  String get guideDone => 'تم';

  @override
  String get guidePostureResetTitle => 'القوام والمرونة';

  @override
  String get guidePostureResetSubtitle => 'سحب الذقن وتعديل القوام · 3 دقائق';

  @override
  String get guidePostureResetSteps =>
      'اجلس مستقيمًا، وأرخِ كتفيك، واسحب ذقنك إلى الخلف بلطف. اثبت لمدة نفَس واحد، ثم أرخِ وكرّر ببطء. اجعل الحركة صغيرة ومريحة.';

  @override
  String get guideNeckFlowTitle => 'تمارين مرونة الرقبة';

  @override
  String get guideNeckFlowSubtitle => 'تمديد جانبي وأعلى الظهر · 4 دقائق';

  @override
  String get guideNeckFlowSteps =>
      'اجلس مستقيمًا ودع أذنك تميل نحو كتفك دون أن ترفعه. عُد إلى المنتصف وبدّل الجانب. ثم شبّك يديك أمامك، وقوّس أعلى ظهرك بلطف، وتنفّس. اجعل كل تمديد سهلًا، وتوقّف إذا شعرت بأي ألم.';

  @override
  String get guideDeskResetTitle => 'تعديل الجلسة أمام المكتب';

  @override
  String get guideDeskResetSubtitle =>
      'الكتفان وارتفاع الشاشة وحركة خفيفة · دقيقتان';

  @override
  String get guideDeskResetSteps =>
      'أرح قدميك براحة، وأرخِ كتفيك، واجعل الشاشة قريبة من مستوى عينيك. حرّك كتفيك في دوائر خفيفة خمس مرات، ثم قف أو غيّر وضعيتك إن كان ذلك مريحًا. تذكير بسيط بتغيير الوضعية أنفع من الثبات على وضعية جامدة.';

  @override
  String get guideBalancedSkinBasicTitle => 'بشرة متوازنة · روتين بسيط';

  @override
  String get guideBalancedSkinBasicSubtitle =>
      'مختلطة أو دهنية · أساسيات منخفضة التكلفة';

  @override
  String get guideBalancedSkinBasicSteps =>
      'صباحًا: غسول لطيف أو شطف بالماء، ومرطّب خفيف، وواقٍ شمسي واسع الطيف. مساءً: غسول لطيف ومرطّب خفيف. اجعل الروتين بسيطًا، واختبر أي منتج جديد على جزء صغير من البشرة أولًا.';

  @override
  String get guideBalancedSkinFlexibleTitle => 'مختلطة أو دهنية · ميزانية مرنة';

  @override
  String get guideBalancedSkinFlexibleSubtitle => 'روتين لطيف وغير مزدحم';

  @override
  String get guideBalancedSkinFlexibleSteps =>
      'استخدم غسولًا لطيفًا، ومرطّبًا خفيفًا، وواقيًا شمسيًا واسع الطيف. إن أردت منتجًا إضافيًا، فأضف منتجًا واحدًا في كل مرة واختبره على جزء صغير أولًا؛ السعر الأعلى لا يضمن ملاءمة أفضل.';

  @override
  String get guideComfortSkinBasicTitle => 'أساسيات البشرة المريحة';

  @override
  String get guideComfortSkinBasicSubtitle =>
      'جافة أو حساسة · خيارات منخفضة التكلفة';

  @override
  String get guideComfortSkinBasicSteps =>
      'اختر غسولًا لطيفًا خاليًا من العطور ومرطّبًا أساسيًا. ضع المرطّب والبشرة ما زالت رطبة قليلًا. استخدم واقيًا شمسيًا في النهار. أضف منتجًا واحدًا في كل مرة، وتوقّف إذا ظهر تهيّج.';

  @override
  String get guideComfortSkinFlexibleTitle => 'جافة أو حساسة · ميزانية مرنة';

  @override
  String get guideComfortSkinFlexibleSubtitle =>
      'خيارات مريحة وخالية من العطور';

  @override
  String get guideComfortSkinFlexibleSteps =>
      'أعطِ الأولوية لغسول لطيف، ومرطّب مريح، وواقٍ شمسي نهارًا. ابحث عن أساسيات خالية من العطور إن كانت أريح لك. قلّل عدد المنتجات، وتوقّف عن استخدام أي منتج يهيّج بشرتك.';

  @override
  String get guideStarterRoutineTitle => 'عادية أو غير متأكد · روتين للبداية';

  @override
  String get guideStarterRoutineSubtitle =>
      'ثلاث خطوات بسيطة · خيارات منخفضة التكلفة';

  @override
  String get guideStarterRoutineSteps =>
      'ابدأ بغسول لطيف، ومرطّب أساسي، وواقٍ شمسي واسع الطيف. لا تحتاج إلى معرفة نوع بشرتك قبل أن تبدأ روتينًا بسيطًا. أضف منتجات جديدة فقط عندما يكون لديك سبب واضح.';

  @override
  String get guideEverydayGroomingTitle => 'العناية اليومية';

  @override
  String get guideEverydayGroomingSubtitle =>
      'روتين بسيط وقليل التكلفة في خمس دقائق';

  @override
  String get guideEverydayGroomingSteps =>
      'مشّط حاجبيك في اتجاههما، وهذّب الشعيرات الشاردة فقط إن رغبت، واستخدم غسولًا لطيفًا ومرطّبًا. حافظ على نظافة أدواتك. لا يوجد معيار إلزامي للعناية؛ اختر ما يشبهك.';

  @override
  String get guideHairRhythmTitle => 'اعثر على إيقاع العناية بشعرك';

  @override
  String get guideHairRhythmSubtitle => 'أساسيات الغسل والترطيب والتصفيف';

  @override
  String get guideHairRhythmSteps =>
      'حدّد عدد مرات الغسل بما يريح فروة رأسك. ضع البلسم على أطراف الشعر، وفكّ تشابكه بلطف، واستخدم حرارة أقل متى أمكن. عند قص شعرك، أحضر صورًا مرجعية واطلب قصة سهلة العناية.';

  @override
  String get guideLowMaintenanceCutTitle => 'اختر قصة شعر سهلة العناية';

  @override
  String get guideLowMaintenanceCutSubtitle =>
      'أحضر صورًا مرجعية وناقش طريقة العناية';

  @override
  String get guideLowMaintenanceCutSteps =>
      'اجمع صورتين أو ثلاثًا لقصات تعجبك، ثم اسأل مصفف الشعر كيف تناسب كلٌّ منها طبيعة شعرك والعناية التي تريدها. اطلب تغييرًا بسيطًا أولًا إن لم تكن متأكدًا.';

  @override
  String get guideFacialHairBrowsTitle => 'تهذيب شعر الوجه والحواجب';

  @override
  String get guideFacialHairBrowsSubtitle =>
      'شكّل بلطف · حافظ على مظهرك الطبيعي';

  @override
  String get guideFacialHairBrowsSteps =>
      'مشّط الحواجب وشعر الوجه في اتجاههما الطبيعي. عند التهذيب، استخدم أدوات نظيفة وأزل القليل في كل مرة. يمكن للمصفف أو الحلاق أن يقترح شكلًا يسهل الحفاظ عليه.';

  @override
  String get guideGlassesFramesTitle => 'استكشف إطارات النظارات';

  @override
  String get guideGlassesFramesSubtitle => 'الراحة والمقاس والشكل الذي تفضّله';

  @override
  String get guideGlassesFramesSteps =>
      'قارن عرض الإطارات عند صدغيك، وتأكد من أن جسر الأنف مريح، وجرّب شكلًا تختلف خطوطه عن خطوط وجهك. اختر ما تشعر أنه مناسب ويبدو مناسبًا لك.';

  @override
  String get guideColorsTitle => 'اكتشف الألوان التي تحب ارتداءها';

  @override
  String get guideColorsSubtitle => 'تمرين بسيط لتناسق الألوان';

  @override
  String get guideColorsSteps =>
      'في ضوء النهار، ضع لونين من ملابسك قرب وجهك ولاحظ أيهما تستمتع بارتدائه. كرّر ذلك مع لون محايد. اعتبر هذا تمرينًا لمعرفة ما تفضّله، لا قاعدة تخص لون البشرة.';

  @override
  String get guidePersonalStyleTitle => 'الأسلوب الشخصي ببساطة';

  @override
  String get guidePersonalStyleSubtitle => 'الراحة والمقاس وإطلالات كل يوم';

  @override
  String get guidePersonalStyleSteps =>
      'اختر إطلالة مريحة، وتحقّق من المقاس عند الكتفين والخصر، وجرّب لونًا أو إكسسوارًا واحدًا تحبه. احفظ صورة مرجعية لفكرة قصة شعر أو إطلالة مستقبلية.';

  @override
  String get progressTopLine => 'الاستمرار أهم من الكمال';

  @override
  String get progressTopSymbol => '↖';

  @override
  String get progressTitle => 'تقدّمك';

  @override
  String get progressSubtitle => 'لاحظ العادات التي تبنيها.';

  @override
  String get progressThisWeek => 'هذا الأسبوع';

  @override
  String progressActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'التزمت بروتينك $count يوم هذا الأسبوع.',
      many: 'التزمت بروتينك $count يومًا هذا الأسبوع.',
      few: 'التزمت بروتينك $count أيام هذا الأسبوع.',
      two: 'التزمت بروتينك يومين هذا الأسبوع.',
      one: 'التزمت بروتينك يومًا واحدًا هذا الأسبوع.',
      zero: 'لم تبدأ روتينك هذا الأسبوع بعد.',
    );
    return '$_temp0';
  }

  @override
  String progressStreakLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يوم متتالٍ',
      many: 'يومًا متتاليًا',
      few: 'أيام متتالية',
      two: 'يومان متتاليان',
      one: 'يوم متتالٍ',
      zero: 'يوم متتالٍ',
    );
    return '$_temp0';
  }

  @override
  String progressCheckInsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متابعة',
      many: 'متابعة',
      few: 'متابعات',
      two: 'متابعتان',
      one: 'متابعة',
      zero: 'متابعة',
    );
    return '$_temp0';
  }

  @override
  String get progressJournalTitle => 'سجل المتابعات';

  @override
  String get progressOnDevice => 'على الجهاز';

  @override
  String get progressJournalNote =>
      'الأحدث أولًا · تُحفظ الإدخالات والصور على هذا الجهاز.';

  @override
  String get progressCompareTitle => 'السابق والأحدث';

  @override
  String progressCompareBody(String earlier, String recent) {
    return '$earlier  ←  $recent · قارن الصور المحفوظة على هذا الجهاز.';
  }

  @override
  String get progressPrivateTitle => 'صورك خاصة';

  @override
  String get progressPrivateBody =>
      'تُحفظ صور التقدّم محليًا على جهازك، ولا تدخل ضمن مزامنة الحساب.';

  @override
  String get journalEmptyTitle => 'يومياتك تبدأ بك';

  @override
  String get journalEmptyBody =>
      'احفظ متابعة من تبويب «متابعة». تبقى الصور والملاحظات داخل التطبيق على جهازك.';

  @override
  String get journalObservationsTitle => 'الملاحظات والخطوات التالية';

  @override
  String get journalPhotoOnlySaved => 'حُفظت متابعة بالصور على الجهاز.';

  @override
  String get journalDisclaimer =>
      'ملاحظات شخصية عن المظهر فقط، وليست نصيحة طبية أو جلدية.';

  @override
  String get journalClose => 'إغلاق';

  @override
  String get journalPhotoCheckIn => 'متابعة بالصور';

  @override
  String journalObservationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ملاحظة محفوظة · اضغط للعرض',
      many: '$count ملاحظة محفوظة · اضغط للعرض',
      few: '$count ملاحظات محفوظة · اضغط للعرض',
      two: 'ملاحظتان محفوظتان · اضغط للعرض',
      one: 'ملاحظة واحدة محفوظة · اضغط للعرض',
      zero: 'لا ملاحظات محفوظة',
    );
    return '$_temp0';
  }

  @override
  String get journalKindNote => 'ملاحظة';

  @override
  String get journalKindFront => 'أمامية';

  @override
  String get journalKindSide => 'جانبية';

  @override
  String get profileTopLine => 'مساحتك';

  @override
  String get profileTitle => 'الملف الشخصي والإعدادات';

  @override
  String get profileSubtitle => 'اجعل خطتك شخصية وخاصة.';

  @override
  String get profileLocalTitle => 'تستخدم GlowUp على جهازك';

  @override
  String get profileSignedInTitle => 'مسجّل الدخول بالبريد الإلكتروني';

  @override
  String get profileNoAccount => 'لا تحتاج إلى حساب لتبدأ';

  @override
  String get profileSignInEmail => 'تسجيل الدخول بالبريد الإلكتروني';

  @override
  String get profileSignOut => 'تسجيل الخروج';

  @override
  String get profileSignInSubtitle => 'اختياري · وضع الضيف متاح دائمًا';

  @override
  String get profileSignOutSubtitle => 'تبقى بيانات هذا الجهاز المحلية كما هي';

  @override
  String get profileAccountSync => 'مزامنة الحساب';

  @override
  String get syncLocalOnly => 'محلي فقط';

  @override
  String get syncSyncing => 'جارٍ المزامنة';

  @override
  String get syncSynced => 'تمت المزامنة';

  @override
  String get syncPending => 'بانتظار إعادة المحاولة';

  @override
  String get syncAccountConflict => 'الحساب غير مطابق';

  @override
  String get profileReminderTitle => 'التذكيرات اليومية';

  @override
  String get profileReminderEmpty => 'اختر الوقت المناسب لك';

  @override
  String profileReminderValue(String time) {
    return 'تذكير يومي · $time';
  }

  @override
  String get profileLanguageTitle => 'اللغة';

  @override
  String get profileLanguageSheetTitle => 'اختر اللغة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get profileSoundsTitle => 'الأصوات';

  @override
  String get profileSoundsSubtitle => 'أصوات هادئة عند الإنجاز وانتهاء المؤقت';

  @override
  String get profilePhotosTitle => 'الصور تبقى على هذا الجهاز';

  @override
  String get profilePhotosSubtitle => 'إعدادات التخزين المحلي';

  @override
  String get profileSyncInfoTitle => 'ما الذي تتم مزامنته عند تسجيل الدخول';

  @override
  String get profileSyncInfoBody =>
      'تتم مزامنة مدة الخطة وهدفها، وإنجاز العادات اليومية والأسبوعية، والأيام المتتالية، ووقت التذكير مع حسابك. أما صور المتابعة والملاحظات الخاصة وملاحظات المظهر فتبقى على هذا الجهاز ولا تُرفع أبدًا.';

  @override
  String get profileAbout => 'عن GlowUp';

  @override
  String get profileSelfCareTitle => 'كلمة عن العناية بالنفس';

  @override
  String get profileSelfCareBody =>
      'يساعدك GlowUp على بناء عادات عملية في العناية الشخصية والحركة والروتين. لا يقيّم وجهك، ولا يحدد كيف يجب أن تبدو.';

  @override
  String get profileDisclaimer =>
      'معلومات عن نمط الحياة والعناية الشخصية فقط. GlowUp ليس نصيحة طبية أو جلدية. إذا كانت لديك مخاوف صحية، فتحدّث إلى مختص مؤهل.';

  @override
  String get profileFooter => 'GlowUp · خطوات صغيرة، وعناية مستمرة';

  @override
  String get signOutDialogTitle => 'تسجيل الخروج؟';

  @override
  String signOutDialogBody(String email) {
    return 'ستسجّل الخروج من $email. ستبقى صورك وملاحظاتك وبيانات جهازك المحلية على هذا الجهاز.';
  }

  @override
  String get commonCancel => 'إلغاء';

  @override
  String signOutFailed(String error) {
    return 'تعذّر تسجيل الخروج: $error';
  }

  @override
  String get privacyDialogTitle => 'التخزين المحلي';

  @override
  String get privacyDialogBody =>
      'تُنسخ صور المتابعة إلى مساحة التخزين الخاصة بـ GlowUp على هذا الجهاز. يُحفظ تقدّم العادات وإعدادات الخطة والملاحظات ووقت التذكير محليًا. لا تتم مزامنة أي شيء ما لم يكن هناك حساب متصل، وتبقى صور المتابعة على الجهاز.';

  @override
  String get privacyDialogOk => 'حسنًا';

  @override
  String get accountCreateTitle => 'إنشاء حساب بالبريد الإلكتروني';

  @override
  String get accountIntro =>
      'وضع الضيف يعمل دائمًا. يمكن مزامنة إعدادات خطتك وسجل عاداتك والأيام المتتالية ووقت التذكير مع هذا الحساب. أما الصور والملاحظات الخاصة وملاحظات المظهر فتبقى على هذا الجهاز.';

  @override
  String get accountEmailHint => 'البريد الإلكتروني';

  @override
  String get accountPasswordHint => 'كلمة المرور';

  @override
  String get accountInvalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get accountShortPassword => 'استخدم كلمة مرور من 6 أحرف على الأقل.';

  @override
  String get accountNotConfigured =>
      'لم يتم إعداد Supabase. يمكنك الاستمرار في استخدام GlowUp على جهازك.';

  @override
  String get accountConfirmEmail =>
      'تحقّق من بريدك الإلكتروني لتأكيد الحساب الجديد، ثم سجّل الدخول هنا.';

  @override
  String get accountLocalModeNote =>
      'الوصول إلى الحساب غير متاح في الوضع المحلي. اضبط SUPABASE_URL و SUPABASE_PUBLISHABLE_KEY لتفعيله.';

  @override
  String get accountPleaseWait => 'يرجى الانتظار…';

  @override
  String get accountCreateButton => 'إنشاء حساب';

  @override
  String get accountSignInButton => 'تسجيل الدخول';

  @override
  String get accountSwitchToSignIn => 'لديك حساب بالفعل؟ سجّل الدخول';

  @override
  String get accountSwitchToCreate => 'جديد هنا؟ أنشئ حسابًا';

  @override
  String get accountFooter =>
      'إذا كان تأكيد البريد الإلكتروني مفعّلًا في Supabase، فتحقّق من صندوق الوارد بعد التسجيل. تسجيل الخروج لا يمسح أبدًا البيانات المحلية على هذا الجهاز.';
}
