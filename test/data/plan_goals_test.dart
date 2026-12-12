import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:glow_up/core/storage/local_store.dart';
import 'package:glow_up/core/storage/plan_goals.dart';

void main() {
  group('PlanGoals.normalize', () {
    test('maps every legacy English value to its id', () {
      expect(PlanGoals.normalize('Clearer skin'), PlanGoals.clearSkin);
      expect(
        PlanGoals.normalize('Reduce morning puffiness'),
        PlanGoals.reducePuffiness,
      );
      expect(PlanGoals.normalize('Better posture'), PlanGoals.betterPosture);
      expect(
        PlanGoals.normalize('Hair and style consistency'),
        PlanGoals.hairStyle,
      );
    });

    test('keeps ids as they are', () {
      for (final id in PlanGoals.all) {
        expect(PlanGoals.normalize(id), id);
      }
    });

    test(
      'falls back to the default for removed, unknown or missing values',
      () {
        expect(PlanGoals.normalize('Feel more energized'), PlanGoals.defaultId);
        expect(PlanGoals.normalize('something else'), PlanGoals.defaultId);
        expect(PlanGoals.normalize(''), PlanGoals.defaultId);
        expect(PlanGoals.normalize(null), PlanGoals.defaultId);
        expect(PlanGoals.normalize(42), PlanGoals.defaultId);
      },
    );

    test('cloud value is the legacy English label for ids and labels', () {
      expect(PlanGoals.toCloud(PlanGoals.betterPosture), 'Better posture');
      expect(PlanGoals.toCloud('Better posture'), 'Better posture');
      expect(PlanGoals.toCloud(null), 'Clearer skin');
    });
  });

  group('LocalStore goal storage', () {
    test('an existing user with an English goal keeps that goal', () async {
      SharedPreferences.setMockInitialValues({
        'plan_goal': 'Hair and style consistency',
      });
      expect(await LocalStore().loadGoal(), PlanGoals.hairStyle);
    });

    test('new saves store the id under the same key', () async {
      SharedPreferences.setMockInitialValues({});
      await LocalStore().saveGoal(PlanGoals.reducePuffiness);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('plan_goal'), PlanGoals.reducePuffiness);
      expect(await LocalStore().loadGoal(), PlanGoals.reducePuffiness);
    });

    test(
      'sync row sends the value allowed by the Supabase constraint',
      () async {
        SharedPreferences.setMockInitialValues({
          'plan_goal': PlanGoals.betterPosture,
        });
        final row = await LocalStore().buildPlanSyncRow('user-1');
        expect(row['goal'], 'Better posture');
      },
    );

    test(
      'cloud state with either an English label or an id is stored as id',
      () async {
        for (final remoteGoal in [
          'Reduce morning puffiness',
          'reduce_puffiness',
        ]) {
          SharedPreferences.setMockInitialValues({});
          await LocalStore().applyMergedCloudState({
            'duration_days': 60,
            'goal': remoteGoal,
            'streak_days': 0,
            'reminder_time': null,
            'updated_at': '2026-12-01T00:00:00.000Z',
          }, const []);
          final prefs = await SharedPreferences.getInstance();
          expect(prefs.getString('plan_goal'), PlanGoals.reducePuffiness);
        }
      },
    );

    test('cloud state without a usable goal does not throw', () async {
      SharedPreferences.setMockInitialValues({});
      await LocalStore().applyMergedCloudState({
        'duration_days': 30,
        'goal': null,
        'streak_days': 0,
        'reminder_time': null,
        'updated_at': '2026-12-01T00:00:00.000Z',
      }, const []);
      expect(await LocalStore().loadGoal(), PlanGoals.defaultId);
    });
  });

  group('LocalStore language preference', () {
    test('defaults to system and ignores unknown values', () async {
      SharedPreferences.setMockInitialValues({'app_language': 'fr'});
      expect(await LocalStore().loadLanguage(), 'system');
    });

    test('round-trips en and ar', () async {
      SharedPreferences.setMockInitialValues({});
      await LocalStore().saveLanguage('ar');
      expect(await LocalStore().loadLanguage(), 'ar');
      await LocalStore().saveLanguage('en');
      expect(await LocalStore().loadLanguage(), 'en');
    });

    test('does not mark sync as pending', () async {
      SharedPreferences.setMockInitialValues({});
      await LocalStore().saveLanguage('ar');
      expect(await LocalStore().syncPending, isFalse);
    });
  });

  test('old journal JSON still loads', () async {
    SharedPreferences.setMockInitialValues({
      'checkin_entries': jsonEncode([
        {
          'id': '1',
          'createdAt': '2026-11-01T09:00:00.000',
          'frontPath': null,
          'sidePath': null,
          'note': 'Old note',
          'observations': {
            'Symmetry cues':
                'The relaxed view felt balanced · Next step: Keep the camera level and compare similar lighting next time.',
          },
        },
      ]),
    });
    final entries = await LocalStore().loadEntries();
    expect(entries.single.note, 'Old note');
    expect(entries.single.observations.keys.single, 'Symmetry cues');
  });
}
