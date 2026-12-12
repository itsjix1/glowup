import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../storage/local_store.dart';
import '../storage/plan_goals.dart';

enum SyncStatus { localOnly, syncing, synced, pending, accountConflict }

class SupabaseSyncService {
  static const authRedirectUrl = 'io.supabase.glowup://login-callback/';
  final LocalStore store;
  final SupabaseClient client;
  final Connectivity connectivity;

  SupabaseSyncService({
    required this.store,
    required this.client,
    Connectivity? connectivity,
  }) : connectivity = connectivity ?? Connectivity();

  final ValueNotifier<String?> signedInEmail = ValueNotifier(null);
  final ValueNotifier<SyncStatus> status = ValueNotifier(SyncStatus.localOnly);
  StreamSubscription<AuthState>? _authSubscription;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  Timer? _retryTimer;
  bool _syncing = false;
  bool _syncAgain = false;
  bool _disposed = false;

  String? get userId => client.auth.currentUser?.id;
  bool get isSignedIn => userId != null;

  void start() {
    signedInEmail.value = client.auth.currentUser?.email;
    _authSubscription = client.auth.onAuthStateChange.listen((state) {
      signedInEmail.value = state.session?.user.email;
      if (state.session != null) {
        unawaited(syncNow(force: true));
      } else {
        status.value = SyncStatus.localOnly;
      }
    });

    _connectivitySubscription = connectivity.onConnectivityChanged.listen(
      (results) {
        if (!results.contains(ConnectivityResult.none)) {
          unawaited(syncNow());
        }
      },
      onError: (Object error) =>
          debugPrint('Connectivity monitoring is unavailable: $error'),
    );

    _retryTimer = Timer.periodic(const Duration(minutes: 2), (_) {
      unawaited(syncNow());
    });

    if (client.auth.currentUser != null) {
      unawaited(syncNow(force: true));
    }
  }

  Future<AuthResponse> signUp(String email, String password) =>
      client.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: authRedirectUrl,
      );

  Future<AuthResponse> signIn(String email, String password) =>
      client.auth.signInWithPassword(email: email, password: password);

  Future<void> signOut() async {
    await client.auth.signOut();
    signedInEmail.value = null;
    status.value = SyncStatus.localOnly;
  }

  /// Called without awaiting from local UI writes. LocalStore has already
  /// persisted the data and its pending marker before any network work begins.
  void requestSync() => unawaited(syncNow());

  Future<void> syncNow({bool force = false}) async {
    if (_disposed || client.auth.currentUser == null) {
      status.value = SyncStatus.localOnly;
      return;
    }
    if (_syncing) {
      _syncAgain = true;
      return;
    }
    if (!force && !(await store.syncPending)) return;

    _syncing = true;
    status.value = SyncStatus.syncing;
    try {
      final startingRevision = await store.syncRevision;
      final user = client.auth.currentUser!;
      final owner = await store.syncOwnerUserId;
      if (owner != null && owner != user.id) {
        status.value = SyncStatus.accountConflict;
        return;
      }

      final localPlan = await store.buildPlanSyncRow(user.id);
      final remotePlan = await client
          .from('user_plans')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();
      final remoteLogs = await client
          .from('habit_logs')
          .select()
          .eq('user_id', user.id);
      final localLogs = await store.buildHabitSyncRows(user.id);

      final mergedPlan = _mergePlan(localPlan, remotePlan);
      final mergedLogs = _mergeLogs(
        localLogs,
        (remoteLogs as List).cast<Map<String, dynamic>>(),
      );
      mergedPlan['streak_days'] = _streakFromLogs(mergedLogs);
      // Accept both legacy English labels and goal ids from either side, and
      // always write the value the user_plans CHECK constraint allows.
      mergedPlan['goal'] = PlanGoals.toCloud(mergedPlan['goal']);
      mergedPlan['updated_at'] = DateTime.now().toUtc().toIso8601String();

      await client.from('user_plans').upsert(mergedPlan, onConflict: 'user_id');
      for (var start = 0; start < mergedLogs.length; start += 400) {
        final end = (start + 400 < mergedLogs.length)
            ? start + 400
            : mergedLogs.length;
        await client
            .from('habit_logs')
            .upsert(
              mergedLogs.sublist(start, end),
              onConflict: 'user_id,period_type,period_start,habit_id',
            );
      }

      if (await store.syncRevision != startingRevision) {
        await store.setSyncPending(true);
        _syncAgain = true;
        status.value = SyncStatus.pending;
        return;
      }
      await store.applyMergedCloudState(mergedPlan, mergedLogs);
      if (await store.syncRevision != startingRevision) {
        await store.setSyncPending(true);
        _syncAgain = true;
        status.value = SyncStatus.pending;
        return;
      }
      await store.setSyncOwnerUserId(user.id);
      await store.setSyncPending(false);
      status.value = SyncStatus.synced;
    } catch (error, stackTrace) {
      // Keep the queue marker set; the reconnect listener and retry timer will
      // retry this after network access returns. Guest app flows never wait.
      await store.setSyncPending(true);
      status.value = SyncStatus.pending;
      debugPrint('GlowUp cloud sync is queued for retry: $error');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _syncing = false;
      if (_syncAgain && !_disposed) {
        _syncAgain = false;
        unawaited(syncNow());
      }
    }
  }

  int _streakFromLogs(List<Map<String, dynamic>> rows) {
    final daysWithHabits = <String>{
      for (final row in rows)
        if (row['period_type'] == 'daily' && row['completed'] == true)
          row['period_start'] as String,
    };
    final today = DateTime.now();
    var cursor = today;
    if (!daysWithHabits.contains(_dateKey(today))) {
      cursor = today.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (daysWithHabits.contains(_dateKey(cursor)) && count < 3650) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  String _dateKey(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Map<String, dynamic> _mergePlan(
    Map<String, dynamic> local,
    Map<String, dynamic>? remote,
  ) {
    if (remote == null) return local;
    final localTime =
        DateTime.tryParse(local['updated_at'] as String) ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    final remoteTime =
        DateTime.tryParse(remote['updated_at'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
    return localTime.isAfter(remoteTime) ? local : remote;
  }

  List<Map<String, dynamic>> _mergeLogs(
    List<Map<String, dynamic>> local,
    List<Map<String, dynamic>> remote,
  ) {
    final merged = <String, Map<String, dynamic>>{};
    String key(Map<String, dynamic> row) =>
        '${row['period_type']}|${row['period_start']}|${row['habit_id']}';
    for (final row in remote) {
      merged[key(row)] = row;
    }
    for (final row in local) {
      final id = key(row);
      final existing = merged[id];
      if (existing == null) {
        merged[id] = row;
        continue;
      }
      final localTime =
          DateTime.tryParse(row['updated_at'] as String) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      final remoteTime =
          DateTime.tryParse(existing['updated_at'] as String) ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      if (localTime.isAfter(remoteTime)) {
        merged[id] = row;
      } else if (localTime.isAtSameMomentAs(remoteTime)) {
        // On an exact timestamp tie, keep a guest completion instead of
        // accidentally dropping it during the first account merge.
        merged[id] = {
          ...existing,
          'completed':
              existing['completed'] == true || row['completed'] == true,
        };
      }
    }
    final rows = merged.values.toList();
    rows.sort((a, b) {
      final period = (a['period_start'] as String).compareTo(
        b['period_start'] as String,
      );
      if (period != 0) return period;
      return (a['habit_id'] as String).compareTo(b['habit_id'] as String);
    });
    return rows;
  }

  Future<void> dispose() async {
    _disposed = true;
    _retryTimer?.cancel();
    await _authSubscription?.cancel();
    await _connectivitySubscription?.cancel();
    signedInEmail.dispose();
    status.dispose();
  }
}
