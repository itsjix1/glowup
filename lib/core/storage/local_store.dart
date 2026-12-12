import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'plan_goals.dart';

class CheckInEntry {
  final String id;
  final DateTime createdAt;
  final String? frontPath;
  final String? sidePath;
  final String note;
  final Map<String, String> observations;

  const CheckInEntry({
    required this.id,
    required this.createdAt,
    required this.frontPath,
    required this.sidePath,
    required this.note,
    this.observations = const {},
  });

  Map<String, Object?> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'frontPath': frontPath,
    'sidePath': sidePath,
    'note': note,
    'observations': observations,
  };

  factory CheckInEntry.fromJson(Map<String, dynamic> json) => CheckInEntry(
    id: json['id'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    frontPath: json['frontPath'] as String?,
    sidePath: json['sidePath'] as String?,
    note: json['note'] as String? ?? '',
    observations: (json['observations'] as Map<String, dynamic>? ?? const {})
        .map((key, value) => MapEntry(key, value.toString())),
  );
}

class LocalStore {
  static const _checksKey = 'completed_habits_by_day';
  static const _weeklyChecksKey = 'completed_weekly_habits';
  static const _durationKey = 'plan_duration_days';
  static const _goalKey = 'plan_goal';
  static const _streakKey = 'plan_streak_days';
  static const _entriesKey = 'checkin_entries';
  static const _emailKey = 'account_email';
  static const _reminderKey = 'reminder_time';
  static const _planUpdatedKey = 'plan_updated_at';
  static const _dailyUpdatedKey = 'daily_period_updated_at';
  static const _weeklyUpdatedKey = 'weekly_period_updated_at';
  static const _syncPendingKey = 'sync_pending';
  static const _syncRevisionKey = 'sync_revision';
  static const _syncOwnerKey = 'sync_owner_user_id';
  static const _languageKey = 'app_language';
  static const _soundsKey = 'sounds_enabled';
  static const _lastCelebrationKey = 'last_celebration_date';

  /// Values accepted by [saveLanguage]; anything else loads as 'system'.
  static const languageValues = <String>{'system', 'en', 'ar'};

  static const _dailyHabitIds = <String>{
    'am_water',
    'am_posture',
    'am_skincare',
    'pm_cleanse',
    'pm_stretch',
    'pm_prep',
  };
  static const _weeklyHabitIds = <String>{'wk_reset', 'wk_reflect', 'wk_style'};

  String dayKey([DateTime? date]) {
    final d = date ?? DateTime.now();
    final month = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$month-$day';
  }

  String weekKey([DateTime? date]) {
    final d = date ?? DateTime.now();
    final monday = DateTime(
      d.year,
      d.month,
      d.day,
    ).subtract(Duration(days: d.weekday - 1));
    return dayKey(monday);
  }

  Future<Map<String, Set<String>>> loadAllChecks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_checksKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(key, (value as List).cast<String>().toSet()),
      );
    } catch (_) {
      return {};
    }
  }

  Future<Set<String>> loadChecks([DateTime? date]) async =>
      (await loadAllChecks())[dayKey(date)] ?? <String>{};

  Future<Map<String, Set<String>>> loadAllWeeklyChecks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_weeklyChecksKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (key, value) => MapEntry(key, (value as List).cast<String>().toSet()),
      );
    } catch (_) {
      return {};
    }
  }

  Future<Set<String>> loadWeeklyChecks([DateTime? date]) async =>
      (await loadAllWeeklyChecks())[weekKey(date)] ?? <String>{};

  Future<void> saveWeeklyChecks(Set<String> checks, [DateTime? date]) async {
    final all = await loadAllWeeklyChecks();
    all[weekKey(date)] = checks;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _weeklyChecksKey,
      jsonEncode(all.map((key, value) => MapEntry(key, value.toList()))),
    );
    await _touchPeriod(prefs, _weeklyUpdatedKey, weekKey(date));
    await _markPending(prefs);
  }

  Future<void> saveChecks(Set<String> checks, [DateTime? date]) async {
    final all = await loadAllChecks();
    all[dayKey(date)] = checks;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _checksKey,
      jsonEncode(all.map((k, v) => MapEntry(k, v.toList()))),
    );
    await _touchPeriod(prefs, _dailyUpdatedKey, dayKey(date));
    await _touchPlan(prefs);
    await _markPending(prefs);
    await _updateStreak(prefs, all);
  }

  Future<void> _updateStreak(
    SharedPreferences prefs,
    Map<String, Set<String>> all,
  ) async {
    final today = DateTime.now();
    final todayKey = dayKey(today);
    final yesterdayKey = dayKey(today.subtract(const Duration(days: 1)));
    var cursor = todayKey;
    if ((all[todayKey] ?? {}).isEmpty) cursor = yesterdayKey;
    var count = 0;
    var date = DateTime.tryParse(cursor);
    while (date != null &&
        (all[dayKey(date)] ?? {}).isNotEmpty &&
        count < 3650) {
      count++;
      date = date.subtract(const Duration(days: 1));
    }
    await prefs.setInt(_streakKey, count);
  }

  Future<int> loadStreak() async =>
      (await SharedPreferences.getInstance()).getInt(_streakKey) ?? 0;

  Future<int> loadDuration() async =>
      (await SharedPreferences.getInstance()).getInt(_durationKey) ?? 30;

  Future<void> saveDuration(int days) async {
    assert(days == 30 || days == 60 || days == 90);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_durationKey, days);
    await _markPlanChanged(prefs);
  }

  /// Returns the goal id (see [PlanGoals]). Values saved by older versions as
  /// English labels are mapped to their id.
  Future<String> loadGoal() async => PlanGoals.normalize(
    (await SharedPreferences.getInstance()).getString(_goalKey),
  );

  Future<void> saveGoal(String goalId) async => _saveGoalAndMark(goalId);

  Future<void> _saveGoalAndMark(String goalId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_goalKey, PlanGoals.normalize(goalId));
    await _markPlanChanged(prefs);
  }

  /// Interface language preference: 'system', 'en' or 'ar'. Local only.
  Future<String> loadLanguage() async {
    final value = (await SharedPreferences.getInstance()).getString(
      _languageKey,
    );
    return languageValues.contains(value) ? value! : 'system';
  }

  Future<void> saveLanguage(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _languageKey,
      languageValues.contains(value) ? value : 'system',
    );
  }

  /// Interface sounds on or off. On by default. Local only.
  Future<bool> loadSoundsEnabled() async =>
      (await SharedPreferences.getInstance()).getBool(_soundsKey) ?? true;

  Future<void> saveSoundsEnabled(bool value) async =>
      (await SharedPreferences.getInstance()).setBool(_soundsKey, value);

  /// Returns true only the first time it is called on a calendar day (the
  /// day of [now], today by default) and records that day, so the "all daily
  /// habits done" celebration happens once a day, also across restarts.
  /// Local only.
  Future<bool> claimDailyCelebration([DateTime? now]) async {
    final prefs = await SharedPreferences.getInstance();
    final day = dayKey(now);
    if (prefs.getString(_lastCelebrationKey) == day) return false;
    await prefs.setString(_lastCelebrationKey, day);
    return true;
  }

  Future<List<CheckInEntry>> loadEntries() async {
    final raw = (await SharedPreferences.getInstance()).getString(_entriesKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((value) => CheckInEntry.fromJson(value as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (_) {
      return [];
    }
  }

  Future<void> saveEntry(CheckInEntry entry) async {
    final entries = await loadEntries();
    entries.insert(0, entry);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _entriesKey,
      jsonEncode(entries.map((e) => e.toJson()).toList()),
    );
  }

  Future<String?> loadEmail() async =>
      (await SharedPreferences.getInstance()).getString(_emailKey);

  Future<void> saveEmail(String email) async =>
      (await SharedPreferences.getInstance()).setString(_emailKey, email);

  Future<String?> loadReminder() async =>
      (await SharedPreferences.getInstance()).getString(_reminderKey);

  Future<void> saveReminder(String time) async => _saveReminderAndMark(time);

  Future<void> _saveReminderAndMark(String time) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_reminderKey, time);
    await _markPlanChanged(prefs);
  }

  Future<void> _markPlanChanged(SharedPreferences prefs) async {
    await _touchPlan(prefs);
    await _markPending(prefs);
  }

  Future<void> _markPending(SharedPreferences prefs) async {
    await prefs.setInt(
      _syncRevisionKey,
      (prefs.getInt(_syncRevisionKey) ?? 0) + 1,
    );
    await prefs.setBool(_syncPendingKey, true);
  }

  Future<void> _touchPlan(SharedPreferences prefs) async {
    await prefs.setString(
      _planUpdatedKey,
      DateTime.now().toUtc().toIso8601String(),
    );
  }

  Future<void> _touchPeriod(
    SharedPreferences prefs,
    String prefKey,
    String period,
  ) async {
    final values = _decodeTimestampMap(prefs.getString(prefKey));
    values[period] = DateTime.now().toUtc().toIso8601String();
    await prefs.setString(prefKey, jsonEncode(values));
  }

  Map<String, String> _decodeTimestampMap(String? raw) {
    if (raw == null) return {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, value.toString()),
      );
    } catch (_) {
      return {};
    }
  }

  Future<Map<String, dynamic>> buildPlanSyncRow(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'user_id': userId,
      'duration_days': prefs.getInt(_durationKey) ?? 30,
      // The cloud column keeps the legacy English value; see PlanGoals.
      'goal': PlanGoals.toCloud(await loadGoal()),
      'streak_days': prefs.getInt(_streakKey) ?? 0,
      'reminder_time': prefs.getString(_reminderKey),
      'updated_at':
          prefs.getString(_planUpdatedKey) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true).toIso8601String(),
    };
  }

  Future<List<Map<String, dynamic>>> buildHabitSyncRows(String userId) async {
    final prefs = await SharedPreferences.getInstance();
    final daily = await loadAllChecks();
    final weekly = await loadAllWeeklyChecks();
    final dailyTimes = _decodeTimestampMap(prefs.getString(_dailyUpdatedKey));
    final weeklyTimes = _decodeTimestampMap(prefs.getString(_weeklyUpdatedKey));
    final rows = <Map<String, dynamic>>[];

    for (final entry in daily.entries) {
      final updatedAt =
          dailyTimes[entry.key] ??
          (entry.value.isEmpty
              ? DateTime.fromMillisecondsSinceEpoch(
                  0,
                  isUtc: true,
                ).toIso8601String()
              : DateTime.now().toUtc().toIso8601String());
      for (final habitId in _dailyHabitIds) {
        rows.add(
          _habitSyncRow(
            userId,
            'daily',
            entry.key,
            habitId,
            entry.value.contains(habitId),
            updatedAt,
          ),
        );
      }
    }
    for (final entry in weekly.entries) {
      final updatedAt =
          weeklyTimes[entry.key] ??
          (entry.value.isEmpty
              ? DateTime.fromMillisecondsSinceEpoch(
                  0,
                  isUtc: true,
                ).toIso8601String()
              : DateTime.now().toUtc().toIso8601String());
      for (final habitId in _weeklyHabitIds) {
        rows.add(
          _habitSyncRow(
            userId,
            'weekly',
            entry.key,
            habitId,
            entry.value.contains(habitId),
            updatedAt,
          ),
        );
      }
    }
    return rows;
  }

  Map<String, dynamic> _habitSyncRow(
    String userId,
    String periodType,
    String periodStart,
    String habitId,
    bool completed,
    String updatedAt,
  ) => {
    'user_id': userId,
    'period_type': periodType,
    'period_start': periodStart,
    'habit_id': habitId,
    'completed': completed,
    'updated_at': updatedAt,
  };

  Future<void> applyMergedCloudState(
    Map<String, dynamic> plan,
    List<Map<String, dynamic>> rows,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_durationKey, plan['duration_days'] as int);
    await prefs.setString(_goalKey, PlanGoals.normalize(plan['goal']));
    await prefs.setInt(_streakKey, plan['streak_days'] as int? ?? 0);
    final reminder = plan['reminder_time'] as String?;
    if (reminder == null) {
      await prefs.remove(_reminderKey);
    } else {
      await prefs.setString(_reminderKey, reminder);
    }
    await prefs.setString(_planUpdatedKey, plan['updated_at'] as String);

    final daily = <String, Set<String>>{};
    final weekly = <String, Set<String>>{};
    final dailyTimes = <String, DateTime>{};
    final weeklyTimes = <String, DateTime>{};
    for (final row in rows) {
      final periodType = row['period_type'] as String;
      final periodStart = row['period_start'].toString();
      final habitId = row['habit_id'] as String;
      final updatedAt = DateTime.parse(row['updated_at'] as String);
      final completed = row['completed'] as bool;
      final map = periodType == 'daily' ? daily : weekly;
      final times = periodType == 'daily' ? dailyTimes : weeklyTimes;
      map.putIfAbsent(periodStart, () => <String>{});
      if (completed) map[periodStart]!.add(habitId);
      final oldTime = times[periodStart];
      if (oldTime == null || updatedAt.isAfter(oldTime)) {
        times[periodStart] = updatedAt;
      }
    }

    await prefs.setString(
      _checksKey,
      jsonEncode(daily.map((key, value) => MapEntry(key, value.toList()))),
    );
    await prefs.setString(
      _weeklyChecksKey,
      jsonEncode(weekly.map((key, value) => MapEntry(key, value.toList()))),
    );
    await prefs.setString(
      _dailyUpdatedKey,
      jsonEncode(
        dailyTimes.map(
          (key, value) => MapEntry(key, value.toUtc().toIso8601String()),
        ),
      ),
    );
    await prefs.setString(
      _weeklyUpdatedKey,
      jsonEncode(
        weeklyTimes.map(
          (key, value) => MapEntry(key, value.toUtc().toIso8601String()),
        ),
      ),
    );
    await _updateStreak(prefs, daily);
  }

  Future<bool> get syncPending async =>
      (await SharedPreferences.getInstance()).getBool(_syncPendingKey) ?? false;

  Future<int> get syncRevision async =>
      (await SharedPreferences.getInstance()).getInt(_syncRevisionKey) ?? 0;

  Future<void> setSyncPending(bool value) async {
    await (await SharedPreferences.getInstance()).setBool(
      _syncPendingKey,
      value,
    );
  }

  Future<String?> get syncOwnerUserId async =>
      (await SharedPreferences.getInstance()).getString(_syncOwnerKey);

  Future<void> setSyncOwnerUserId(String userId) async {
    await (await SharedPreferences.getInstance()).setString(
      _syncOwnerKey,
      userId,
    );
  }
}
