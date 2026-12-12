// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

/// A check-in observation prompt. New journal entries store
/// `{promptId: choiceId}` in `CheckInEntry.observations`; the visible text
/// comes from the localization files.
class ObservationPrompt {
  final String id;
  final IconData icon;
  final List<String> choiceIds;
  const ObservationPrompt(this.id, this.icon, this.choiceIds);
}

const observationPrompts = <ObservationPrompt>[
  ObservationPrompt('face_shape', Icons.face_outlined, [
    'softer',
    'angular',
    'unsure',
  ]),
  ObservationPrompt('symmetry', Icons.balance_outlined, [
    'balanced',
    'small_differences',
    'lighting',
  ]),
  ObservationPrompt('puffiness', Icons.wb_twilight_outlined, [
    'rested',
    'tired',
    'no_pattern',
  ]),
  ObservationPrompt('grooming', Icons.content_cut, [
    'feels_right',
    'refresh',
    'unsure',
  ]),
  ObservationPrompt('style_fit', Icons.checkroom_outlined, [
    'comfortable',
    'try_another',
    'exploring',
  ]),
];

/// A saved observation that was recognised as a known prompt and choice.
class ResolvedObservation {
  final String promptId;
  final String choiceId;
  const ResolvedObservation(this.promptId, this.choiceId);

  @override
  bool operator ==(Object other) =>
      other is ResolvedObservation &&
      other.promptId == promptId &&
      other.choiceId == choiceId;

  @override
  int get hashCode => Object.hash(promptId, choiceId);

  @override
  String toString() => 'ResolvedObservation($promptId, $choiceId)';
}

/// Maps one stored observation entry to ids.
///
/// Supports the current format (`promptId: choiceId`) and the format written
/// by earlier versions (`English prompt title: "<observation> · Next step:
/// <next step>"`). Returns null when the entry cannot be recognised; callers
/// then show the saved text as is.
ResolvedObservation? resolveObservation(String key, String value) {
  for (final prompt in observationPrompts) {
    if (prompt.id == key && prompt.choiceIds.contains(value)) {
      return ResolvedObservation(key, value);
    }
  }
  final legacy = _legacyObservations[key.trim()];
  if (legacy == null) return null;
  final text = value.trim();
  for (final entry in legacy.choices.entries) {
    final observation = entry.value.$1;
    final nextStep = entry.value.$2;
    if (text == '$observation · Next step: $nextStep' ||
        text == observation ||
        text.startsWith('$observation ·')) {
      return ResolvedObservation(legacy.promptId, entry.key);
    }
  }
  return null;
}

class _LegacyPrompt {
  final String promptId;

  /// choiceId -> (observation, next step) as saved by earlier versions.
  final Map<String, (String, String)> choices;
  const _LegacyPrompt(this.promptId, this.choices);
}

/// English text written to journal entries by app versions before
/// localization. These are frozen storage values used only for matching old
/// entries; they are never shown directly when a match is found.
const _legacyObservations = <String, _LegacyPrompt>{
  'Face shape and framing': _LegacyPrompt('face_shape', {
    'softer': (
      'I noticed a softer or rounder outline',
      'Save a haircut or glasses reference with a similar outline.',
    ),
    'angular': (
      'I noticed a longer or more angular outline',
      'Try a frame or hairstyle reference that adds a little width.',
    ),
    'unsure': (
      'I am still figuring it out',
      'Take a relaxed photo at eye level in even light next time.',
    ),
  }),
  'Symmetry cues': _LegacyPrompt('symmetry', {
    'balanced': (
      'The relaxed view felt balanced',
      'Keep the camera level and compare similar lighting next time.',
    ),
    'small_differences': (
      'I noticed small natural differences',
      'Use a neutral pose; small differences are normal and need no correction.',
    ),
    'lighting': (
      'Lighting made it hard to tell',
      'Face a window and avoid overhead shadows for the next check-in.',
    ),
  }),
  'Morning puffiness or fatigue': _LegacyPrompt('puffiness', {
    'rested': (
      'I looked and felt rested',
      'Keep the sleep and morning routine that feels sustainable.',
    ),
    'tired': (
      'I felt a little puffy or tired',
      'Notice sleep timing and hydration over a few days; avoid judging one morning.',
    ),
    'no_pattern': (
      'No clear pattern yet',
      'Add a simple rested / tired note at your next check-in.',
    ),
  }),
  'Hair, brows, and grooming': _LegacyPrompt('grooming', {
    'feels_right': (
      'My usual grooming felt right',
      'Repeat the small steps that feel comfortable and easy to maintain.',
    ),
    'refresh': (
      'I want to try a small refresh',
      'Save one haircut or brow reference and ask for a low-maintenance option.',
    ),
    'unsure': (
      'I am not sure what suits me',
      'Try brushing hair or brows into place and note what feels natural.',
    ),
  }),
  'Style fit and frames': _LegacyPrompt('style_fit', {
    'comfortable': (
      'The fit and colors felt comfortable',
      'Save this outfit or frame combination as a reference.',
    ),
    'try_another': (
      'I want to test another fit or color',
      'Try one alternate color or frame shape at a time in natural light.',
    ),
    'exploring': (
      'I am still exploring',
      'Notice comfort and fit first; there is no single correct style.',
    ),
  }),
};
