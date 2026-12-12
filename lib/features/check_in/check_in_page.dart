import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import 'package:glow_up/core/feedback/sound_service.dart';
import 'package:glow_up/core/storage/local_store.dart';
import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/data/check_in_observations.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/shared/l10n/content_text.dart';
import 'package:glow_up/shared/motion/motion.dart';
import 'package:glow_up/shared/utils/locale_text.dart';
import 'package:glow_up/shared/widgets/app_card.dart';
import 'package:glow_up/shared/widgets/info_card.dart';
import 'package:glow_up/shared/widgets/primary_button.dart';
import 'package:glow_up/shared/widgets/section_title.dart';
import 'package:glow_up/shared/widgets/top_line.dart';

class _ObservationField extends StatelessWidget {
  final ObservationPrompt prompt;
  final String? selected;
  final ValueChanged<String> onChanged;
  const _ObservationField({
    required this.prompt,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectedChoice = selected == null
        ? null
        : l10n.observationChoice(prompt.id, selected!);
    return AppCard(
      radius: AppRadius.tile,
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.md,
        AppSpace.sm,
        AppSpace.md,
        AppSpace.xs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(prompt.icon, color: AppColors.accent, size: 20),
              const SizedBox(width: AppSpace.xs),
              Expanded(
                child: Text(
                  l10n.observationTitle(prompt.id),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.xxs),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selected,
              isExpanded: true,
              hint: Text(
                l10n.observationHint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: AppColors.muted),
              ),
              dropdownColor: AppColors.raised,
              borderRadius: BorderRadius.circular(AppRadius.input),
              items: prompt.choiceIds
                  .map(
                    (choiceId) => DropdownMenuItem(
                      value: choiceId,
                      child: Text(
                        l10n.observationChoice(prompt.id, choiceId).$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (choiceId) {
                if (choiceId != null) onChanged(choiceId);
              },
            ),
          ),
          if (selectedChoice != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.xs),
              child: Text(
                l10n.observationNextStep(selectedChoice.$2),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: AppColors.muted,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class CheckInPage extends StatefulWidget {
  final LocalStore store;
  final VoidCallback onSaved;
  const CheckInPage({super.key, required this.store, required this.onSaved});
  @override
  State<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends State<CheckInPage> {
  final picker = ImagePicker();
  final noteController = TextEditingController();
  String? front, side;
  bool saving = false;

  /// promptId -> choiceId. Saved as is in [CheckInEntry.observations].
  final Map<String, String> observations = {};

  @override
  void dispose() {
    noteController.dispose();
    super.dispose();
  }

  Future<void> choose(bool isFront) async {
    final l10n = AppLocalizations.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.photoTake),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.photoChooseGallery),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final file = await picker.pickImage(
        source: source,
        imageQuality: 88,
        maxWidth: 1600,
      );
      if (file == null || !mounted) return;
      final directory = await getApplicationDocumentsDirectory();
      final photoDirectory = Directory(
        '${directory.path}${Platform.pathSeparator}checkins',
      );
      await photoDirectory.create(recursive: true);
      final suffix = isFront ? 'front' : 'side';
      final destination =
          '${photoDirectory.path}${Platform.pathSeparator}${DateTime.now().microsecondsSinceEpoch}_$suffix.jpg';
      final saved = await File(file.path).copy(destination);
      setState(() {
        if (isFront) {
          front = saved.path;
        } else {
          side = saved.path;
        }
      });
    } on PlatformException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n.checkInPickerUnavailable(
              error.message ?? l10n.checkInSaveNoteFallback,
            ),
          ),
        ),
      );
    } on MissingPluginException {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.checkInPhotoToolsMissing)));
    } on FileSystemException {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.checkInPhotoSaveFailed)));
    }
  }

  Future<void> saveEntry() async {
    final l10n = AppLocalizations.of(context);
    if (front == null &&
        side == null &&
        noteController.text.trim().isEmpty &&
        observations.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.checkInNeedsContent)));
      return;
    }
    setState(() => saving = true);
    await widget.store.saveEntry(
      CheckInEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        createdAt: DateTime.now(),
        frontPath: front,
        sidePath: side,
        note: noteController.text.trim(),
        observations: Map.of(observations),
      ),
    );
    if (!mounted) return;
    AppFeedback.success();
    widget.onSaved();
    setState(() {
      saving = false;
      front = null;
      side = null;
      noteController.clear();
      observations.clear();
    });
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.checkInSaved)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpace.page,
        AppSpace.page,
        AppSpace.page,
        AppSpace.pageBottom,
      ),
      children: staggered(context, [
        TopLine(label: l10n.checkInTopLine, icon: Icons.lock_outline),
        const SizedBox(height: AppSpace.page),
        Text(l10n.checkInTitle, style: textTheme.headlineMedium),
        const SizedBox(height: AppSpace.xs),
        Text(
          l10n.checkInSubtitle,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: AppSpace.lg),
        _PhotoSlot(
          title: l10n.photoFrontTitle,
          subtitle: l10n.photoFrontSubtitle,
          path: front,
          onTap: () => choose(true),
        ),
        const SizedBox(height: AppSpace.sm),
        _PhotoSlot(
          title: l10n.photoSideTitle,
          subtitle: l10n.photoSideSubtitle,
          path: side,
          onTap: () => choose(false),
        ),
        const SizedBox(height: AppSpace.sm),
        InfoCard(
          icon: Icons.light_mode_outlined,
          title: l10n.checkInTipsTitle,
          body: l10n.checkInTipsBody,
        ),
        const SizedBox(height: AppSpace.lg),
        SectionTitle(l10n.checkInObservationsTitle),
        const SizedBox(height: AppSpace.xs),
        Text(l10n.checkInObservationsIntro, style: textTheme.bodySmall),
        const SizedBox(height: AppSpace.sm),
        ...observationPrompts.map(
          (prompt) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.xs),
            child: _ObservationField(
              prompt: prompt,
              selected: observations[prompt.id],
              onChanged: (choiceId) =>
                  setState(() => observations[prompt.id] = choiceId),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.md),
        SectionTitle(l10n.checkInNotesTitle),
        const SizedBox(height: AppSpace.sm),
        // The note's direction follows what is typed, not the interface
        // language.
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: noteController,
          builder: (context, value, _) => TextField(
            controller: noteController,
            maxLines: 3,
            textDirection: contentDirection(value.text),
            decoration: InputDecoration(hintText: l10n.checkInNotesHint),
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        PrimaryButton(
          onPressed: saving ? null : saveEntry,
          feedback: false,
          icon: Icons.bookmark_add_outlined,
          label: saving ? l10n.checkInSaving : l10n.checkInSave,
        ),
        const SizedBox(height: AppSpace.md),
        Text(
          l10n.checkInDisclaimer,
          style: textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ]),
    );
  }
}

class _PhotoSlot extends StatelessWidget {
  final String title, subtitle;
  final String? path;
  final VoidCallback onTap;
  const _PhotoSlot({
    required this.title,
    required this.subtitle,
    required this.path,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(AppSpace.md),
    onTap: onTap,
    child: ConstrainedBox(
      // Grows only when large text needs more room than the usual height.
      constraints: const BoxConstraints(minHeight: 108),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.input),
            child: Container(
              width: 86,
              height: 108,
              color: AppColors.raised,
              child: path == null
                  ? const Icon(
                      Icons.add_a_photo_outlined,
                      color: AppColors.muted,
                    )
                  : File(path!).existsSync()
                  ? Image.file(
                      File(path!),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.muted,
                      ),
                    )
                  : const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.accent,
                    ),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: AppSpace.xxs),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  AppLocalizations.of(context).photoAdd,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: trackingFor(context, 1),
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
