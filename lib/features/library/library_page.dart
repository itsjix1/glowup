import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:glow_up/core/feedback/sound_service.dart';
import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/data/habits.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/shared/l10n/content_text.dart';
import 'package:glow_up/shared/motion/motion.dart';
import 'package:glow_up/shared/widgets/app_card.dart';
import 'package:glow_up/shared/widgets/choice_pill.dart';
import 'package:glow_up/shared/widgets/info_card.dart';
import 'package:glow_up/shared/widgets/primary_button.dart';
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
    final textTheme = Theme.of(context).textTheme;
    final guides = libraryGuides.where(
      (g) => filter == GuideCategories.all || g.category == filter,
    );
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.page,
        AppSpace.page,
        AppSpace.page,
        AppSpace.pageBottom,
      ),
      children: staggered(context, [
        TopLine(label: l10n.libraryTopLine, icon: Icons.auto_awesome_outlined),
        const SizedBox(height: AppSpace.page),
        Text(l10n.libraryTitle, style: textTheme.headlineMedium),
        const SizedBox(height: AppSpace.xs),
        Text(
          l10n.librarySubtitle,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpace.page),
        SizedBox(
          height:
              48 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: GuideCategories.filters.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpace.xs),
            itemBuilder: (context, i) {
              final id = GuideCategories.filters[i];
              return Center(
                child: ChoicePill(
                  label: l10n.guideCategory(id),
                  selected: filter == id,
                  onSelected: () {
                    if (filter != id) AppFeedback.selection();
                    setState(() => filter = id);
                  },
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpace.md),
        for (final g in guides)
          Padding(
            key: ValueKey(g.id),
            padding: const EdgeInsets.only(bottom: AppSpace.sm),
            child: _GuideTile(guide: g),
          ),
        const SizedBox(height: AppSpace.xs),
        InfoCard(
          icon: Icons.timer_outlined,
          title: l10n.libraryMoveTitle,
          body: l10n.libraryMoveBody,
        ),
      ]),
    );
  }
}

/// Pastel used for each library category.
CardTone _toneFor(String category) => switch (category) {
  GuideCategories.posture => CardTone.lavender,
  GuideCategories.skin => CardTone.mint,
  GuideCategories.grooming => CardTone.cream,
  GuideCategories.hair => CardTone.peach,
  _ => CardTone.lavender,
};

class _GuideTile extends StatelessWidget {
  final Guide guide;
  const _GuideTile({required this.guide});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (title, subtitle, _) = l10n.guideText(guide.id);
    final tone = _toneFor(guide.category);
    void open() => showDialog<void>(
      context: context,
      builder: (context) => _GuideDialog(guide: guide),
    );
    return AppCard(
      tone: tone,
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.md,
        AppSpace.md,
        AppSpace.sm,
        AppSpace.md,
      ),
      onTap: open,
      child: Row(
        children: [
          IconBadge(icon: guide.icon),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: AppSpace.xxs),
                Text(
                  subtitle,
                  style: TextStyle(color: tone.foregroundMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.xs),
          IconButton.filled(
            onPressed: open,
            tooltip: l10n.guideTimerStart,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.onPastel,
              foregroundColor: AppColors.white,
            ),
            icon: const Icon(Icons.play_arrow_rounded),
          ),
        ],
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
        AppFeedback.success();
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
          const SizedBox(height: AppSpace.md),
          Text(
            '• ${steps.replaceAll('. ', '\n• ')}',
            style: const TextStyle(fontSize: 14, height: 1.55),
          ),
          const SizedBox(height: AppSpace.page),
          Center(
            child: SizedBox.square(
              dimension: 156,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(
                      end: widget.guide.seconds == 0
                          ? 0
                          : seconds / widget.guide.seconds,
                    ),
                    duration: Motion.of(context, Motion.slow),
                    curve: Motion.curve,
                    builder: (context, value, _) => CircularProgressIndicator(
                      value: value,
                      strokeWidth: 8,
                      strokeCap: StrokeCap.round,
                      backgroundColor: AppColors.raised,
                      color: AppColors.accent,
                    ),
                  ),
                  Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpace.md),
                        child: Text(
                          '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Center(
            child: PrimaryButton(
              onPressed: startOrPause,
              icon: running ? Icons.pause : Icons.play_arrow,
              label: running
                  ? l10n.guideTimerPause
                  : seconds == 0
                  ? l10n.guideTimerAgain
                  : l10n.guideTimerStart,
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
