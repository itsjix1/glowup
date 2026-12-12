import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import 'package:glow_up/app/app_language.dart';
import 'package:glow_up/core/feedback/sound_service.dart';
import 'package:glow_up/core/storage/local_store.dart';
import 'package:glow_up/core/storage/plan_goals.dart';
import 'package:glow_up/core/supabase/supabase_sync_service.dart';
import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/data/habits.dart';
import 'package:glow_up/features/check_in/check_in_page.dart';
import 'package:glow_up/features/library/library_page.dart';
import 'package:glow_up/features/profile/profile_page.dart';
import 'package:glow_up/features/progress/progress_page.dart';
import 'package:glow_up/features/today/today_page.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/shared/motion/motion.dart';

class MainShell extends StatefulWidget {
  final SupabaseSyncService? syncService;
  final LanguageController languageController;
  const MainShell({
    super.key,
    this.syncService,
    required this.languageController,
  });
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final store = LocalStore();
  int tab = 0;
  Set<String> done = {};
  Set<String> weeklyDone = {};
  int duration = 30;
  int streak = 0;
  int journalRefreshToken = 0;
  String goal = PlanGoals.defaultId;

  /// Tabs opened so far. A tab is built the first time it is opened, so its
  /// entrance animation plays then; afterwards it keeps its state.
  final visited = <int>{0};

  /// Changes when all daily habits get completed; see [TodayPage].
  int celebrationToken = 0;

  /// Day key of the last celebration, so it happens at most once a day.
  String? celebratedDay;

  @override
  void initState() {
    super.initState();
    Future.wait([
      store.loadChecks(),
      store.loadWeeklyChecks(),
      store.loadDuration(),
      store.loadGoal(),
      store.loadStreak(),
    ]).then((values) {
      if (mounted) {
        setState(() {
          done = values[0] as Set<String>;
          weeklyDone = values[1] as Set<String>;
          duration = values[2] as int;
          goal = values[3] as String;
          streak = values[4] as int;
        });
      }
    });
  }

  void toggle(String id) {
    final checking = !done.contains(id);
    setState(() => checking ? done.add(id) : done.remove(id));
    final allDone = checking && dailyHabits.every((h) => done.contains(h.id));
    if (allDone) {
      AppFeedback.success();
      final today = store.dayKey();
      if (celebratedDay != today) {
        celebratedDay = today;
        setState(() => celebrationToken++);
      }
    } else {
      AppFeedback.toggle(on: checking);
    }
    store
        .saveChecks(done)
        .then((_) {
          widget.syncService?.requestSync();
          return store.loadStreak();
        })
        .then((value) {
          if (mounted) setState(() => streak = value);
        });
  }

  void toggleWeekly(String id) {
    AppFeedback.toggle(on: !weeklyDone.contains(id));
    setState(
      () =>
          weeklyDone.contains(id) ? weeklyDone.remove(id) : weeklyDone.add(id),
    );
    store
        .saveWeeklyChecks(weeklyDone)
        .then((_) => widget.syncService?.requestSync());
  }

  void changeDuration(int value) {
    if (value != duration) AppFeedback.selection();
    setState(() => duration = value);
    store.saveDuration(value).then((_) => widget.syncService?.requestSync());
  }

  void changeGoal(String value) {
    if (value != goal) AppFeedback.selection();
    setState(() => goal = value);
    store.saveGoal(value).then((_) => widget.syncService?.requestSync());
  }

  void handleCheckInSaved() => setState(() => journalRefreshToken++);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      TodayPage(
        done: done,
        weeklyDone: weeklyDone,
        onToggle: toggle,
        onToggleWeekly: toggleWeekly,
        duration: duration,
        goal: goal,
        streak: streak,
        onDurationChanged: changeDuration,
        onGoalChanged: changeGoal,
        celebrationToken: celebrationToken,
      ),
      CheckInPage(store: store, onSaved: handleCheckInSaved),
      const LibraryPage(),
      ProgressPage(store: store, refreshToken: journalRefreshToken),
      ProfilePage(
        store: store,
        syncService: widget.syncService,
        languageController: widget.languageController,
      ),
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: tab,
          children: [
            for (var i = 0; i < pages.length; i++)
              visited.contains(i)
                  ? _TabPage(active: i == tab, child: pages[i])
                  : const SizedBox.shrink(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          AppSpace.md,
          0,
          AppSpace.md,
          AppSpace.sm,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.line),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: (i) => setState(() {
                tab = i;
                visited.add(i);
              }),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.today_outlined),
                  selectedIcon: const Icon(Icons.today),
                  label: l10n.navToday,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.camera_alt_outlined),
                  selectedIcon: const Icon(Icons.camera_alt),
                  label: l10n.navCheckIn,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.grid_view_rounded),
                  selectedIcon: const Icon(Icons.grid_view),
                  label: l10n.navLibrary,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.show_chart_rounded),
                  selectedIcon: const Icon(Icons.show_chart),
                  label: l10n.navProgress,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline_rounded),
                  selectedIcon: const Icon(Icons.person),
                  label: l10n.navProfile,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Fades and slides a tab in each time it becomes the selected tab. The page
/// stays in the tree, so its state is kept.
class _TabPage extends StatelessWidget {
  final bool active;
  final Widget child;
  const _TabPage({required this.active, required this.child});

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    final duration = reduced ? const Duration(milliseconds: 1) : Motion.medium;
    return child
        .animate(target: active ? 1 : 0)
        .fade(
          begin: reduced ? 1 : 0,
          end: 1,
          duration: duration,
          curve: Motion.curve,
        )
        .moveY(
          begin: reduced ? 0 : 10,
          end: 0,
          duration: duration,
          curve: Motion.curve,
        );
  }
}
