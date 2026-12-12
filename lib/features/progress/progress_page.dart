// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';

import 'package:glow_up/core/storage/local_store.dart';
import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/data/check_in_observations.dart';
import 'package:glow_up/data/habits.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/shared/l10n/content_text.dart';
import 'package:glow_up/shared/utils/date_labels.dart';
import 'package:glow_up/shared/utils/locale_text.dart';
import 'package:glow_up/shared/widgets/info_card.dart';
import 'package:glow_up/shared/widgets/pill.dart';
import 'package:glow_up/shared/widgets/top_line.dart';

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
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        TopLine(label: l10n.progressTopLine, trailing: l10n.progressTopSymbol),
        const SizedBox(height: 22),
        Text(
          l10n.progressTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.progressSubtitle,
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.progressThisWeek,
                  style: TextStyle(
                    color: AppColors.muted,
                    fontSize: 10,
                    letterSpacing: trackingFor(context, 1.2),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 17),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final day in days)
                      _Bar(
                        day: narrowWeekday(day, locale),
                        value:
                            ((history[widget.store.dayKey(day)]?.length ?? 0) /
                                    dailyHabits.length)
                                .clamp(0.0, 1.0)
                                .toDouble(),
                        active:
                            widget.store.dayKey(day) == widget.store.dayKey(),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.progressActiveDays(activeDays),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _MetricCard(
                value: '$streak',
                label: l10n.progressStreakLabel(streak),
                icon: Icons.local_fire_department_outlined,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _MetricCard(
                value: '${entries.length}',
                label: l10n.progressCheckInsLabel(entries.length),
                icon: Icons.bookmark_border,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.progressJournalTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            Pill(text: l10n.progressOnDevice),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.progressJournalNote,
          style: const TextStyle(color: AppColors.muted, fontSize: 11),
        ),
        const SizedBox(height: 8),
        if (latest != null && earlier != null) ...[
          InfoCard(
            icon: Icons.compare_arrows,
            title: l10n.progressCompareTitle,
            body: l10n.progressCompareBody(
              shortDate(earlier.createdAt, locale),
              shortDate(latest.createdAt, locale),
            ),
          ),
          const SizedBox(height: 10),
          _ComparisonCard(earlier: earlier, recent: latest),
          const SizedBox(height: 18),
        ],
        if (entries.isEmpty) const _EmptyJournal(),
        ...entries.map(
          (entry) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _JournalEntryCard(entry: entry),
          ),
        ),
        const SizedBox(height: 18),
        InfoCard(
          icon: Icons.lock_outline,
          title: l10n.progressPrivateTitle,
          body: l10n.progressPrivateBody,
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  final String day;
  final double value;
  final bool active;
  const _Bar({required this.day, required this.value, this.active = false});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 25,
        height: 90,
        alignment: Alignment.bottomCenter,
        decoration: BoxDecoration(
          color: AppColors.raised,
          borderRadius: BorderRadius.circular(9),
        ),
        child: FractionallySizedBox(
          heightFactor: value,
          child: Container(
            decoration: BoxDecoration(
              color: active ? AppColors.accent : AppColors.line,
              borderRadius: BorderRadius.circular(9),
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Text(
        day,
        style: TextStyle(
          color: active ? AppColors.accent : AppColors.muted,
          fontSize: 10,
        ),
      ),
    ],
  );
}

class _MetricCard extends StatelessWidget {
  final String value, label;
  final IconData icon;
  const _MetricCard({
    required this.value,
    required this.label,
    required this.icon,
  });
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.accent, size: 19),
          const SizedBox(height: 9),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
          Text(
            label,
            style: const TextStyle(color: AppColors.muted, fontSize: 11),
          ),
        ],
      ),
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
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpace.radius),
        onTap: () => showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(dateLabel),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (entry.note.isNotEmpty) Text(entry.note),
                  if (entry.observations.isNotEmpty) ...[
                    if (entry.note.isNotEmpty) const SizedBox(height: 12),
                    Text(
                      l10n.journalObservationsTitle,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    for (final observation in entry.observations.entries)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 9),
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
                  const SizedBox(height: 10),
                  Text(
                    l10n.journalDisclaimer,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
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
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              _LocalPhoto(
                path: entry.frontPath ?? entry.sidePath,
                width: 54,
                height: 60,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dateLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.note.isEmpty
                          ? l10n.journalPhotoCheckIn
                          : entry.note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 11,
                      ),
                    ),
                    if (entry.observations.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.journalObservationCount(entry.observations.length),
                        style: const TextStyle(
                          color: AppColors.accent,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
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
        ),
      ),
    );
  }
}

class _ComparisonCard extends StatelessWidget {
  final CheckInEntry earlier, recent;
  const _ComparisonCard({required this.earlier, required this.recent});
  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  _LocalPhoto(
                    path: earlier.frontPath ?? earlier.sidePath,
                    width: double.infinity,
                    height: 142,
                  ),
                  const SizedBox(height: 7),
                  Text(
                    shortDate(earlier.createdAt, locale),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 9),
              // arrow_forward mirrors automatically in right-to-left layouts.
              child: Icon(
                Icons.arrow_forward,
                size: 18,
                color: AppColors.accent,
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  _LocalPhoto(
                    path: recent.frontPath ?? recent.sidePath,
                    width: double.infinity,
                    height: 142,
                  ),
                  const SizedBox(height: 7),
                  Text(
                    shortDate(recent.createdAt, locale),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
    borderRadius: BorderRadius.circular(13),
    child: SizedBox(
      width: width,
      height: height,
      child: path != null && File(path!).existsSync()
          ? Image.file(
              File(path!),
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _placeholder(),
            )
          : _placeholder(),
    ),
  );
  Widget _placeholder() => Container(
    color: AppColors.raised,
    child: const Center(
      child: Icon(Icons.image_outlined, color: AppColors.muted),
    ),
  );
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
