import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:glow_up/data/check_in_observations.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/shared/l10n/content_text.dart';

void main() {
  group('resolveObservation', () {
    test('reads the new id format', () {
      expect(
        resolveObservation('puffiness', 'tired'),
        const ResolvedObservation('puffiness', 'tired'),
      );
    });

    test('maps legacy English entries back to ids', () {
      expect(
        resolveObservation(
          'Face shape and framing',
          'I noticed a softer or rounder outline · Next step: Save a haircut or glasses reference with a similar outline.',
        ),
        const ResolvedObservation('face_shape', 'softer'),
      );
      expect(
        resolveObservation(
          'Style fit and frames',
          'I am still exploring · Next step: Notice comfort and fit first; there is no single correct style.',
        ),
        const ResolvedObservation('style_fit', 'exploring'),
      );
    });

    test('maps a legacy entry whose next step text differs', () {
      expect(
        resolveObservation(
          'Hair, brows, and grooming',
          'I want to try a small refresh · Next step: something older',
        ),
        const ResolvedObservation('grooming', 'refresh'),
      );
    });

    test('distinguishes choices that share an id across prompts', () {
      expect(
        resolveObservation(
          'Hair, brows, and grooming',
          'I am not sure what suits me · Next step: Try brushing hair or brows into place and note what feels natural.',
        ),
        const ResolvedObservation('grooming', 'unsure'),
      );
    });

    test('returns null for text it cannot recognise', () {
      expect(resolveObservation('My own heading', 'Free text'), isNull);
      expect(
        resolveObservation('Symmetry cues', 'Something I typed myself'),
        isNull,
      );
      expect(resolveObservation('puffiness', 'not_a_choice'), isNull);
    });

    test('every legacy choice resolves to a prompt and choice that exist', () {
      for (final prompt in observationPrompts) {
        for (final choice in prompt.choiceIds) {
          expect(
            resolveObservation(prompt.id, choice),
            ResolvedObservation(prompt.id, choice),
          );
        }
      }
    });
  });

  test('every prompt and choice is translated in both languages', () {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      final l10n = lookupAppLocalizations(locale);
      for (final prompt in observationPrompts) {
        expect(l10n.observationTitle(prompt.id), isNot(prompt.id));
        for (final choice in prompt.choiceIds) {
          final (observation, nextStep) = l10n.observationChoice(
            prompt.id,
            choice,
          );
          expect(observation, isNot(choice));
          expect(nextStep, isNotEmpty);
        }
      }
    }
  });
}
