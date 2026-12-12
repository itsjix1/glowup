// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'GlowUp';

  @override
  String get navToday => 'Today';

  @override
  String get navCheckIn => 'Check-In';

  @override
  String get navLibrary => 'Library';

  @override
  String get navProgress => 'Progress';

  @override
  String get navProfile => 'Profile';

  @override
  String countOfTotal(int done, int total) {
    return '$done / $total';
  }

  @override
  String percentValue(int value) {
    return '$value%';
  }

  @override
  String get todayHeadline => 'A little better,\nevery day.';

  @override
  String get todaySubtitle => 'Build a routine that feels good to keep.';

  @override
  String get todayRhythmLabel => 'YOUR DAILY RHYTHM';

  @override
  String todayHabitsDone(int done, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$done of $total habits done',
      one: '$done of 1 habit done',
    );
    return '$_temp0';
  }

  @override
  String todayStreak(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count day streak',
    );
    return '$_temp0';
  }

  @override
  String get todayKeepPace => 'Keep your pace';

  @override
  String get todayYourPlan => 'YOUR PLAN';

  @override
  String planDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String planSummary(int days, String goal) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Your $days-day plan · $goal',
      one: 'Your 1-day plan · $goal',
    );
    return '$_temp0';
  }

  @override
  String get todayPlanTitle => 'Today’s plan';

  @override
  String get todayMorning => 'MORNING · AM';

  @override
  String get todayEvening => 'EVENING · PM';

  @override
  String get todayWeeklyHabits => 'WEEKLY HABITS';

  @override
  String get todayQuickReset => 'QUICK RESET';

  @override
  String get quickPostureLabel => 'Posture check';

  @override
  String get quickPostureDone => 'Checked today';

  @override
  String get quickPostureTodo => 'Tap to check off';

  @override
  String get quickHydrationLabel => 'Hydration';

  @override
  String get quickHydrationDone => 'Glass logged today';

  @override
  String get quickHydrationTodo => 'Tap to log a glass';

  @override
  String get todayFooter =>
      'Small, repeatable habits tend to last. Choose what works for you.';

  @override
  String get goalClearSkin => 'Clearer skin';

  @override
  String get goalReducePuffiness => 'Reduce morning puffiness';

  @override
  String get goalBetterPosture => 'Better posture';

  @override
  String get goalHairStyle => 'Hair and style consistency';

  @override
  String get habitAmWaterTitle => 'Start with a glass of water';

  @override
  String get habitAmWaterTag => 'Hydration';

  @override
  String get habitAmPostureTitle => 'Two-minute posture reset';

  @override
  String get habitAmPostureTag => 'Posture';

  @override
  String get habitAmSkincareTitle => 'Gentle morning skincare';

  @override
  String get habitAmSkincareTag => 'Skin';

  @override
  String get habitPmCleanseTitle => 'Cleanse and moisturize';

  @override
  String get habitPmCleanseTag => 'Skincare';

  @override
  String get habitPmStretchTitle => 'Unwind with a neck stretch';

  @override
  String get habitPmStretchTag => 'Mobility';

  @override
  String get habitPmPrepTitle => 'Set out tomorrow’s essentials';

  @override
  String get habitPmPrepTag => 'Routine';

  @override
  String get habitWkResetTitle => 'Reset your space and routine';

  @override
  String get habitWkResetTag => 'Weekly reset';

  @override
  String get habitWkReflectTitle => 'Reflect on what felt good';

  @override
  String get habitWkReflectTag => 'Weekly reflection';

  @override
  String get habitWkStyleTitle => 'Plan one outfit you enjoy';

  @override
  String get habitWkStyleTag => 'Personal style';

  @override
  String get checkInTopLine => 'YOUR PRIVATE JOURNAL';

  @override
  String get checkInTitle => 'Check-in';

  @override
  String get checkInSubtitle =>
      'A gentle snapshot of your routine over time. Your photos stay on this device.';

  @override
  String get photoFrontTitle => 'Front view';

  @override
  String get photoFrontSubtitle => 'Front · camera or gallery · eye level';

  @override
  String get photoSideTitle => 'Side view';

  @override
  String get photoSideSubtitle => 'Side · camera or gallery · natural posture';

  @override
  String get photoAdd => 'ADD PHOTO';

  @override
  String get photoTake => 'Take a photo';

  @override
  String get photoChooseGallery => 'Choose from gallery';

  @override
  String get checkInTipsTitle => 'For a useful comparison';

  @override
  String get checkInTipsBody =>
      'Face a window or use soft, even light. Keep the camera at eye level, use the same distance each time, and let your shoulders relax. Skip filters and intense posing.';

  @override
  String get checkInObservationsTitle => 'PRACTICAL OBSERVATIONS';

  @override
  String get checkInObservationsIntro =>
      'Choose what feels useful. Each reflection includes a low-pressure next step.';

  @override
  String get checkInNotesTitle => 'NOTES FOR YOU';

  @override
  String get checkInNotesHint =>
      'What felt good? Any small routine or style step to try next?';

  @override
  String get checkInSaving => 'Saving…';

  @override
  String get checkInSave => 'Save check-in on device';

  @override
  String get checkInDisclaimer =>
      'Lifestyle and grooming only; not medical or dermatological advice. GlowUp does not score your appearance.';

  @override
  String checkInPickerUnavailable(String details) {
    return 'Photo picker is unavailable here. $details';
  }

  @override
  String get checkInSaveNoteFallback => 'You can still save a note.';

  @override
  String get checkInPhotoToolsMissing =>
      'Photo tools are not available on this device. You can still save a note.';

  @override
  String get checkInPhotoSaveFailed =>
      'Could not keep this photo on the device. Please try another image.';

  @override
  String get checkInNeedsContent => 'Add a photo or a short note first.';

  @override
  String get checkInSaved => 'Check-in saved on this device.';

  @override
  String get observationHint => 'Choose a gentle reflection';

  @override
  String observationNextStep(String step) {
    return 'Next step · $step';
  }

  @override
  String observationWithNextStep(String observation, String step) {
    return '$observation · Next step: $step';
  }

  @override
  String get obsFaceShapeTitle => 'Face shape and framing';

  @override
  String get obsFaceShapeSofter => 'I noticed a softer or rounder outline';

  @override
  String get obsFaceShapeSofterNext =>
      'Save a haircut or glasses reference with a similar outline.';

  @override
  String get obsFaceShapeAngular =>
      'I noticed a longer or more angular outline';

  @override
  String get obsFaceShapeAngularNext =>
      'Try a frame or hairstyle reference that adds a little width.';

  @override
  String get obsFaceShapeUnsure => 'I am still figuring it out';

  @override
  String get obsFaceShapeUnsureNext =>
      'Take a relaxed photo at eye level in even light next time.';

  @override
  String get obsSymmetryTitle => 'Symmetry cues';

  @override
  String get obsSymmetryBalanced => 'The relaxed view felt balanced';

  @override
  String get obsSymmetryBalancedNext =>
      'Keep the camera level and compare similar lighting next time.';

  @override
  String get obsSymmetrySmallDifferences =>
      'I noticed small natural differences';

  @override
  String get obsSymmetrySmallDifferencesNext =>
      'Use a neutral pose; small differences are normal and need no correction.';

  @override
  String get obsSymmetryLighting => 'Lighting made it hard to tell';

  @override
  String get obsSymmetryLightingNext =>
      'Face a window and avoid overhead shadows for the next check-in.';

  @override
  String get obsPuffinessTitle => 'Morning puffiness or fatigue';

  @override
  String get obsPuffinessRested => 'I looked and felt rested';

  @override
  String get obsPuffinessRestedNext =>
      'Keep the sleep and morning routine that feels sustainable.';

  @override
  String get obsPuffinessTired => 'I felt a little puffy or tired';

  @override
  String get obsPuffinessTiredNext =>
      'Notice sleep timing and hydration over a few days; avoid judging one morning.';

  @override
  String get obsPuffinessNoPattern => 'No clear pattern yet';

  @override
  String get obsPuffinessNoPatternNext =>
      'Add a simple rested / tired note at your next check-in.';

  @override
  String get obsGroomingTitle => 'Hair, brows, and grooming';

  @override
  String get obsGroomingFeelsRight => 'My usual grooming felt right';

  @override
  String get obsGroomingFeelsRightNext =>
      'Repeat the small steps that feel comfortable and easy to maintain.';

  @override
  String get obsGroomingRefresh => 'I want to try a small refresh';

  @override
  String get obsGroomingRefreshNext =>
      'Save one haircut or brow reference and ask for a low-maintenance option.';

  @override
  String get obsGroomingUnsure => 'I am not sure what suits me';

  @override
  String get obsGroomingUnsureNext =>
      'Try brushing hair or brows into place and note what feels natural.';

  @override
  String get obsStyleTitle => 'Style fit and frames';

  @override
  String get obsStyleComfortable => 'The fit and colors felt comfortable';

  @override
  String get obsStyleComfortableNext =>
      'Save this outfit or frame combination as a reference.';

  @override
  String get obsStyleTryAnother => 'I want to test another fit or color';

  @override
  String get obsStyleTryAnotherNext =>
      'Try one alternate color or frame shape at a time in natural light.';

  @override
  String get obsStyleExploring => 'I am still exploring';

  @override
  String get obsStyleExploringNext =>
      'Notice comfort and fit first; there is no single correct style.';

  @override
  String get libraryTopLine => 'LEARN AT YOUR OWN PACE';

  @override
  String get libraryTitle => 'The library';

  @override
  String get librarySubtitle => 'Useful guides for the things you can control.';

  @override
  String get categoryAll => 'All';

  @override
  String get categoryPosture => 'Posture';

  @override
  String get categorySkin => 'Skin';

  @override
  String get categoryGrooming => 'Grooming';

  @override
  String get categoryHair => 'Hair';

  @override
  String get categoryStyle => 'Style';

  @override
  String get libraryMoveTitle => 'Move comfortably';

  @override
  String get libraryMoveBody =>
      'Stop any movement that causes pain. These guides are general wellness tips, not a substitute for professional advice.';

  @override
  String get guideTimerPause => 'Pause timer';

  @override
  String get guideTimerAgain => 'Start again';

  @override
  String get guideTimerStart => 'Start timer';

  @override
  String get guideTimerReset => 'Reset';

  @override
  String get guideDone => 'Done';

  @override
  String get guidePostureResetTitle => 'Posture & mobility';

  @override
  String get guidePostureResetSubtitle =>
      'Chin tucks and posture reset · 3 min';

  @override
  String get guidePostureResetSteps =>
      'Sit tall, soften your shoulders, and draw your chin gently back. Hold for a breath, release, then repeat slowly. Keep the movement small and comfortable.';

  @override
  String get guideNeckFlowTitle => 'Neck mobility flow';

  @override
  String get guideNeckFlowSubtitle => 'Side stretch and upper back · 4 min';

  @override
  String get guideNeckFlowSteps =>
      'Sit tall and let one ear drift toward the shoulder without lifting it. Return to center and switch sides. Then clasp your hands in front, gently round your upper back, and breathe. Keep each stretch easy; stop if anything hurts.';

  @override
  String get guideDeskResetTitle => 'Desk posture reset';

  @override
  String get guideDeskResetSubtitle =>
      'Shoulders, screen height, and easy movement · 2 min';

  @override
  String get guideDeskResetSteps =>
      'Let your feet rest comfortably, soften your shoulders, and bring your screen near eye level. Do five easy shoulder rolls, then stand or change position if it feels good. A reminder to vary positions is more useful than holding a rigid pose.';

  @override
  String get guideBalancedSkinBasicTitle => 'Balanced skin · simple routine';

  @override
  String get guideBalancedSkinBasicSubtitle =>
      'Combination or oily · low-cost basics';

  @override
  String get guideBalancedSkinBasicSteps =>
      'Morning: gentle cleanse or rinse, light moisturizer, and broad spectrum sunscreen. Evening: gentle cleanser and a light moisturizer. Keep the routine simple and patch test new products.';

  @override
  String get guideBalancedSkinFlexibleTitle =>
      'Combination or oily · flexible budget';

  @override
  String get guideBalancedSkinFlexibleSubtitle =>
      'Keep the routine gentle and uncluttered';

  @override
  String get guideBalancedSkinFlexibleSteps =>
      'Use a gentle cleanser, a light moisturizer, and broad spectrum sunscreen. If you want an optional product, add only one at a time and patch test first; a higher price does not guarantee a better fit.';

  @override
  String get guideComfortSkinBasicTitle => 'Comfort-first skin basics';

  @override
  String get guideComfortSkinBasicSubtitle =>
      'Dry or sensitive · low-cost options';

  @override
  String get guideComfortSkinBasicSteps =>
      'Choose a fragrance-free gentle cleanser and a basic moisturizer. Apply moisturizer while skin is slightly damp. Use sunscreen in the daytime. Introduce one product at a time and stop if irritation occurs.';

  @override
  String get guideComfortSkinFlexibleTitle =>
      'Dry or sensitive · flexible budget';

  @override
  String get guideComfortSkinFlexibleSubtitle =>
      'Fragrance-free, comfort-first choices';

  @override
  String get guideComfortSkinFlexibleSteps =>
      'Prioritize a gentle cleanser, a comfortable moisturizer, and daytime sunscreen. Look for fragrance-free basics if those feel better for you. Keep the number of products small and stop using anything that irritates your skin.';

  @override
  String get guideStarterRoutineTitle => 'Normal or unsure · starter routine';

  @override
  String get guideStarterRoutineSubtitle =>
      'Three simple steps · low-cost options';

  @override
  String get guideStarterRoutineSteps =>
      'Start with a gentle cleanser, basic moisturizer, and broad spectrum sunscreen. You do not need to identify a skin type before starting a simple routine. Add products only when you have a clear reason.';

  @override
  String get guideEverydayGroomingTitle => 'Everyday grooming';

  @override
  String get guideEverydayGroomingSubtitle =>
      'Simple, low-cost five-minute routine';

  @override
  String get guideEverydayGroomingSteps =>
      'Brush brows into place, tidy only stray hairs if you want, and use a gentle cleanser and moisturizer. Keep tools clean. There is no required grooming standard; choose what feels like you.';

  @override
  String get guideHairRhythmTitle => 'Find your hair rhythm';

  @override
  String get guideHairRhythmSubtitle => 'Wash, condition, and style basics';

  @override
  String get guideHairRhythmSteps =>
      'Adjust wash frequency to your scalp comfort. Condition the lengths, detangle gently, and use lower heat when practical. For a haircut, bring reference photos and ask for a low-maintenance shape.';

  @override
  String get guideLowMaintenanceCutTitle => 'Choose a low-maintenance haircut';

  @override
  String get guideLowMaintenanceCutSubtitle =>
      'Bring references and discuss upkeep';

  @override
  String get guideLowMaintenanceCutSteps =>
      'Collect two or three haircut references, then ask a stylist how each would work with your natural texture and desired upkeep. Ask for a small change first if you are unsure.';

  @override
  String get guideFacialHairBrowsTitle => 'Facial hair and brow tidy-up';

  @override
  String get guideFacialHairBrowsSubtitle =>
      'Shape gently · keep your natural look';

  @override
  String get guideFacialHairBrowsSteps =>
      'Brush brows and facial hair into their natural direction. If trimming, use clean tools and remove only a little at a time. A stylist or barber can suggest a shape that is easy to maintain.';

  @override
  String get guideGlassesFramesTitle => 'Explore glasses frames';

  @override
  String get guideGlassesFramesSubtitle =>
      'Comfort, fit, and your preferred shape';

  @override
  String get guideGlassesFramesSteps =>
      'Compare frame widths near your temples, check that the bridge feels comfortable, and try one shape with a different outline from your face. Choose what feels and looks right to you.';

  @override
  String get guideColorsTitle => 'Find colors you enjoy wearing';

  @override
  String get guideColorsSubtitle => 'A simple color harmony exercise';

  @override
  String get guideColorsSteps =>
      'In daylight, hold two clothing colors near your face and notice which one you enjoy wearing. Repeat with a neutral color. Treat this as a preference exercise, not a rule about skin tone.';

  @override
  String get guidePersonalStyleTitle => 'Personal style, made simple';

  @override
  String get guidePersonalStyleSubtitle => 'Comfort, fit, and everyday outfits';

  @override
  String get guidePersonalStyleSteps =>
      'Pick a comfortable outfit, check the fit at shoulders and waist, and try one color or accessory you enjoy. Save a reference photo for a future haircut or outfit idea.';

  @override
  String get progressTopLine => 'CONSISTENCY OVER PERFECTION';

  @override
  String get progressTopSymbol => '↗';

  @override
  String get progressTitle => 'Your progress';

  @override
  String get progressSubtitle => 'Notice the routines you’re building.';

  @override
  String get progressThisWeek => 'THIS WEEK';

  @override
  String progressActiveDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You showed up $count days this week.',
      one: 'You showed up 1 day this week.',
    );
    return '$_temp0';
  }

  @override
  String progressStreakLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'day streak',
    );
    return '$_temp0';
  }

  @override
  String progressCheckInsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'check-ins',
      one: 'check-in',
    );
    return '$_temp0';
  }

  @override
  String get progressJournalTitle => 'Check-in journal';

  @override
  String get progressOnDevice => 'On device';

  @override
  String get progressJournalNote =>
      'Newest first · entries and photos are stored on this device.';

  @override
  String get progressCompareTitle => 'Earlier and recent';

  @override
  String progressCompareBody(String earlier, String recent) {
    return '$earlier  →  $recent · Compare photos saved on this device.';
  }

  @override
  String get progressPrivateTitle => 'Your photos are private';

  @override
  String get progressPrivateBody =>
      'Progress images are stored locally on your device and are not part of account sync.';

  @override
  String get journalEmptyTitle => 'Your journal starts with you';

  @override
  String get journalEmptyBody =>
      'Save a check-in from the Check-In tab. Photos and notes stay in this app on your device.';

  @override
  String get journalObservationsTitle => 'Observations and next steps';

  @override
  String get journalPhotoOnlySaved => 'Photo check-in saved locally.';

  @override
  String get journalDisclaimer =>
      'Personal appearance notes only; not medical or dermatological advice.';

  @override
  String get journalClose => 'Close';

  @override
  String get journalPhotoCheckIn => 'Photo check-in';

  @override
  String journalObservationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved observations · tap to view',
      one: '1 saved observation · tap to view',
    );
    return '$_temp0';
  }

  @override
  String get journalKindNote => 'Note';

  @override
  String get journalKindFront => 'Front';

  @override
  String get journalKindSide => 'Side';

  @override
  String get profileTopLine => 'YOUR SPACE';

  @override
  String get profileTitle => 'Profile & settings';

  @override
  String get profileSubtitle => 'Keep your plan personal and private.';

  @override
  String get profileLocalTitle => 'Using GlowUp locally';

  @override
  String get profileSignedInTitle => 'Signed in with email';

  @override
  String get profileNoAccount => 'No account needed to get started';

  @override
  String get profileSignInEmail => 'Sign in with Email';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileSignInSubtitle => 'Optional · guest mode stays available';

  @override
  String get profileSignOutSubtitle => 'Keep this device’s local data';

  @override
  String get profileAccountSync => 'Account sync';

  @override
  String get syncLocalOnly => 'Local only';

  @override
  String get syncSyncing => 'Syncing';

  @override
  String get syncSynced => 'Synced';

  @override
  String get syncPending => 'Queued for retry';

  @override
  String get syncAccountConflict => 'Account mismatch';

  @override
  String get profileReminderTitle => 'Daily reminders';

  @override
  String get profileReminderEmpty => 'Choose a time that suits you';

  @override
  String profileReminderValue(String time) {
    return 'Daily reminder · $time';
  }

  @override
  String get profileLanguageTitle => 'Language';

  @override
  String get profileLanguageSheetTitle => 'Choose language';

  @override
  String get languageSystem => 'System';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'العربية';

  @override
  String get profileSoundsTitle => 'Sounds';

  @override
  String get profileSoundsSubtitle =>
      'Soft sounds for checks and finished timers';

  @override
  String get profilePhotosTitle => 'Photos stay on this device';

  @override
  String get profilePhotosSubtitle => 'Local storage controls';

  @override
  String get profileSyncInfoTitle => 'What syncs when you sign in';

  @override
  String get profileSyncInfoBody =>
      'Plan duration and focus, daily and weekly habit completion, streak, and reminder preference sync to your account. Check-in photos, private notes, and appearance observations stay on this device and are never uploaded.';

  @override
  String get profileAbout => 'ABOUT GLOWUP';

  @override
  String get profileSelfCareTitle => 'A note on self-care';

  @override
  String get profileSelfCareBody =>
      'GlowUp supports practical grooming, movement, and routine habits. It does not rate your face or define how you should look.';

  @override
  String get profileDisclaimer =>
      'Lifestyle and grooming information only. GlowUp is not medical or dermatological advice. For personal health concerns, speak with a qualified professional.';

  @override
  String get profileFooter => 'GlowUp · small steps, steady care';

  @override
  String get signOutDialogTitle => 'Sign out?';

  @override
  String signOutDialogBody(String email) {
    return 'You’ll sign out of $email. Your local photos, notes, and device data will stay on this device.';
  }

  @override
  String get commonCancel => 'Cancel';

  @override
  String signOutFailed(String error) {
    return 'Could not sign out: $error';
  }

  @override
  String get privacyDialogTitle => 'Local storage';

  @override
  String get privacyDialogBody =>
      'Check-in photos are copied into GlowUp’s private app storage on this device. Habit progress, plan settings, notes, and reminder time are stored locally. Nothing syncs unless an account provider is connected; check-in photos stay local.';

  @override
  String get privacyDialogOk => 'Got it';

  @override
  String get accountCreateTitle => 'Create an email account';

  @override
  String get accountIntro =>
      'Guest mode always works. Your plan settings, habit history, streak, and reminder preference can sync to this account. Photos, private notes, and appearance observations stay on this device.';

  @override
  String get accountEmailHint => 'Email address';

  @override
  String get accountPasswordHint => 'Password';

  @override
  String get accountInvalidEmail => 'Enter a valid email address.';

  @override
  String get accountShortPassword =>
      'Use a password with at least 6 characters.';

  @override
  String get accountNotConfigured =>
      'Supabase is not configured. You can keep using GlowUp locally.';

  @override
  String get accountConfirmEmail =>
      'Check your email to confirm the new account, then sign in here.';

  @override
  String get accountLocalModeNote =>
      'Account access is unavailable in local mode. Configure SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY to enable it.';

  @override
  String get accountPleaseWait => 'Please wait…';

  @override
  String get accountCreateButton => 'Create account';

  @override
  String get accountSignInButton => 'Sign in';

  @override
  String get accountSwitchToSignIn => 'Already have an account? Sign in';

  @override
  String get accountSwitchToCreate => 'New here? Create an account';

  @override
  String get accountFooter =>
      'If email confirmation is enabled in Supabase, check your inbox after sign-up. Sign-out never clears this device’s local data.';
}
