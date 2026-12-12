// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/material.dart';

import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/data/habits.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/shared/l10n/content_text.dart';
import 'package:glow_up/shared/widgets/info_card.dart';
import 'package:glow_up/shared/widgets/top_line.dart';

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});
  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  /// Category id, see [GuideCategories].
  String filter = GuideCategories.all;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        TopLine(label: l10n.libraryTopLine, trailing: '✦'),
        const SizedBox(height: 22),
        Text(
          l10n.libraryTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.librarySubtitle,
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height:
              38 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: GuideCategories.filters
                .map(
                  (id) => Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ChoiceChip(
                      label: Text(l10n.guideCategory(id)),
                      selected: filter == id,
                      onSelected: (_) => setState(() => filter = id),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        const SizedBox(height: 14),
        ...libraryGuides
            .where((g) => filter == GuideCategories.all || g.category == filter)
            .map(
              (g) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _GuideTile(guide: g),
              ),
            ),
        const SizedBox(height: 8),
        InfoCard(
          icon: Icons.timer_outlined,
          title: l10n.libraryMoveTitle,
          body: l10n.libraryMoveBody,
        ),
      ],
    );
  }
}

class _GuideTile extends StatelessWidget {
  final Guide guide;
  const _GuideTile({required this.guide});
  @override
  Widget build(BuildContext context) {
    final (title, subtitle, _) = AppLocalizations.of(
      context,
    ).guideText(guide.id);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: guide.tint.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(guide.icon, color: guide.tint),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => _GuideDialog(guide: guide),
              ),
              icon: const Icon(
                Icons.play_circle_outline,
                color: AppColors.accent,
                size: 27,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GuideDialog extends StatefulWidget {
  final Guide guide;
  const _GuideDialog({required this.guide});
  @override
  State<_GuideDialog> createState() => _GuideDialogState();
}

class _GuideDialogState extends State<_GuideDialog> {
  int seconds = 0;
  Timer? timer;
  bool running = false;
  @override
  void initState() {
    super.initState();
    seconds = widget.guide.seconds;
  }

  void startOrPause() {
    if (running) {
      timer?.cancel();
      setState(() => running = false);
      return;
    }
    if (seconds <= 0) setState(() => seconds = widget.guide.seconds);
    setState(() => running = true);
    timer = Timer.periodic(const Duration(seconds: 1), (tick) {
      if (!mounted) return;
      if (seconds <= 1) {
        tick.cancel();
        setState(() {
          seconds = 0;
          running = false;
        });
      } else {
        setState(() => seconds--);
      }
    });
  }

  void reset() {
    timer?.cancel();
    setState(() {
      seconds = widget.guide.seconds;
      running = false;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, subtitle, steps) = l10n.guideText(widget.guide.id);
    return AlertDialog(
      scrollable: true,
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(subtitle, style: const TextStyle(color: AppColors.muted)),
          const SizedBox(height: 18),
          Text(
            '• ${steps.replaceAll('. ', '\n• ')}',
            style: const TextStyle(fontSize: 13, height: 1.5),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}',
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w700),
            ),
          ),
          Center(
            child: TextButton.icon(
              onPressed: startOrPause,
              icon: Icon(running ? Icons.pause : Icons.play_arrow),
              label: Text(
                running
                    ? l10n.guideTimerPause
                    : seconds == 0
                    ? l10n.guideTimerAgain
                    : l10n.guideTimerStart,
              ),
            ),
          ),
          Center(
            child: TextButton.icon(
              onPressed: reset,
              icon: const Icon(Icons.restart_alt, size: 18),
              label: Text(l10n.guideTimerReset),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            timer?.cancel();
            Navigator.pop(context);
          },
          child: Text(l10n.guideDone),
        ),
      ],
    );
  }
}
