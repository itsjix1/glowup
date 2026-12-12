// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'package:glow_up/core/theme/app_theme.dart';

/// Habit groups. These are ids, never compared with translated text.
abstract final class HabitGroups {
  static const morning = 'AM';
  static const evening = 'PM';
  static const weekly = 'WEEKLY';
}

/// Habit ids are stored locally and synced to `habit_logs.habit_id`; never
/// rename them. Titles and tags come from the localization files.
const dailyHabits = <Habit>[
  Habit('am_water', Icons.water_drop_outlined, HabitGroups.morning),
  Habit('am_posture', Icons.accessibility_new, HabitGroups.morning),
  Habit('am_skincare', Icons.spa_outlined, HabitGroups.morning),
  Habit('pm_cleanse', Icons.nightlight_outlined, HabitGroups.evening),
  Habit('pm_stretch', Icons.self_improvement, HabitGroups.evening),
  Habit('pm_prep', Icons.check_circle_outline, HabitGroups.evening),
];
const weeklyHabits = <Habit>[
  Habit('wk_reset', Icons.restart_alt, HabitGroups.weekly),
  Habit('wk_reflect', Icons.edit_note, HabitGroups.weekly),
  Habit('wk_style', Icons.checkroom, HabitGroups.weekly),
];

class Habit {
  final String id, group;
  final IconData icon;
  const Habit(this.id, this.icon, this.group);
}

/// Library category ids. Labels come from the localization files.
abstract final class GuideCategories {
  static const all = 'all';
  static const posture = 'posture';
  static const skin = 'skin';
  static const grooming = 'grooming';
  static const hair = 'hair';
  static const style = 'style';

  static const filters = <String>[all, posture, skin, grooming, hair, style];
}

class Guide {
  final String id, category;
  final IconData icon;
  final Color tint;
  final int seconds;
  const Guide(this.id, this.icon, this.category, this.tint, this.seconds);
}

const libraryGuides = <Guide>[
  Guide(
    'posture_reset',
    Icons.accessibility_new,
    GuideCategories.posture,
    AppColors.accent,
    180,
  ),
  Guide(
    'neck_flow',
    Icons.self_improvement,
    GuideCategories.posture,
    AppColors.peach,
    240,
  ),
  Guide(
    'desk_reset',
    Icons.chair_alt_outlined,
    GuideCategories.posture,
    AppColors.accent,
    120,
  ),
  Guide(
    'balanced_skin_basic',
    Icons.spa_outlined,
    GuideCategories.skin,
    AppColors.accent,
    300,
  ),
  Guide(
    'balanced_skin_flexible',
    Icons.spa_outlined,
    GuideCategories.skin,
    AppColors.accent,
    300,
  ),
  Guide(
    'comfort_skin_basic',
    Icons.water_drop_outlined,
    GuideCategories.skin,
    AppColors.peach,
    300,
  ),
  Guide(
    'comfort_skin_flexible',
    Icons.water_drop_outlined,
    GuideCategories.skin,
    AppColors.peach,
    300,
  ),
  Guide(
    'starter_routine',
    Icons.check_circle_outline,
    GuideCategories.skin,
    AppColors.accent,
    240,
  ),
  Guide(
    'everyday_grooming',
    Icons.face_retouching_natural,
    GuideCategories.grooming,
    AppColors.peach,
    300,
  ),
  Guide(
    'hair_rhythm',
    Icons.content_cut,
    GuideCategories.hair,
    AppColors.accent,
    300,
  ),
  Guide(
    'low_maintenance_cut',
    Icons.content_cut,
    GuideCategories.hair,
    AppColors.peach,
    240,
  ),
  Guide(
    'facial_hair_brows',
    Icons.face_retouching_natural,
    GuideCategories.grooming,
    AppColors.accent,
    240,
  ),
  Guide(
    'glasses_frames',
    Icons.remove_red_eye_outlined,
    GuideCategories.style,
    AppColors.peach,
    180,
  ),
  Guide(
    'colors',
    Icons.palette_outlined,
    GuideCategories.style,
    AppColors.accent,
    180,
  ),
  Guide(
    'personal_style',
    Icons.checkroom_outlined,
    GuideCategories.style,
    AppColors.peach,
    240,
  ),
];
