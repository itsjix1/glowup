// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import 'package:glow_up/core/storage/local_store.dart';
import 'package:glow_up/core/theme/app_theme.dart';
import 'package:glow_up/data/check_in_observations.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/shared/l10n/content_text.dart';
import 'package:glow_up/shared/utils/locale_text.dart';
import 'package:glow_up/shared/widgets/info_card.dart';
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
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(prompt.icon, color: AppColors.accent, size: 18),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  l10n.observationTitle(prompt.id),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selected,
              isExpanded: true,
              hint: Text(
                l10n.observationHint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              dropdownColor: AppColors.raised,
              items: prompt.choiceIds
                  .map(
                    (choiceId) => DropdownMenuItem(
                      value: choiceId,
                      child: Text(
                        l10n.observationChoice(prompt.id, choiceId).$1,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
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
              padding: const EdgeInsets.only(top: 5),
              child: Text(
                l10n.observationNextStep(selectedChoice.$2),
                style: const TextStyle(
                  fontSize: 11,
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
      backgroundColor: AppColors.surface,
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
    return ListView(
      padding: const EdgeInsets.all(22),
      children: [
        TopLine(label: l10n.checkInTopLine, trailing: '🔒'),
        const SizedBox(height: 22),
        Text(
          l10n.checkInTitle,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 8),
        Text(
          l10n.checkInSubtitle,
          style: const TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 22),
        _PhotoSlot(
          title: l10n.photoFrontTitle,
          subtitle: l10n.photoFrontSubtitle,
          path: front,
          onTap: () => choose(true),
        ),
        const SizedBox(height: 12),
        _PhotoSlot(
          title: l10n.photoSideTitle,
          subtitle: l10n.photoSideSubtitle,
          path: side,
          onTap: () => choose(false),
        ),
        const SizedBox(height: 16),
        InfoCard(
          icon: Icons.light_mode_outlined,
          title: l10n.checkInTipsTitle,
          body: l10n.checkInTipsBody,
        ),
        const SizedBox(height: 16),
        SectionTitle(l10n.checkInObservationsTitle),
        const SizedBox(height: 8),
        Text(
          l10n.checkInObservationsIntro,
          style: const TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 9),
        ...observationPrompts.map(
          (prompt) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ObservationField(
              prompt: prompt,
              selected: observations[prompt.id],
              onChanged: (choiceId) =>
                  setState(() => observations[prompt.id] = choiceId),
            ),
          ),
        ),
        const SizedBox(height: 8),
        SectionTitle(l10n.checkInNotesTitle),
        const SizedBox(height: 9),
        TextField(
          controller: noteController,
          maxLines: 3,
          decoration: InputDecoration(hintText: l10n.checkInNotesHint),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: saving ? null : saveEntry,
          icon: const Icon(Icons.bookmark_add_outlined),
          label: Text(saving ? l10n.checkInSaving : l10n.checkInSave),
        ),
        const SizedBox(height: 14),
        Text(
          l10n.checkInDisclaimer,
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
          textAlign: TextAlign.center,
        ),
      ],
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
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(22),
    child: Container(
      // Grows only when large text needs more room than the usual 142.
      constraints: const BoxConstraints(minHeight: 142),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 86,
            height: 108,
            decoration: BoxDecoration(
              color: AppColors.raised,
              borderRadius: BorderRadius.circular(15),
            ),
            child: path == null
                ? const Icon(Icons.add_a_photo_outlined, color: AppColors.muted)
                : path != null && File(path!).existsSync()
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
          const SizedBox(width: 16),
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
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                const SizedBox(height: 12),
                Text(
                  AppLocalizations.of(context).photoAdd,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.accent,
                    fontSize: 10,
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
