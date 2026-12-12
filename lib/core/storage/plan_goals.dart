/// Stable identifiers for the plan goal.
///
/// The goal is stored locally under its id. Older app versions stored the
/// English label instead, and the Supabase `user_plans.goal` column only
/// accepts those English labels (see the CHECK constraint in
/// `supabase/migrations/202612120001_local_first_sync.sql`). The labels below
/// are therefore frozen storage values, not UI text: never translate or edit
/// them.
abstract final class PlanGoals {
  static const clearSkin = 'clear_skin';
  static const reducePuffiness = 'reduce_puffiness';
  static const betterPosture = 'better_posture';
  static const hairStyle = 'hair_style_consistency';

  static const defaultId = clearSkin;
  static const all = <String>[
    clearSkin,
    reducePuffiness,
    betterPosture,
    hairStyle,
  ];

  static const _legacyValues = <String, String>{
    clearSkin: 'Clearer skin',
    reducePuffiness: 'Reduce morning puffiness',
    betterPosture: 'Better posture',
    hairStyle: 'Hair and style consistency',
  };

  /// Maps any stored or synced goal value (new id, legacy English label, or
  /// something unknown) to a supported id.
  static String normalize(Object? stored) {
    if (stored is! String) return defaultId;
    final value = stored.trim();
    if (_legacyValues.containsKey(value)) return value;
    for (final entry in _legacyValues.entries) {
      if (entry.value == value) return entry.key;
    }
    return defaultId;
  }

  /// The value written to the `user_plans.goal` column.
  static String toCloud(Object? goal) => _legacyValues[normalize(goal)]!;
}
