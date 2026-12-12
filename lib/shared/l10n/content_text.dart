import 'package:glow_up/core/storage/plan_goals.dart';
import 'package:glow_up/core/supabase/supabase_sync_service.dart';
import 'package:glow_up/data/habits.dart';
import 'package:glow_up/l10n/app_localizations.dart';

/// Looks up translated text for content that the app stores by id.
/// Unknown ids fall back to the id itself so nothing crashes.
extension ContentText on AppLocalizations {
  String goalLabel(String goalId) => switch (goalId) {
    PlanGoals.clearSkin => goalClearSkin,
    PlanGoals.reducePuffiness => goalReducePuffiness,
    PlanGoals.betterPosture => goalBetterPosture,
    PlanGoals.hairStyle => goalHairStyle,
    _ => goalId,
  };

  String habitTitle(String habitId) => switch (habitId) {
    'am_water' => habitAmWaterTitle,
    'am_posture' => habitAmPostureTitle,
    'am_skincare' => habitAmSkincareTitle,
    'pm_cleanse' => habitPmCleanseTitle,
    'pm_stretch' => habitPmStretchTitle,
    'pm_prep' => habitPmPrepTitle,
    'wk_reset' => habitWkResetTitle,
    'wk_reflect' => habitWkReflectTitle,
    'wk_style' => habitWkStyleTitle,
    _ => habitId,
  };

  String habitTag(String habitId) => switch (habitId) {
    'am_water' => habitAmWaterTag,
    'am_posture' => habitAmPostureTag,
    'am_skincare' => habitAmSkincareTag,
    'pm_cleanse' => habitPmCleanseTag,
    'pm_stretch' => habitPmStretchTag,
    'pm_prep' => habitPmPrepTag,
    'wk_reset' => habitWkResetTag,
    'wk_reflect' => habitWkReflectTag,
    'wk_style' => habitWkStyleTag,
    _ => habitId,
  };

  String guideCategory(String categoryId) => switch (categoryId) {
    GuideCategories.all => categoryAll,
    GuideCategories.posture => categoryPosture,
    GuideCategories.skin => categorySkin,
    GuideCategories.grooming => categoryGrooming,
    GuideCategories.hair => categoryHair,
    GuideCategories.style => categoryStyle,
    _ => categoryId,
  };

  /// (title, subtitle, steps) for a library guide.
  (String, String, String) guideText(String guideId) => switch (guideId) {
    'posture_reset' => (
      guidePostureResetTitle,
      guidePostureResetSubtitle,
      guidePostureResetSteps,
    ),
    'neck_flow' => (
      guideNeckFlowTitle,
      guideNeckFlowSubtitle,
      guideNeckFlowSteps,
    ),
    'desk_reset' => (
      guideDeskResetTitle,
      guideDeskResetSubtitle,
      guideDeskResetSteps,
    ),
    'balanced_skin_basic' => (
      guideBalancedSkinBasicTitle,
      guideBalancedSkinBasicSubtitle,
      guideBalancedSkinBasicSteps,
    ),
    'balanced_skin_flexible' => (
      guideBalancedSkinFlexibleTitle,
      guideBalancedSkinFlexibleSubtitle,
      guideBalancedSkinFlexibleSteps,
    ),
    'comfort_skin_basic' => (
      guideComfortSkinBasicTitle,
      guideComfortSkinBasicSubtitle,
      guideComfortSkinBasicSteps,
    ),
    'comfort_skin_flexible' => (
      guideComfortSkinFlexibleTitle,
      guideComfortSkinFlexibleSubtitle,
      guideComfortSkinFlexibleSteps,
    ),
    'starter_routine' => (
      guideStarterRoutineTitle,
      guideStarterRoutineSubtitle,
      guideStarterRoutineSteps,
    ),
    'everyday_grooming' => (
      guideEverydayGroomingTitle,
      guideEverydayGroomingSubtitle,
      guideEverydayGroomingSteps,
    ),
    'hair_rhythm' => (
      guideHairRhythmTitle,
      guideHairRhythmSubtitle,
      guideHairRhythmSteps,
    ),
    'low_maintenance_cut' => (
      guideLowMaintenanceCutTitle,
      guideLowMaintenanceCutSubtitle,
      guideLowMaintenanceCutSteps,
    ),
    'facial_hair_brows' => (
      guideFacialHairBrowsTitle,
      guideFacialHairBrowsSubtitle,
      guideFacialHairBrowsSteps,
    ),
    'glasses_frames' => (
      guideGlassesFramesTitle,
      guideGlassesFramesSubtitle,
      guideGlassesFramesSteps,
    ),
    'colors' => (guideColorsTitle, guideColorsSubtitle, guideColorsSteps),
    'personal_style' => (
      guidePersonalStyleTitle,
      guidePersonalStyleSubtitle,
      guidePersonalStyleSteps,
    ),
    _ => (guideId, '', ''),
  };

  String observationTitle(String promptId) => switch (promptId) {
    'face_shape' => obsFaceShapeTitle,
    'symmetry' => obsSymmetryTitle,
    'puffiness' => obsPuffinessTitle,
    'grooming' => obsGroomingTitle,
    'style_fit' => obsStyleTitle,
    _ => promptId,
  };

  /// (observation, next step) for a prompt choice.
  (String, String) observationChoice(
    String promptId,
    String choiceId,
  ) => switch ((promptId, choiceId)) {
    ('face_shape', 'softer') => (obsFaceShapeSofter, obsFaceShapeSofterNext),
    ('face_shape', 'angular') => (obsFaceShapeAngular, obsFaceShapeAngularNext),
    ('face_shape', 'unsure') => (obsFaceShapeUnsure, obsFaceShapeUnsureNext),
    ('symmetry', 'balanced') => (obsSymmetryBalanced, obsSymmetryBalancedNext),
    ('symmetry', 'small_differences') => (
      obsSymmetrySmallDifferences,
      obsSymmetrySmallDifferencesNext,
    ),
    ('symmetry', 'lighting') => (obsSymmetryLighting, obsSymmetryLightingNext),
    ('puffiness', 'rested') => (obsPuffinessRested, obsPuffinessRestedNext),
    ('puffiness', 'tired') => (obsPuffinessTired, obsPuffinessTiredNext),
    ('puffiness', 'no_pattern') => (
      obsPuffinessNoPattern,
      obsPuffinessNoPatternNext,
    ),
    ('grooming', 'feels_right') => (
      obsGroomingFeelsRight,
      obsGroomingFeelsRightNext,
    ),
    ('grooming', 'refresh') => (obsGroomingRefresh, obsGroomingRefreshNext),
    ('grooming', 'unsure') => (obsGroomingUnsure, obsGroomingUnsureNext),
    ('style_fit', 'comfortable') => (
      obsStyleComfortable,
      obsStyleComfortableNext,
    ),
    ('style_fit', 'try_another') => (
      obsStyleTryAnother,
      obsStyleTryAnotherNext,
    ),
    ('style_fit', 'exploring') => (obsStyleExploring, obsStyleExploringNext),
    _ => (choiceId, ''),
  };

  String syncStatusLabel(SyncStatus status) => switch (status) {
    SyncStatus.localOnly => syncLocalOnly,
    SyncStatus.syncing => syncSyncing,
    SyncStatus.synced => syncSynced,
    SyncStatus.pending => syncPending,
    SyncStatus.accountConflict => syncAccountConflict,
  };

  String languageLabel(String value) => switch (value) {
    'en' => languageEnglish,
    'ar' => languageArabic,
    _ => languageSystem,
  };
}
