import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'package:glow_up/core/storage/local_store.dart';
import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/data/check_in_observations.dart';
import 'package:glow_up/data/habits.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/shared/l10n/content_text.dart';
import 'package:glow_up/shared/motion/motion.dart';
import 'package:glow_up/shared/utils/date_labels.dart';
import 'package:glow_up/shared/widgets/app_card.dart';
import 'package:glow_up/shared/widgets/info_card.dart';
import 'package:glow_up/shared/widgets/pill.dart';
import 'package:glow_up/shared/widgets/section_title.dart';
import 'package:glow_up/shared/widgets/top_line.dart';
import 'package:glow_up/shared/widgets/user_text.dart';

class ProgressPage extends StatefulWidget {
  final LocalStore store;
  final int refreshToken;
  const ProgressPage({
    super.key,
    required this.store,
    required this.refreshToken,
  });
  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  List<CheckInEntry> entries = [];
  Map<String, Set<String>> history = {};
  int streak = 0;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  @override
  void didUpdateWidget(covariant ProgressPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.refreshToken != oldWidget.refreshToken) refresh();
  }

  Future<void> refresh() async {
    final result = await Future.wait([
      widget.store.loadEntries(),
      widget.store.loadAllChecks(),
      widget.store.loadStreak(),
    ]);
    if (!mounted) return;
    setState(() {
      entries = result[0] as List<CheckInEntry>;
      history = result[1] as Map<String, Set<String>>;
      streak = result[2] as int;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    final days = List.generate(
      7,
      (i) => DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: 6 - i)),
    );
    final activeDays = days
        .where((d) => (history[widget.store.dayKey(d)] ?? {}).isNotEmpty)
        .length;
    final latest = entries.isNotEmpty ? entries.first : null;
    final earlier = entries.length > 1 ? entries.last : null;
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.page,
        AppSpace.page,
        AppSpace.page,
        AppSpace.pageBottom,
      ),
      children: staggered(context, [
        // trending_up mirrors automatically in right-to-left layouts.
        TopLine(label: l10n.progressTopLine, icon: Icons.trending_up),
        const SizedBox(height: AppSpace.page),
        Text(l10n.progressTitle, style: textTheme.headlineMedium),
        const SizedBox(height: AppSpace.xs),
        Text(
          l10n.progressSubtitle,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpace.lg),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle(l10n.progressThisWeek),
              const SizedBox(height: AppSpace.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final day in days)
                    _Bar(
                      day: chartWeekday(day, locale),
                      value:
                          ((history[widget.store.dayKey(day)]?.length ?? 0) /
                                  dailyHabits.length)
                              .clamp(0.0, 1.0)
                              .toDouble(),
                      active: widget.store.dayKey(day) == widget.store.dayKey(),
                    ),
                ],
              ),
              const SizedBox(height: AppSpace.md),
              Text(
                l10n.progressActiveDays(activeDays),
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _MetricCard(
                  value: streak,
                  label: l10n.progressStreakLabel(streak),
                  icon: Icons.local_fire_department_outlined,
                  tone: CardTone.peach,
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: _MetricCard(
                  value: entries.length,
                  label: l10n.progressCheckInsLabel(entries.length),
                  icon: Icons.bookmark_border,
                  tone: CardTone.mint,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.progressJournalTitle,
                style: textTheme.titleLarge,
              ),
            ),
            const SizedBox(width: AppSpace.xs),
            Pill(text: l10n.progressOnDevice),
          ],
        ),
        const SizedBox(height: AppSpace.xs),
        Text(l10n.progressJournalNote, style: textTheme.bodySmall),
        const SizedBox(height: AppSpace.md),
        if (latest != null && earlier != null) ...[
          _ComparisonCard(
            earlier: earlier,
            recent: latest,
            title: l10n.progressCompareTitle,
            body: l10n.progressCompareBody(
              shortDate(earlier.createdAt, locale),
              shortDate(latest.createdAt, locale),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
        ],
        if (entries.isEmpty) const _EmptyJournal(),
        for (final entry in entries)
          Padding(
            key: ValueKey(entry.id),
            padding: const EdgeInsets.only(bottom: AppSpace.xs),
            child: _JournalEntryCard(entry: entry),
          ),
        const SizedBox(height: AppSpace.md),
        InfoCard(
          icon: Icons.lock_outline,
          title: l10n.progressPrivateTitle,
          body: l10n.progressPrivateBody,
        ),
      ]),
    );
  }
}

class _Bar extends StatelessWidget {
  final String day;
  final double value;
  final bool active;
  const _Bar({required this.day, required this.value, this.active = false});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Container(
          width: 26,
          height: 96,
          alignment: Alignment.bottomCenter,
          decoration: BoxDecoration(
            color: AppColors.raised,
            borderRadius: BorderRadius.circular(AppRadius.pill),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: value),
            duration: Motion.of(context, Motion.slow),
            curve: Motion.curve,
            builder: (context, factor, bar) => FractionallySizedBox(
              heightFactor: factor,
              widthFactor: 1,
              child: bar,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: active ? AppColors.accent : AppColors.lavender,
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        // Each day gets an equal share of the row; a long label shrinks to
        // fit its share instead of overflowing.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            day,
            maxLines: 1,
            style: TextStyle(
              color: active ? AppColors.accent : AppColors.muted,
              fontSize: 11,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}

class _MetricCard extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final CardTone tone;
  const _MetricCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.tone,
  });
  @override
  Widget build(BuildContext context) => AppCard(
    tone: tone,
    padding: const EdgeInsets.all(AppSpace.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconBadge(icon: icon, size: 40),
        const SizedBox(height: AppSpace.sm),
        TweenAnimationBuilder<int>(
          tween: IntTween(end: value),
          duration: Motion.of(context, Motion.slow),
          curve: Motion.curve,
          builder: (context, shown, _) => Text(
            '$shown',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(color: tone.foreground),
          ),
        ),
        Text(
          label,
          style: TextStyle(color: tone.foregroundMuted, fontSize: 12),
        ),
      ],
    ),
  );
}

/// One line pair (title, text) for a saved observation, translated when the
/// stored value is recognised and shown as saved otherwise.
(String, String) _observationLines(
  AppLocalizations l10n,
  String key,
  String value,
) {
  final resolved = resolveObservation(key, value);
  if (resolved == null) return (key, value);
  final (observation, nextStep) = l10n.observationChoice(
    resolved.promptId,
    resolved.choiceId,
  );
  return (
    l10n.observationTitle(resolved.promptId),
    l10n.observationWithNextStep(observation, nextStep),
  );
}

class _JournalEntryCard extends StatelessWidget {
  final CheckInEntry entry;
  const _JournalEntryCard({required this.entry});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dateLabel = shortDate(entry.createdAt, locale);
    return AppCard(
      radius: AppRadius.tile,
      padding: const EdgeInsets.all(AppSpace.sm),
      onTap: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(dateLabel),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (entry.note.isNotEmpty) UserText(entry.note),
                if (entry.observations.isNotEmpty) ...[
                  if (entry.note.isNotEmpty)
                    const SizedBox(height: AppSpace.sm),
                  Text(
                    l10n.journalObservationsTitle,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  for (final observation in entry.observations.entries)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.xs),
                      child: Builder(
                        builder: (context) {
                          final (title, text) = _observationLines(
                            l10n,
                            observation.key,
                            observation.value,
                          );
                          return Text(
                            '$title\n$text',
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: AppColors.muted,
                            ),
                          );
                        },
                      ),
                    ),
                ],
                if (entry.note.isEmpty && entry.observations.isEmpty)
                  Text(l10n.journalPhotoOnlySaved),
                const SizedBox(height: AppSpace.sm),
                Text(
                  l10n.journalDisclaimer,
                  style: const TextStyle(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.journalClose),
            ),
          ],
        ),
      ),
      child: Row(
        children: [
          _LocalPhoto(
            path: entry.frontPath ?? entry.sidePath,
            width: 56,
            height: 64,
          ),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dateLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: AppSpace.xxs),
                if (entry.note.isEmpty)
                  Text(
                    l10n.journalPhotoCheckIn,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  )
                else
                  UserText(
                    entry.note,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                if (entry.observations.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xxs),
                  Text(
                    l10n.journalObservationCount(entry.observations.length),
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpace.xs),
          Flexible(
            child: Pill(
              text: entry.frontPath == null && entry.sidePath == null
                  ? l10n.journalKindNote
                  : [
                      if (entry.frontPath != null) l10n.journalKindFront,
                      if (entry.sidePath != null) l10n.journalKindSide,
                    ].join(' + '),
            ),
          ),
        ],
      ),
    );
  }
}

class _ComparisonCard extends StatelessWidget {
  final CheckInEntry earlier, recent;
  final String title, body;
  const _ComparisonCard({
    required this.earlier,
    required this.recent,
    required this.title,
    required this.body,
  });
  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    const tone = CardTone.cream;
    Widget side(CheckInEntry entry) => Expanded(
      child: Column(
        children: [
          _LocalPhoto(
            path: entry.frontPath ?? entry.sidePath,
            width: double.infinity,
            height: 150,
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            shortDate(entry.createdAt, locale),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: tone.foregroundMuted,
            ),
          ),
        ],
      ),
    );
    return AppCard(
      tone: tone,
      padding: const EdgeInsets.all(AppSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconBadge(icon: Icons.compare_arrows, size: 40),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xxs),
                    Text(
                      body,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: tone.foregroundMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              side(earlier),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpace.xs),
                // arrow_forward mirrors automatically in right-to-left layouts.
                child: Icon(
                  Icons.arrow_forward,
                  size: 20,
                  color: AppColors.accentDeep,
                ),
              ),
              side(recent),
            ],
          ),
        ],
      ),
    );
  }
}

class _LocalPhoto extends StatelessWidget {
  final String? path;
  final double width, height;
  const _LocalPhoto({
    required this.path,
    required this.width,
    required this.height,
  });
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.badge),
    child: SizedBox(
      width: width,
      height: height,
      child: path != null && File(path!).existsSync()
          ? Image.file(
              File(path!),
              fit: BoxFit.cover,
              errorBuilder: (context, _, _) => _placeholder(context),
            )
          : _placeholder(context),
    ),
  );
  Widget _placeholder(BuildContext context) {
    final pastel = ToneScope.of(context).isPastel;
    return Container(
      color: pastel ? AppColors.white : AppColors.raised,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          color: pastel ? AppColors.onPastelMuted : AppColors.muted,
        ),
      ),
    );
  }
}

class _EmptyJournal extends StatelessWidget {
  const _EmptyJournal();
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return InfoCard(
      icon: Icons.photo_camera_back_outlined,
      title: l10n.journalEmptyTitle,
      body: l10n.journalEmptyBody,
    );
  }
}
