// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

import 'package:glow_up/core/storage/plan_goals.dart';
import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/data/habits.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/shared/l10n/content_text.dart';
import 'package:glow_up/shared/utils/date_labels.dart';
import 'package:glow_up/shared/utils/locale_text.dart';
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
  });
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final completedDaily = dailyHabits.where((h) => done.contains(h.id)).length;
    final progress = completedDaily / dailyHabits.length;
    final dateLabel = latinUpperCase(
      context,
      fullDayLabel(DateTime.now(), locale),
    );
    final labelStyle = TextStyle(
      color: AppColors.muted,
      fontSize: 10,
      letterSpacing: trackingFor(context, 1.2),
      fontWeight: FontWeight.w700,
    );
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(22, 20, 22, 30),
      children: [
        TopLine(label: dateLabel, trailing: '☀️'),
        const SizedBox(height: 20),
        Text(
          l10n.todayHeadline,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 9),
        Text(
          l10n.todaySubtitle,
          style: const TextStyle(color: AppColors.muted, fontSize: 14),
        ),
        const SizedBox(height: 22),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l10n.todayRhythmLabel, style: labelStyle),
                          const SizedBox(height: 8),
                          Text(
                            l10n.todayHabitsDone(
                              completedDaily,
                              dailyHabits.length,
                            ),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 52,
                      height: 52,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CircularProgressIndicator(
                            value: progress,
                            strokeWidth: 5,
                            backgroundColor: AppColors.raised,
                            color: AppColors.accent,
                          ),
                          Center(
                            child: Text(
                              l10n.percentValue((progress * 100).round()),
                              maxLines: 1,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: AppColors.raised,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      color: AppColors.peach,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.todayStreak(streak),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.todayKeepPace,
                        textAlign: TextAlign.end,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        SectionTitle(l10n.todayYourPlan),
        const SizedBox(height: 9),
        Wrap(
          runSpacing: 7,
          children: [
            for (final days in [30, 60, 90])
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 7),
                child: ChoiceChip(
                  label: Text(l10n.planDurationDays(days)),
                  selected: duration == days,
                  onSelected: (_) => onDurationChanged(days),
                ),
              ),
          ],
        ),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: goal,
              isExpanded: true,
              icon: const Icon(Icons.expand_more, color: AppColors.accent),
              dropdownColor: AppColors.surface,
              items: PlanGoals.all
                  .map(
                    (id) => DropdownMenuItem(
                      value: id,
                      child: Text(
                        l10n.goalLabel(id),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (g) {
                if (g != null) onGoalChanged(g);
              },
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.planSummary(duration, l10n.goalLabel(goal)),
          style: const TextStyle(color: AppColors.muted, fontSize: 11),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.todayPlanTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Pill(text: l10n.countOfTotal(completedDaily, dailyHabits.length)),
          ],
        ),
        const SizedBox(height: 12),
        SectionTitle(l10n.todayMorning),
        const SizedBox(height: 8),
        ...dailyHabits
            .where((h) => h.group == HabitGroups.morning)
            .map(
              (h) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _HabitTile(
                  habit: h,
                  checked: done.contains(h.id),
                  onTap: () => onToggle(h.id),
                ),
              ),
            ),
        const SizedBox(height: 7),
        SectionTitle(l10n.todayEvening),
        const SizedBox(height: 8),
        ...dailyHabits
            .where((h) => h.group == HabitGroups.evening)
            .map(
              (h) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: _HabitTile(
                  habit: h,
                  checked: done.contains(h.id),
                  onTap: () => onToggle(h.id),
                ),
              ),
            ),
        const SizedBox(height: 7),
        Row(
          children: [
            Expanded(child: SectionTitle(l10n.todayWeeklyHabits)),
            Pill(
              text: l10n.countOfTotal(weeklyDone.length, weeklyHabits.length),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...weeklyHabits.map(
          (h) => Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: _HabitTile(
              habit: h,
              checked: weeklyDone.contains(h.id),
              onTap: () => onToggleWeekly(h.id),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(l10n.todayQuickReset, style: labelStyle),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _QuickCard(
                icon: Icons.accessibility_new,
                label: l10n.quickPostureLabel,
                sub: done.contains('am_posture')
                    ? l10n.quickPostureDone
                    : l10n.quickPostureTodo,
                tint: AppColors.accent,
                onTap: () => onToggle('am_posture'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickCard(
                icon: Icons.water_drop_outlined,
                label: l10n.quickHydrationLabel,
                sub: done.contains('am_water')
                    ? l10n.quickHydrationDone
                    : l10n.quickHydrationTodo,
                tint: AppColors.peach,
                onTap: () => onToggle('am_water'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          l10n.todayFooter,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
          textAlign: TextAlign.center,
        ),
      ],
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
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: checked ? AppColors.accentDeep : AppColors.raised,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  habit.icon,
                  color: checked ? AppColors.accent : AppColors.muted,
                  size: 19,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.habitTitle(habit.id),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        decoration: checked ? TextDecoration.lineThrough : null,
                        color: checked ? AppColors.muted : AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      l10n.habitTag(habit.id),
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                checked ? Icons.check_circle : Icons.circle_outlined,
                color: checked ? AppColors.accent : AppColors.line,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  final IconData icon;
  final String label, sub;
  final Color tint;
  final VoidCallback onTap;
  const _QuickCard({
    required this.icon,
    required this.label,
    required this.sub,
    required this.tint,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.surface,
    borderRadius: BorderRadius.circular(20),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: tint, size: 21),
            const SizedBox(height: 12),
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
            const SizedBox(height: 3),
            Text(
              sub,
              style: const TextStyle(color: AppColors.muted, fontSize: 11),
            ),
          ],
        ),
      ),
    ),
  );
}
