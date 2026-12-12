// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'GlowUp'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Check-In'**
  String get navCheckIn;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @countOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total}'**
  String countOfTotal(int done, int total);

  /// No description provided for @percentValue.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percentValue(int value);

  /// No description provided for @todayHeadline.
  ///
  /// In en, this message translates to:
  /// **'A little better,\nevery day.'**
  String get todayHeadline;

  /// No description provided for @todaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Build a routine that feels good to keep.'**
  String get todaySubtitle;

  /// No description provided for @todayRhythmLabel.
  ///
  /// In en, this message translates to:
  /// **'YOUR DAILY RHYTHM'**
  String get todayRhythmLabel;

  /// No description provided for @todayHabitsDone.
  ///
  /// In en, this message translates to:
  /// **'{total, plural, =1{{done} of 1 habit done} other{{done} of {total} habits done}}'**
  String todayHabitsDone(int done, int total);

  /// No description provided for @todayStreak.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} day streak}}'**
  String todayStreak(int count);

  /// No description provided for @todayKeepPace.
  ///
  /// In en, this message translates to:
  /// **'Keep your pace'**
  String get todayKeepPace;

  /// No description provided for @todayYourPlan.
  ///
  /// In en, this message translates to:
  /// **'YOUR PLAN'**
  String get todayYourPlan;

  /// No description provided for @planDurationDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String planDurationDays(int count);

  /// No description provided for @planSummary.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Your 1-day plan · {goal}} other{Your {days}-day plan · {goal}}}'**
  String planSummary(int days, String goal);

  /// No description provided for @todayPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Today’s plan'**
  String get todayPlanTitle;

  /// No description provided for @todayMorning.
  ///
  /// In en, this message translates to:
  /// **'MORNING · AM'**
  String get todayMorning;

  /// No description provided for @todayEvening.
  ///
  /// In en, this message translates to:
  /// **'EVENING · PM'**
  String get todayEvening;

  /// No description provided for @todayWeeklyHabits.
  ///
  /// In en, this message translates to:
  /// **'WEEKLY HABITS'**
  String get todayWeeklyHabits;

  /// No description provided for @todayQuickReset.
  ///
  /// In en, this message translates to:
  /// **'QUICK RESET'**
  String get todayQuickReset;

  /// No description provided for @quickPostureLabel.
  ///
  /// In en, this message translates to:
  /// **'Posture check'**
  String get quickPostureLabel;

  /// No description provided for @quickPostureDone.
  ///
  /// In en, this message translates to:
  /// **'Checked today'**
  String get quickPostureDone;

  /// No description provided for @quickPostureTodo.
  ///
  /// In en, this message translates to:
  /// **'Tap to check off'**
  String get quickPostureTodo;

  /// No description provided for @quickHydrationLabel.
  ///
  /// In en, this message translates to:
  /// **'Hydration'**
  String get quickHydrationLabel;

  /// No description provided for @quickHydrationDone.
  ///
  /// In en, this message translates to:
  /// **'Glass logged today'**
  String get quickHydrationDone;

  /// No description provided for @quickHydrationTodo.
  ///
  /// In en, this message translates to:
  /// **'Tap to log a glass'**
  String get quickHydrationTodo;

  /// No description provided for @todayFooter.
  ///
  /// In en, this message translates to:
  /// **'Small, repeatable habits tend to last. Choose what works for you.'**
  String get todayFooter;

  /// No description provided for @goalClearSkin.
  ///
  /// In en, this message translates to:
  /// **'Clearer skin'**
  String get goalClearSkin;

  /// No description provided for @goalReducePuffiness.
  ///
  /// In en, this message translates to:
  /// **'Reduce morning puffiness'**
  String get goalReducePuffiness;

  /// No description provided for @goalBetterPosture.
  ///
  /// In en, this message translates to:
  /// **'Better posture'**
  String get goalBetterPosture;

  /// No description provided for @goalHairStyle.
  ///
  /// In en, this message translates to:
  /// **'Hair and style consistency'**
  String get goalHairStyle;

  /// No description provided for @habitAmWaterTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with a glass of water'**
  String get habitAmWaterTitle;

  /// No description provided for @habitAmWaterTag.
  ///
  /// In en, this message translates to:
  /// **'Hydration'**
  String get habitAmWaterTag;

  /// No description provided for @habitAmPostureTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-minute posture reset'**
  String get habitAmPostureTitle;

  /// No description provided for @habitAmPostureTag.
  ///
  /// In en, this message translates to:
  /// **'Posture'**
  String get habitAmPostureTag;

  /// No description provided for @habitAmSkincareTitle.
  ///
  /// In en, this message translates to:
  /// **'Gentle morning skincare'**
  String get habitAmSkincareTitle;

  /// No description provided for @habitAmSkincareTag.
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get habitAmSkincareTag;

  /// No description provided for @habitPmCleanseTitle.
  ///
  /// In en, this message translates to:
  /// **'Cleanse and moisturize'**
  String get habitPmCleanseTitle;

  /// No description provided for @habitPmCleanseTag.
  ///
  /// In en, this message translates to:
  /// **'Skincare'**
  String get habitPmCleanseTag;

  /// No description provided for @habitPmStretchTitle.
  ///
  /// In en, this message translates to:
  /// **'Unwind with a neck stretch'**
  String get habitPmStretchTitle;

  /// No description provided for @habitPmStretchTag.
  ///
  /// In en, this message translates to:
  /// **'Mobility'**
  String get habitPmStretchTag;

  /// No description provided for @habitPmPrepTitle.
  ///
  /// In en, this message translates to:
  /// **'Set out tomorrow’s essentials'**
  String get habitPmPrepTitle;

  /// No description provided for @habitPmPrepTag.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get habitPmPrepTag;

  /// No description provided for @habitWkResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your space and routine'**
  String get habitWkResetTitle;

  /// No description provided for @habitWkResetTag.
  ///
  /// In en, this message translates to:
  /// **'Weekly reset'**
  String get habitWkResetTag;

  /// No description provided for @habitWkReflectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reflect on what felt good'**
  String get habitWkReflectTitle;

  /// No description provided for @habitWkReflectTag.
  ///
  /// In en, this message translates to:
  /// **'Weekly reflection'**
  String get habitWkReflectTag;

  /// No description provided for @habitWkStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Plan one outfit you enjoy'**
  String get habitWkStyleTitle;

  /// No description provided for @habitWkStyleTag.
  ///
  /// In en, this message translates to:
  /// **'Personal style'**
  String get habitWkStyleTag;

  /// No description provided for @checkInTopLine.
  ///
  /// In en, this message translates to:
  /// **'YOUR PRIVATE JOURNAL'**
  String get checkInTopLine;

  /// No description provided for @checkInTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get checkInTitle;

  /// No description provided for @checkInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A gentle snapshot of your routine over time. Your photos stay on this device.'**
  String get checkInSubtitle;

  /// No description provided for @photoFrontTitle.
  ///
  /// In en, this message translates to:
  /// **'Front view'**
  String get photoFrontTitle;

  /// No description provided for @photoFrontSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Front · camera or gallery · eye level'**
  String get photoFrontSubtitle;

  /// No description provided for @photoSideTitle.
  ///
  /// In en, this message translates to:
  /// **'Side view'**
  String get photoSideTitle;

  /// No description provided for @photoSideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Side · camera or gallery · natural posture'**
  String get photoSideSubtitle;

  /// No description provided for @photoAdd.
  ///
  /// In en, this message translates to:
  /// **'ADD PHOTO'**
  String get photoAdd;

  /// No description provided for @photoTake.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get photoTake;

  /// No description provided for @photoChooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get photoChooseGallery;

  /// No description provided for @checkInTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'For a useful comparison'**
  String get checkInTipsTitle;

  /// No description provided for @checkInTipsBody.
  ///
  /// In en, this message translates to:
  /// **'Face a window or use soft, even light. Keep the camera at eye level, use the same distance each time, and let your shoulders relax. Skip filters and intense posing.'**
  String get checkInTipsBody;

  /// No description provided for @checkInObservationsTitle.
  ///
  /// In en, this message translates to:
  /// **'PRACTICAL OBSERVATIONS'**
  String get checkInObservationsTitle;

  /// No description provided for @checkInObservationsIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose what feels useful. Each reflection includes a low-pressure next step.'**
  String get checkInObservationsIntro;

  /// No description provided for @checkInNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'NOTES FOR YOU'**
  String get checkInNotesTitle;

  /// No description provided for @checkInNotesHint.
  ///
  /// In en, this message translates to:
  /// **'What felt good? Any small routine or style step to try next?'**
  String get checkInNotesHint;

  /// No description provided for @checkInSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get checkInSaving;

  /// No description provided for @checkInSave.
  ///
  /// In en, this message translates to:
  /// **'Save check-in on device'**
  String get checkInSave;

  /// No description provided for @checkInDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle and grooming only; not medical or dermatological advice. GlowUp does not score your appearance.'**
  String get checkInDisclaimer;

  /// No description provided for @checkInPickerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Photo picker is unavailable here. {details}'**
  String checkInPickerUnavailable(String details);

  /// No description provided for @checkInSaveNoteFallback.
  ///
  /// In en, this message translates to:
  /// **'You can still save a note.'**
  String get checkInSaveNoteFallback;

  /// No description provided for @checkInPhotoToolsMissing.
  ///
  /// In en, this message translates to:
  /// **'Photo tools are not available on this device. You can still save a note.'**
  String get checkInPhotoToolsMissing;

  /// No description provided for @checkInPhotoSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not keep this photo on the device. Please try another image.'**
  String get checkInPhotoSaveFailed;

  /// No description provided for @checkInNeedsContent.
  ///
  /// In en, this message translates to:
  /// **'Add a photo or a short note first.'**
  String get checkInNeedsContent;

  /// No description provided for @checkInSaved.
  ///
  /// In en, this message translates to:
  /// **'Check-in saved on this device.'**
  String get checkInSaved;

  /// No description provided for @observationHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a gentle reflection'**
  String get observationHint;

  /// No description provided for @observationNextStep.
  ///
  /// In en, this message translates to:
  /// **'Next step · {step}'**
  String observationNextStep(String step);

  /// No description provided for @observationWithNextStep.
  ///
  /// In en, this message translates to:
  /// **'{observation} · Next step: {step}'**
  String observationWithNextStep(String observation, String step);

  /// No description provided for @obsFaceShapeTitle.
  ///
  /// In en, this message translates to:
  /// **'Face shape and framing'**
  String get obsFaceShapeTitle;

  /// No description provided for @obsFaceShapeSofter.
  ///
  /// In en, this message translates to:
  /// **'I noticed a softer or rounder outline'**
  String get obsFaceShapeSofter;

  /// No description provided for @obsFaceShapeSofterNext.
  ///
  /// In en, this message translates to:
  /// **'Save a haircut or glasses reference with a similar outline.'**
  String get obsFaceShapeSofterNext;

  /// No description provided for @obsFaceShapeAngular.
  ///
  /// In en, this message translates to:
  /// **'I noticed a longer or more angular outline'**
  String get obsFaceShapeAngular;

  /// No description provided for @obsFaceShapeAngularNext.
  ///
  /// In en, this message translates to:
  /// **'Try a frame or hairstyle reference that adds a little width.'**
  String get obsFaceShapeAngularNext;

  /// No description provided for @obsFaceShapeUnsure.
  ///
  /// In en, this message translates to:
  /// **'I am still figuring it out'**
  String get obsFaceShapeUnsure;

  /// No description provided for @obsFaceShapeUnsureNext.
  ///
  /// In en, this message translates to:
  /// **'Take a relaxed photo at eye level in even light next time.'**
  String get obsFaceShapeUnsureNext;

  /// No description provided for @obsSymmetryTitle.
  ///
  /// In en, this message translates to:
  /// **'Symmetry cues'**
  String get obsSymmetryTitle;

  /// No description provided for @obsSymmetryBalanced.
  ///
  /// In en, this message translates to:
  /// **'The relaxed view felt balanced'**
  String get obsSymmetryBalanced;

  /// No description provided for @obsSymmetryBalancedNext.
  ///
  /// In en, this message translates to:
  /// **'Keep the camera level and compare similar lighting next time.'**
  String get obsSymmetryBalancedNext;

  /// No description provided for @obsSymmetrySmallDifferences.
  ///
  /// In en, this message translates to:
  /// **'I noticed small natural differences'**
  String get obsSymmetrySmallDifferences;

  /// No description provided for @obsSymmetrySmallDifferencesNext.
  ///
  /// In en, this message translates to:
  /// **'Use a neutral pose; small differences are normal and need no correction.'**
  String get obsSymmetrySmallDifferencesNext;

  /// No description provided for @obsSymmetryLighting.
  ///
  /// In en, this message translates to:
  /// **'Lighting made it hard to tell'**
  String get obsSymmetryLighting;

  /// No description provided for @obsSymmetryLightingNext.
  ///
  /// In en, this message translates to:
  /// **'Face a window and avoid overhead shadows for the next check-in.'**
  String get obsSymmetryLightingNext;

  /// No description provided for @obsPuffinessTitle.
  ///
  /// In en, this message translates to:
  /// **'Morning puffiness or fatigue'**
  String get obsPuffinessTitle;

  /// No description provided for @obsPuffinessRested.
  ///
  /// In en, this message translates to:
  /// **'I looked and felt rested'**
  String get obsPuffinessRested;

  /// No description provided for @obsPuffinessRestedNext.
  ///
  /// In en, this message translates to:
  /// **'Keep the sleep and morning routine that feels sustainable.'**
  String get obsPuffinessRestedNext;

  /// No description provided for @obsPuffinessTired.
  ///
  /// In en, this message translates to:
  /// **'I felt a little puffy or tired'**
  String get obsPuffinessTired;

  /// No description provided for @obsPuffinessTiredNext.
  ///
  /// In en, this message translates to:
  /// **'Notice sleep timing and hydration over a few days; avoid judging one morning.'**
  String get obsPuffinessTiredNext;

  /// No description provided for @obsPuffinessNoPattern.
  ///
  /// In en, this message translates to:
  /// **'No clear pattern yet'**
  String get obsPuffinessNoPattern;

  /// No description provided for @obsPuffinessNoPatternNext.
  ///
  /// In en, this message translates to:
  /// **'Add a simple rested / tired note at your next check-in.'**
  String get obsPuffinessNoPatternNext;

  /// No description provided for @obsGroomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Hair, brows, and grooming'**
  String get obsGroomingTitle;

  /// No description provided for @obsGroomingFeelsRight.
  ///
  /// In en, this message translates to:
  /// **'My usual grooming felt right'**
  String get obsGroomingFeelsRight;

  /// No description provided for @obsGroomingFeelsRightNext.
  ///
  /// In en, this message translates to:
  /// **'Repeat the small steps that feel comfortable and easy to maintain.'**
  String get obsGroomingFeelsRightNext;

  /// No description provided for @obsGroomingRefresh.
  ///
  /// In en, this message translates to:
  /// **'I want to try a small refresh'**
  String get obsGroomingRefresh;

  /// No description provided for @obsGroomingRefreshNext.
  ///
  /// In en, this message translates to:
  /// **'Save one haircut or brow reference and ask for a low-maintenance option.'**
  String get obsGroomingRefreshNext;

  /// No description provided for @obsGroomingUnsure.
  ///
  /// In en, this message translates to:
  /// **'I am not sure what suits me'**
  String get obsGroomingUnsure;

  /// No description provided for @obsGroomingUnsureNext.
  ///
  /// In en, this message translates to:
  /// **'Try brushing hair or brows into place and note what feels natural.'**
  String get obsGroomingUnsureNext;

  /// No description provided for @obsStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Style fit and frames'**
  String get obsStyleTitle;

  /// No description provided for @obsStyleComfortable.
  ///
  /// In en, this message translates to:
  /// **'The fit and colors felt comfortable'**
  String get obsStyleComfortable;

  /// No description provided for @obsStyleComfortableNext.
  ///
  /// In en, this message translates to:
  /// **'Save this outfit or frame combination as a reference.'**
  String get obsStyleComfortableNext;

  /// No description provided for @obsStyleTryAnother.
  ///
  /// In en, this message translates to:
  /// **'I want to test another fit or color'**
  String get obsStyleTryAnother;

  /// No description provided for @obsStyleTryAnotherNext.
  ///
  /// In en, this message translates to:
  /// **'Try one alternate color or frame shape at a time in natural light.'**
  String get obsStyleTryAnotherNext;

  /// No description provided for @obsStyleExploring.
  ///
  /// In en, this message translates to:
  /// **'I am still exploring'**
  String get obsStyleExploring;

  /// No description provided for @obsStyleExploringNext.
  ///
  /// In en, this message translates to:
  /// **'Notice comfort and fit first; there is no single correct style.'**
  String get obsStyleExploringNext;

  /// No description provided for @libraryTopLine.
  ///
  /// In en, this message translates to:
  /// **'LEARN AT YOUR OWN PACE'**
  String get libraryTopLine;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'The library'**
  String get libraryTitle;

  /// No description provided for @librarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Useful guides for the things you can control.'**
  String get librarySubtitle;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @categoryPosture.
  ///
  /// In en, this message translates to:
  /// **'Posture'**
  String get categoryPosture;

  /// No description provided for @categorySkin.
  ///
  /// In en, this message translates to:
  /// **'Skin'**
  String get categorySkin;

  /// No description provided for @categoryGrooming.
  ///
  /// In en, this message translates to:
  /// **'Grooming'**
  String get categoryGrooming;

  /// No description provided for @categoryHair.
  ///
  /// In en, this message translates to:
  /// **'Hair'**
  String get categoryHair;

  /// No description provided for @categoryStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get categoryStyle;

  /// No description provided for @libraryMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move comfortably'**
  String get libraryMoveTitle;

  /// No description provided for @libraryMoveBody.
  ///
  /// In en, this message translates to:
  /// **'Stop any movement that causes pain. These guides are general wellness tips, not a substitute for professional advice.'**
  String get libraryMoveBody;

  /// No description provided for @guideTimerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause timer'**
  String get guideTimerPause;

  /// No description provided for @guideTimerAgain.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get guideTimerAgain;

  /// No description provided for @guideTimerStart.
  ///
  /// In en, this message translates to:
  /// **'Start timer'**
  String get guideTimerStart;

  /// No description provided for @guideTimerReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get guideTimerReset;

  /// No description provided for @guideDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get guideDone;

  /// No description provided for @guidePostureResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Posture & mobility'**
  String get guidePostureResetTitle;

  /// No description provided for @guidePostureResetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Chin tucks and posture reset · 3 min'**
  String get guidePostureResetSubtitle;

  /// No description provided for @guidePostureResetSteps.
  ///
  /// In en, this message translates to:
  /// **'Sit tall, soften your shoulders, and draw your chin gently back. Hold for a breath, release, then repeat slowly. Keep the movement small and comfortable.'**
  String get guidePostureResetSteps;

  /// No description provided for @guideNeckFlowTitle.
  ///
  /// In en, this message translates to:
  /// **'Neck mobility flow'**
  String get guideNeckFlowTitle;

  /// No description provided for @guideNeckFlowSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Side stretch and upper back · 4 min'**
  String get guideNeckFlowSubtitle;

  /// No description provided for @guideNeckFlowSteps.
  ///
  /// In en, this message translates to:
  /// **'Sit tall and let one ear drift toward the shoulder without lifting it. Return to center and switch sides. Then clasp your hands in front, gently round your upper back, and breathe. Keep each stretch easy; stop if anything hurts.'**
  String get guideNeckFlowSteps;

  /// No description provided for @guideDeskResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Desk posture reset'**
  String get guideDeskResetTitle;

  /// No description provided for @guideDeskResetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shoulders, screen height, and easy movement · 2 min'**
  String get guideDeskResetSubtitle;

  /// No description provided for @guideDeskResetSteps.
  ///
  /// In en, this message translates to:
  /// **'Let your feet rest comfortably, soften your shoulders, and bring your screen near eye level. Do five easy shoulder rolls, then stand or change position if it feels good. A reminder to vary positions is more useful than holding a rigid pose.'**
  String get guideDeskResetSteps;

  /// No description provided for @guideBalancedSkinBasicTitle.
  ///
  /// In en, this message translates to:
  /// **'Balanced skin · simple routine'**
  String get guideBalancedSkinBasicTitle;

  /// No description provided for @guideBalancedSkinBasicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Combination or oily · low-cost basics'**
  String get guideBalancedSkinBasicSubtitle;

  /// No description provided for @guideBalancedSkinBasicSteps.
  ///
  /// In en, this message translates to:
  /// **'Morning: gentle cleanse or rinse, light moisturizer, and broad spectrum sunscreen. Evening: gentle cleanser and a light moisturizer. Keep the routine simple and patch test new products.'**
  String get guideBalancedSkinBasicSteps;

  /// No description provided for @guideBalancedSkinFlexibleTitle.
  ///
  /// In en, this message translates to:
  /// **'Combination or oily · flexible budget'**
  String get guideBalancedSkinFlexibleTitle;

  /// No description provided for @guideBalancedSkinFlexibleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep the routine gentle and uncluttered'**
  String get guideBalancedSkinFlexibleSubtitle;

  /// No description provided for @guideBalancedSkinFlexibleSteps.
  ///
  /// In en, this message translates to:
  /// **'Use a gentle cleanser, a light moisturizer, and broad spectrum sunscreen. If you want an optional product, add only one at a time and patch test first; a higher price does not guarantee a better fit.'**
  String get guideBalancedSkinFlexibleSteps;

  /// No description provided for @guideComfortSkinBasicTitle.
  ///
  /// In en, this message translates to:
  /// **'Comfort-first skin basics'**
  String get guideComfortSkinBasicTitle;

  /// No description provided for @guideComfortSkinBasicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Dry or sensitive · low-cost options'**
  String get guideComfortSkinBasicSubtitle;

  /// No description provided for @guideComfortSkinBasicSteps.
  ///
  /// In en, this message translates to:
  /// **'Choose a fragrance-free gentle cleanser and a basic moisturizer. Apply moisturizer while skin is slightly damp. Use sunscreen in the daytime. Introduce one product at a time and stop if irritation occurs.'**
  String get guideComfortSkinBasicSteps;

  /// No description provided for @guideComfortSkinFlexibleTitle.
  ///
  /// In en, this message translates to:
  /// **'Dry or sensitive · flexible budget'**
  String get guideComfortSkinFlexibleTitle;

  /// No description provided for @guideComfortSkinFlexibleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fragrance-free, comfort-first choices'**
  String get guideComfortSkinFlexibleSubtitle;

  /// No description provided for @guideComfortSkinFlexibleSteps.
  ///
  /// In en, this message translates to:
  /// **'Prioritize a gentle cleanser, a comfortable moisturizer, and daytime sunscreen. Look for fragrance-free basics if those feel better for you. Keep the number of products small and stop using anything that irritates your skin.'**
  String get guideComfortSkinFlexibleSteps;

  /// No description provided for @guideStarterRoutineTitle.
  ///
  /// In en, this message translates to:
  /// **'Normal or unsure · starter routine'**
  String get guideStarterRoutineTitle;

  /// No description provided for @guideStarterRoutineSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Three simple steps · low-cost options'**
  String get guideStarterRoutineSubtitle;

  /// No description provided for @guideStarterRoutineSteps.
  ///
  /// In en, this message translates to:
  /// **'Start with a gentle cleanser, basic moisturizer, and broad spectrum sunscreen. You do not need to identify a skin type before starting a simple routine. Add products only when you have a clear reason.'**
  String get guideStarterRoutineSteps;

  /// No description provided for @guideEverydayGroomingTitle.
  ///
  /// In en, this message translates to:
  /// **'Everyday grooming'**
  String get guideEverydayGroomingTitle;

  /// No description provided for @guideEverydayGroomingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Simple, low-cost five-minute routine'**
  String get guideEverydayGroomingSubtitle;

  /// No description provided for @guideEverydayGroomingSteps.
  ///
  /// In en, this message translates to:
  /// **'Brush brows into place, tidy only stray hairs if you want, and use a gentle cleanser and moisturizer. Keep tools clean. There is no required grooming standard; choose what feels like you.'**
  String get guideEverydayGroomingSteps;

  /// No description provided for @guideHairRhythmTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your hair rhythm'**
  String get guideHairRhythmTitle;

  /// No description provided for @guideHairRhythmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Wash, condition, and style basics'**
  String get guideHairRhythmSubtitle;

  /// No description provided for @guideHairRhythmSteps.
  ///
  /// In en, this message translates to:
  /// **'Adjust wash frequency to your scalp comfort. Condition the lengths, detangle gently, and use lower heat when practical. For a haircut, bring reference photos and ask for a low-maintenance shape.'**
  String get guideHairRhythmSteps;

  /// No description provided for @guideLowMaintenanceCutTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a low-maintenance haircut'**
  String get guideLowMaintenanceCutTitle;

  /// No description provided for @guideLowMaintenanceCutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Bring references and discuss upkeep'**
  String get guideLowMaintenanceCutSubtitle;

  /// No description provided for @guideLowMaintenanceCutSteps.
  ///
  /// In en, this message translates to:
  /// **'Collect two or three haircut references, then ask a stylist how each would work with your natural texture and desired upkeep. Ask for a small change first if you are unsure.'**
  String get guideLowMaintenanceCutSteps;

  /// No description provided for @guideFacialHairBrowsTitle.
  ///
  /// In en, this message translates to:
  /// **'Facial hair and brow tidy-up'**
  String get guideFacialHairBrowsTitle;

  /// No description provided for @guideFacialHairBrowsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shape gently · keep your natural look'**
  String get guideFacialHairBrowsSubtitle;

  /// No description provided for @guideFacialHairBrowsSteps.
  ///
  /// In en, this message translates to:
  /// **'Brush brows and facial hair into their natural direction. If trimming, use clean tools and remove only a little at a time. A stylist or barber can suggest a shape that is easy to maintain.'**
  String get guideFacialHairBrowsSteps;

  /// No description provided for @guideGlassesFramesTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore glasses frames'**
  String get guideGlassesFramesTitle;

  /// No description provided for @guideGlassesFramesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Comfort, fit, and your preferred shape'**
  String get guideGlassesFramesSubtitle;

  /// No description provided for @guideGlassesFramesSteps.
  ///
  /// In en, this message translates to:
  /// **'Compare frame widths near your temples, check that the bridge feels comfortable, and try one shape with a different outline from your face. Choose what feels and looks right to you.'**
  String get guideGlassesFramesSteps;

  /// No description provided for @guideColorsTitle.
  ///
  /// In en, this message translates to:
  /// **'Find colors you enjoy wearing'**
  String get guideColorsTitle;

  /// No description provided for @guideColorsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A simple color harmony exercise'**
  String get guideColorsSubtitle;

  /// No description provided for @guideColorsSteps.
  ///
  /// In en, this message translates to:
  /// **'In daylight, hold two clothing colors near your face and notice which one you enjoy wearing. Repeat with a neutral color. Treat this as a preference exercise, not a rule about skin tone.'**
  String get guideColorsSteps;

  /// No description provided for @guidePersonalStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal style, made simple'**
  String get guidePersonalStyleTitle;

  /// No description provided for @guidePersonalStyleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Comfort, fit, and everyday outfits'**
  String get guidePersonalStyleSubtitle;

  /// No description provided for @guidePersonalStyleSteps.
  ///
  /// In en, this message translates to:
  /// **'Pick a comfortable outfit, check the fit at shoulders and waist, and try one color or accessory you enjoy. Save a reference photo for a future haircut or outfit idea.'**
  String get guidePersonalStyleSteps;

  /// No description provided for @progressTopLine.
  ///
  /// In en, this message translates to:
  /// **'CONSISTENCY OVER PERFECTION'**
  String get progressTopLine;

  /// No description provided for @progressTopSymbol.
  ///
  /// In en, this message translates to:
  /// **'↗'**
  String get progressTopSymbol;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get progressTitle;

  /// No description provided for @progressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notice the routines you’re building.'**
  String get progressSubtitle;

  /// No description provided for @progressThisWeek.
  ///
  /// In en, this message translates to:
  /// **'THIS WEEK'**
  String get progressThisWeek;

  /// No description provided for @progressActiveDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You showed up 1 day this week.} other{You showed up {count} days this week.}}'**
  String progressActiveDays(int count);

  /// No description provided for @progressStreakLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{day streak}}'**
  String progressStreakLabel(int count);

  /// No description provided for @progressCheckInsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{check-in} other{check-ins}}'**
  String progressCheckInsLabel(int count);

  /// No description provided for @progressJournalTitle.
  ///
  /// In en, this message translates to:
  /// **'Check-in journal'**
  String get progressJournalTitle;

  /// No description provided for @progressOnDevice.
  ///
  /// In en, this message translates to:
  /// **'On device'**
  String get progressOnDevice;

  /// No description provided for @progressJournalNote.
  ///
  /// In en, this message translates to:
  /// **'Newest first · entries and photos are stored on this device.'**
  String get progressJournalNote;

  /// No description provided for @progressCompareTitle.
  ///
  /// In en, this message translates to:
  /// **'Earlier and recent'**
  String get progressCompareTitle;

  /// No description provided for @progressCompareBody.
  ///
  /// In en, this message translates to:
  /// **'{earlier}  →  {recent} · Compare photos saved on this device.'**
  String progressCompareBody(String earlier, String recent);

  /// No description provided for @progressPrivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Your photos are private'**
  String get progressPrivateTitle;

  /// No description provided for @progressPrivateBody.
  ///
  /// In en, this message translates to:
  /// **'Progress images are stored locally on your device and are not part of account sync.'**
  String get progressPrivateBody;

  /// No description provided for @journalEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your journal starts with you'**
  String get journalEmptyTitle;

  /// No description provided for @journalEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Save a check-in from the Check-In tab. Photos and notes stay in this app on your device.'**
  String get journalEmptyBody;

  /// No description provided for @journalObservationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Observations and next steps'**
  String get journalObservationsTitle;

  /// No description provided for @journalPhotoOnlySaved.
  ///
  /// In en, this message translates to:
  /// **'Photo check-in saved locally.'**
  String get journalPhotoOnlySaved;

  /// No description provided for @journalDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Personal appearance notes only; not medical or dermatological advice.'**
  String get journalDisclaimer;

  /// No description provided for @journalClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get journalClose;

  /// No description provided for @journalPhotoCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Photo check-in'**
  String get journalPhotoCheckIn;

  /// No description provided for @journalObservationCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 saved observation · tap to view} other{{count} saved observations · tap to view}}'**
  String journalObservationCount(int count);

  /// No description provided for @journalKindNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get journalKindNote;

  /// No description provided for @journalKindFront.
  ///
  /// In en, this message translates to:
  /// **'Front'**
  String get journalKindFront;

  /// No description provided for @journalKindSide.
  ///
  /// In en, this message translates to:
  /// **'Side'**
  String get journalKindSide;

  /// No description provided for @profileTopLine.
  ///
  /// In en, this message translates to:
  /// **'YOUR SPACE'**
  String get profileTopLine;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile & settings'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your plan personal and private.'**
  String get profileSubtitle;

  /// No description provided for @profileLocalTitle.
  ///
  /// In en, this message translates to:
  /// **'Using GlowUp locally'**
  String get profileLocalTitle;

  /// No description provided for @profileSignedInTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed in with email'**
  String get profileSignedInTitle;

  /// No description provided for @profileNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account needed to get started'**
  String get profileNoAccount;

  /// No description provided for @profileSignInEmail.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Email'**
  String get profileSignInEmail;

  /// No description provided for @profileSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOut;

  /// No description provided for @profileSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional · guest mode stays available'**
  String get profileSignInSubtitle;

  /// No description provided for @profileSignOutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep this device’s local data'**
  String get profileSignOutSubtitle;

  /// No description provided for @profileAccountSync.
  ///
  /// In en, this message translates to:
  /// **'Account sync'**
  String get profileAccountSync;

  /// No description provided for @syncLocalOnly.
  ///
  /// In en, this message translates to:
  /// **'Local only'**
  String get syncLocalOnly;

  /// No description provided for @syncSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get syncSyncing;

  /// No description provided for @syncSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncSynced;

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'Queued for retry'**
  String get syncPending;

  /// No description provided for @syncAccountConflict.
  ///
  /// In en, this message translates to:
  /// **'Account mismatch'**
  String get syncAccountConflict;

  /// No description provided for @profileReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily reminders'**
  String get profileReminderTitle;

  /// No description provided for @profileReminderEmpty.
  ///
  /// In en, this message translates to:
  /// **'Choose a time that suits you'**
  String get profileReminderEmpty;

  /// No description provided for @profileReminderValue.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder · {time}'**
  String profileReminderValue(String time);

  /// No description provided for @profileLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguageTitle;

  /// No description provided for @profileLanguageSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get profileLanguageSheetTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @profileSoundsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get profileSoundsTitle;

  /// No description provided for @profileSoundsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Soft sounds for checks and finished timers'**
  String get profileSoundsSubtitle;

  /// No description provided for @profilePhotosTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos stay on this device'**
  String get profilePhotosTitle;

  /// No description provided for @profilePhotosSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Local storage controls'**
  String get profilePhotosSubtitle;

  /// No description provided for @profileSyncInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'What syncs when you sign in'**
  String get profileSyncInfoTitle;

  /// No description provided for @profileSyncInfoBody.
  ///
  /// In en, this message translates to:
  /// **'Plan duration and focus, daily and weekly habit completion, streak, and reminder preference sync to your account. Check-in photos, private notes, and appearance observations stay on this device and are never uploaded.'**
  String get profileSyncInfoBody;

  /// No description provided for @profileAbout.
  ///
  /// In en, this message translates to:
  /// **'ABOUT GLOWUP'**
  String get profileAbout;

  /// No description provided for @profileSelfCareTitle.
  ///
  /// In en, this message translates to:
  /// **'A note on self-care'**
  String get profileSelfCareTitle;

  /// No description provided for @profileSelfCareBody.
  ///
  /// In en, this message translates to:
  /// **'GlowUp supports practical grooming, movement, and routine habits. It does not rate your face or define how you should look.'**
  String get profileSelfCareBody;

  /// No description provided for @profileDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Lifestyle and grooming information only. GlowUp is not medical or dermatological advice. For personal health concerns, speak with a qualified professional.'**
  String get profileDisclaimer;

  /// No description provided for @profileFooter.
  ///
  /// In en, this message translates to:
  /// **'GlowUp · small steps, steady care'**
  String get profileFooter;

  /// No description provided for @signOutDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutDialogTitle;

  /// No description provided for @signOutDialogBody.
  ///
  /// In en, this message translates to:
  /// **'You’ll sign out of {email}. Your local photos, notes, and device data will stay on this device.'**
  String signOutDialogBody(String email);

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @signOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out: {error}'**
  String signOutFailed(String error);

  /// No description provided for @privacyDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Local storage'**
  String get privacyDialogTitle;

  /// No description provided for @privacyDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Check-in photos are copied into GlowUp’s private app storage on this device. Habit progress, plan settings, notes, and reminder time are stored locally. Nothing syncs unless an account provider is connected; check-in photos stay local.'**
  String get privacyDialogBody;

  /// No description provided for @privacyDialogOk.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get privacyDialogOk;

  /// No description provided for @accountCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create an email account'**
  String get accountCreateTitle;

  /// No description provided for @accountIntro.
  ///
  /// In en, this message translates to:
  /// **'Guest mode always works. Your plan settings, habit history, streak, and reminder preference can sync to this account. Photos, private notes, and appearance observations stay on this device.'**
  String get accountIntro;

  /// No description provided for @accountEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get accountEmailHint;

  /// No description provided for @accountPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get accountPasswordHint;

  /// No description provided for @accountInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get accountInvalidEmail;

  /// No description provided for @accountShortPassword.
  ///
  /// In en, this message translates to:
  /// **'Use a password with at least 6 characters.'**
  String get accountShortPassword;

  /// No description provided for @accountNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Supabase is not configured. You can keep using GlowUp locally.'**
  String get accountNotConfigured;

  /// No description provided for @accountConfirmEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your email to confirm the new account, then sign in here.'**
  String get accountConfirmEmail;

  /// No description provided for @accountLocalModeNote.
  ///
  /// In en, this message translates to:
  /// **'Account access is unavailable in local mode. Configure SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY to enable it.'**
  String get accountLocalModeNote;

  /// No description provided for @accountPleaseWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait…'**
  String get accountPleaseWait;

  /// No description provided for @accountCreateButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get accountCreateButton;

  /// No description provided for @accountSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignInButton;

  /// No description provided for @accountSwitchToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get accountSwitchToSignIn;

  /// No description provided for @accountSwitchToCreate.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get accountSwitchToCreate;

  /// No description provided for @accountFooter.
  ///
  /// In en, this message translates to:
  /// **'If email confirmation is enabled in Supabase, check your inbox after sign-up. Sign-out never clears this device’s local data.'**
  String get accountFooter;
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
