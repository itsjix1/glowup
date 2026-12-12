import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import 'package:glow_up/app/app_language.dart';
import 'package:glow_up/core/storage/plan_goals.dart';
import 'package:glow_up/data/habits.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/shared/l10n/content_text.dart';
import 'package:glow_up/shared/utils/date_labels.dart';
import 'package:glow_up/shared/utils/reminder_time.dart';

void main() {
  test(
    'habits, guides, categories and goals are translated in both locales',
    () {
      for (final locale in const [Locale('en'), Locale('ar')]) {
        final l10n = lookupAppLocalizations(locale);
        for (final habit in [...dailyHabits, ...weeklyHabits]) {
          expect(l10n.habitTitle(habit.id), isNot(habit.id));
          expect(l10n.habitTag(habit.id), isNot(habit.id));
        }
        for (final guide in libraryGuides) {
          final (title, subtitle, steps) = l10n.guideText(guide.id);
          expect(title, isNot(guide.id));
          expect(subtitle, isNotEmpty);
          expect(steps, isNotEmpty);
          expect(GuideCategories.filters, contains(guide.category));
        }
        for (final id in GuideCategories.filters) {
          expect(l10n.guideCategory(id), isNot(id));
        }
        for (final id in PlanGoals.all) {
          expect(l10n.goalLabel(id), isNot(id));
        }
      }
    },
  );

  group('resolveDeviceLocale', () {
    test('Arabic devices get Arabic, everything else English', () {
      expect(
        resolveDeviceLocale(const [Locale('ar', 'EG')]),
        const Locale('ar'),
      );
      expect(resolveDeviceLocale(const [Locale('ar')]), const Locale('ar'));
      expect(
        resolveDeviceLocale(const [Locale('fr', 'FR')]),
        const Locale('en'),
      );
      expect(
        resolveDeviceLocale(const [Locale('en', 'US'), Locale('ar')]),
        const Locale('en'),
      );
      expect(resolveDeviceLocale(null), const Locale('en'));
      expect(resolveDeviceLocale(const []), const Locale('en'));
    });
  });

  group('dates', () {
    setUpAll(() async {
      await initializeDateFormatting('en');
      await initializeDateFormatting('ar');
    });

    final date = DateTime(2026, 12, 12);

    test('English keeps the previous format', () {
      expect(fullDayLabel(date, 'en'), 'Saturday, December 12');
      expect(shortDate(date, 'en'), 'Dec 12, 2026');
      expect(chartWeekday(date, 'en'), 'S');
    });

    test('Arabic uses Arabic names', () {
      for (final text in [
        fullDayLabel(date, 'ar'),
        shortDate(date, 'ar'),
        chartWeekday(date, 'ar'),
      ]) {
        expect(RegExp('[A-Za-z]').hasMatch(text), isFalse, reason: text);
      }
    });

    test('Arabic chart weekdays are short day names', () {
      // 2026-12-07 is a Monday.
      expect(
        [
          for (var i = 0; i < 7; i++)
            chartWeekday(DateTime(2026, 12, 7 + i), 'ar'),
        ],
        ['اثنين', 'ثلاثاء', 'أربعاء', 'خميس', 'جمعة', 'سبت', 'أحد'],
      );
    });
  });

  group('reminder time', () {
    test('parses values saved by earlier versions', () {
      expect(parseReminder('8:00 AM'), const TimeOfDay(hour: 8, minute: 0));
      expect(parseReminder('12:15 AM'), const TimeOfDay(hour: 0, minute: 15));
      expect(parseReminder('12:30 PM'), const TimeOfDay(hour: 12, minute: 30));
      expect(parseReminder('9:05 PM'), const TimeOfDay(hour: 21, minute: 5));
      expect(parseReminder('08:00'), const TimeOfDay(hour: 8, minute: 0));
      expect(parseReminder('23:59'), const TimeOfDay(hour: 23, minute: 59));
    });

    test('returns null for unknown text', () {
      expect(parseReminder(null), isNull);
      expect(parseReminder('morning'), isNull);
      expect(parseReminder('25:00'), isNull);
      expect(parseReminder('13:00 PM'), isNull);
    });

    test('stores the same English format as before', () {
      const time = TimeOfDay(hour: 20, minute: 5);
      expect(reminderStorageValue(time, use24Hour: false), '8:05 PM');
      expect(reminderStorageValue(time, use24Hour: true), '20:05');
      expect(parseReminder(reminderStorageValue(time, use24Hour: false)), time);
    });
  });
}
