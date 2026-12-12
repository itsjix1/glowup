import 'package:material_ui/material_ui.dart';

import 'package:glow_up/core/storage/plan_goals.dart';
import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/data/habits.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/shared/l10n/content_text.dart';
import 'package:glow_up/shared/motion/motion.dart';
import 'package:glow_up/shared/utils/date_labels.dart';
import 'package:glow_up/shared/utils/locale_text.dart';
import 'package:glow_up/shared/widgets/app_card.dart';
import 'package:glow_up/shared/widgets/choice_pill.dart';
import 'package:glow_up/shared/widgets/pill.dart';
import 'package:glow_up/shared/widgets/section_title.dart';
import 'package:glow_up/shared/widgets/top_line.dart';

class TodayPage extends StatelessWidget {
  final Set<String> done;
  final Set<String> weeklyDone;
  final ValueChanged<String> onToggle;
  final ValueChanged<String> onToggleWeekly;
  final int duration, streak;

  /// Goal id, see [PlanGoals].
  final String goal;
  final ValueChanged<int> onDurationChanged;
  final ValueChanged<String> onGoalChanged;

  /// Grows each time all daily habits are completed; the progress card
  /// celebrates when it changes.
  final int celebrationToken;
  const TodayPage({
    super.key,
    required this.done,
    required this.weeklyDone,
    required this.onToggle,
    required this.onToggleWeekly,
    required this.duration,
    required this.goal,
    required this.streak,
    required this.onDurationChanged,
    required this.onGoalChanged,
    this.celebrationToken = 0,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final completedDaily = dailyHabits.where((h) => done.contains(h.id)).length;
    final dateLabel = latinUpperCase(
      context,
      fullDayLabel(DateTime.now(), locale),
    );

    Widget habitList(
      Iterable<Habit> habits,
      Set<String> checked,
      ValueChanged<String> toggle,
    ) => Column(
      children: [
        for (final h in habits)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.xs),
            child: _HabitTile(
              habit: h,
              checked: checked.contains(h.id),
              onTap: () => toggle(h.id),
            ),
          ),
      ],
    );

    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.page,
        AppSpace.page,
        AppSpace.page,
        AppSpace.pageBottom,
      ),
      children: staggered(context, [
        TopLine(label: dateLabel, icon: Icons.wb_sunny_outlined),
        const SizedBox(height: AppSpace.page),
        Text(l10n.todayHeadline, style: textTheme.headlineMedium),
        const SizedBox(height: AppSpace.xs),
        Text(
          l10n.todaySubtitle,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpace.lg),
        _CelebrationGlow(
          trigger: celebrationToken,
          child: _RhythmCard(
            completed: completedDaily,
            total: dailyHabits.length,
            streak: streak,
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        SectionTitle(l10n.todayYourPlan),
        const SizedBox(height: AppSpace.sm),
        // Three equal slots on one row at any width and text size.
        Row(
          children: [
            for (final days in [30, 60, 90]) ...[
              if (days != 30) const SizedBox(width: AppSpace.xs),
              Expanded(
                child: ChoicePill(
                  label: l10n.planDurationDays(days),
                  selected: duration == days,
                  expand: true,
                  onSelected: () => onDurationChanged(days),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        _GoalPicker(goal: goal, onChanged: onGoalChanged),
        const SizedBox(height: AppSpace.xs),
        Text(
          l10n.planSummary(duration, l10n.goalLabel(goal)),
          style: textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpace.lg),
        Row(
          children: [
            Expanded(
              child: Text(l10n.todayPlanTitle, style: textTheme.titleLarge),
            ),
            const SizedBox(width: AppSpace.xs),
            Pill(text: l10n.countOfTotal(completedDaily, dailyHabits.length)),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        SectionTitle(l10n.todayMorning),
        const SizedBox(height: AppSpace.xs),
        habitList(
          dailyHabits.where((h) => h.group == HabitGroups.morning),
          done,
          onToggle,
        ),
        const SizedBox(height: AppSpace.sm),
        SectionTitle(l10n.todayEvening),
        const SizedBox(height: AppSpace.xs),
        habitList(
          dailyHabits.where((h) => h.group == HabitGroups.evening),
          done,
          onToggle,
        ),
        const SizedBox(height: AppSpace.sm),
        Row(
          children: [
            Expanded(child: SectionTitle(l10n.todayWeeklyHabits)),
            const SizedBox(width: AppSpace.xs),
            Pill(
              text: l10n.countOfTotal(weeklyDone.length, weeklyHabits.length),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.xs),
        habitList(weeklyHabits, weeklyDone, onToggleWeekly),
        const SizedBox(height: AppSpace.md),
        SectionTitle(l10n.todayQuickReset),
        const SizedBox(height: AppSpace.sm),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _QuickCard(
                  icon: Icons.accessibility_new,
                  label: l10n.quickPostureLabel,
                  sub: done.contains('am_posture')
                      ? l10n.quickPostureDone
                      : l10n.quickPostureTodo,
                  tone: CardTone.mint,
                  onTap: () => onToggle('am_posture'),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: _QuickCard(
                  icon: Icons.water_drop_outlined,
                  label: l10n.quickHydrationLabel,
                  sub: done.contains('am_water')
                      ? l10n.quickHydrationDone
                      : l10n.quickHydrationTodo,
                  tone: CardTone.peach,
                  onTap: () => onToggle('am_water'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        Text(
          l10n.todayFooter,
          style: textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ]),
    );
  }
}

class _RhythmCard extends StatelessWidget {
  final int completed, total, streak;
  const _RhythmCard({
    required this.completed,
    required this.total,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const tone = CardTone.lavender;
    final target = total == 0 ? 0.0 : completed / total;
    final duration = Motion.of(context, Motion.slow);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: target),
      duration: duration,
      curve: Motion.curve,
      builder: (context, progress, _) => AppCard(
        tone: tone,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionTitle(l10n.todayRhythmLabel),
                      const SizedBox(height: AppSpace.xs),
                      Text(
                        l10n.todayHabitsDone(completed, total),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: tone.foreground,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                SizedBox(
                  width: 60,
                  height: 60,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 6,
                        strokeCap: StrokeCap.round,
                        backgroundColor: AppColors.white,
                        color: AppColors.accentDeep,
                      ),
                      Center(
                        child: Text(
                          l10n.percentValue((progress * 100).round()),
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onPastel,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.white,
                color: AppColors.accentDeep,
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                const Icon(
                  Icons.local_fire_department,
                  color: AppColors.accentDeep,
                  size: 20,
                ),
                const SizedBox(width: AppSpace.xs),
                Expanded(
                  child: TweenAnimationBuilder<int>(
                    tween: IntTween(end: streak),
                    duration: duration,
                    curve: Motion.curve,
                    builder: (context, shownStreak, _) => Text(
                      l10n.todayStreak(shownStreak),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.xs),
                Expanded(
                  child: Text(
                    l10n.todayKeepPace,
                    textAlign: TextAlign.end,
                    style: TextStyle(color: tone.foregroundMuted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Brief glow and sparkles around the progress card, shown each time
/// [trigger] changes. Skipped when motion is reduced.
class _CelebrationGlow extends StatefulWidget {
  final int trigger;
  final Widget child;
  const _CelebrationGlow({required this.trigger, required this.child});

  @override
  State<_CelebrationGlow> createState() => _CelebrationGlowState();
}

class _CelebrationGlowState extends State<_CelebrationGlow>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  );

  /// Rises over about 300 ms, holds briefly, then fades over about 300 ms.
  late final glow = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: Motion.curve)),
      weight: 43,
    ),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 14),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 0.0,
      ).chain(CurveTween(curve: Curves.easeIn)),
      weight: 43,
    ),
  ]).animate(controller);

  @override
  void didUpdateWidget(covariant _CelebrationGlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger && !Motion.reduced(context)) {
      controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget _sparkle(double v, double size) => IgnorePointer(
    child: Opacity(
      opacity: v,
      child: Transform.scale(
        scale: .6 + .4 * v,
        child: Icon(Icons.auto_awesome, size: size, color: AppColors.accent),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: glow,
    child: widget.child,
    // The card always stays the first child, so its state is kept.
    builder: (context, child) {
      final v = glow.value;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.card),
              boxShadow: [
                if (v > 0)
                  BoxShadow(
                    color: AppColors.lavender.withValues(alpha: .45 * v),
                    blurRadius: 32 * v,
                    spreadRadius: 2 * v,
                  ),
              ],
            ),
            child: child,
          ),
          if (v > 0) ...[
            PositionedDirectional(top: -10, end: -6, child: _sparkle(v, 24)),
            PositionedDirectional(
              bottom: -8,
              start: -4,
              child: _sparkle(v, 16),
            ),
          ],
        ],
      );
    },
  );
}

class _GoalPicker extends StatelessWidget {
  final String goal;
  final ValueChanged<String> onChanged;
  const _GoalPicker({required this.goal, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.input),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: goal,
          isExpanded: true,
          icon: const Icon(Icons.expand_more, color: AppColors.accent),
          dropdownColor: AppColors.raised,
          borderRadius: BorderRadius.circular(AppRadius.input),
          items: PlanGoals.all
              .map(
                (id) => DropdownMenuItem(
                  value: id,
                  child: Text(
                    l10n.goalLabel(id),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, color: AppColors.text),
                  ),
                ),
              )
              .toList(),
          onChanged: (g) {
            if (g != null) onChanged(g);
          },
        ),
      ),
    );
  }
}

class _HabitTile extends StatelessWidget {
  final Habit habit;
  final bool checked;
  final VoidCallback onTap;
  const _HabitTile({
    required this.habit,
    required this.checked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      checked: checked,
      child: AppCard(
        radius: AppRadius.tile,
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpace.sm,
          AppSpace.sm,
          AppSpace.md,
          AppSpace.sm,
        ),
        onTap: onTap,
        child: Row(
          children: [
            IconBadge(icon: habit.icon, size: 42, highlighted: checked),
            const SizedBox(width: AppSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AnimatedDefaultTextStyle(
                    duration: Motion.of(context, Motion.medium),
                    curve: Motion.curve,
                    style: DefaultTextStyle.of(context).style.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      decoration: checked
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationColor: AppColors.muted,
                      color: checked ? AppColors.muted : AppColors.text,
                    ),
                    child: Text(l10n.habitTitle(habit.id)),
                  ),
                  const SizedBox(height: AppSpace.xxs / 2),
                  Text(
                    l10n.habitTag(habit.id),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            HabitCheck(checked: checked),
          ],
        ),
      ),
    );
  }
}

/// Round check mark shown at the end of a habit row. It changes color
/// smoothly and gives a small bounce when its value changes (not when it is
/// first shown).
class HabitCheck extends StatefulWidget {
  final bool checked;
  const HabitCheck({super.key, required this.checked});

  @override
  State<HabitCheck> createState() => _HabitCheckState();
}

class _HabitCheckState extends State<HabitCheck>
    with SingleTickerProviderStateMixin {
  late final bounce = AnimationController(vsync: this, duration: Motion.slow);
  late final scale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 1.22,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 40,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.22,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeOutBack)),
      weight: 60,
    ),
  ]).animate(bounce);

  @override
  void didUpdateWidget(covariant HabitCheck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.checked != oldWidget.checked && !Motion.reduced(context)) {
      bounce.forward(from: 0);
    }
  }

  @override
  void dispose() {
    bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final checked = widget.checked;
    final duration = Motion.of(context, Motion.medium);
    return ScaleTransition(
      scale: scale,
      child: AnimatedContainer(
        duration: duration,
        curve: Motion.curve,
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: checked ? AppColors.accent : AppColors.clear,
          border: Border.all(
            color: checked ? AppColors.accent : AppColors.muted,
            width: 2,
          ),
        ),
        child: AnimatedSwitcher(
          duration: duration,
          transitionBuilder: (child, animation) =>
              ScaleTransition(scale: animation, child: child),
          child: checked
              ? const Icon(
                  Icons.check_rounded,
                  key: ValueKey(true),
                  size: 18,
                  color: AppColors.onPastel,
                )
              : const SizedBox.shrink(key: ValueKey(false)),
        ),
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String label, sub;
  final CardTone tone;
  final VoidCallback onTap;
  const _QuickCard({
    required this.icon,
    required this.label,
    required this.sub,
    required this.tone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => AppCard(
    tone: tone,
    padding: const EdgeInsets.all(AppSpace.md),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconBadge(icon: icon, size: 40),
        const SizedBox(height: AppSpace.sm),
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: AppSpace.xxs),
        Text(sub, style: TextStyle(color: tone.foregroundMuted, fontSize: 12)),
      ],
    ),
  );
}
