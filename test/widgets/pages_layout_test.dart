// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:glow_up/app/app_language.dart';
import 'package:glow_up/core/storage/local_store.dart';
import 'package:glow_up/l10n/app_localizations.dart';
import 'package:glow_up/main.dart';

const _screen = Size(360, 690);
const _textScale = 1.3;

String _dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Data that exercises the longest strings: a legacy goal, a reminder, habit
/// history, and journal entries in both the legacy and the new format.
Map<String, Object> _seed(String language) {
  final today = DateTime.now();
  return {
    'app_language': language,
    'plan_goal': 'Hair and style consistency',
    'plan_duration_days': 90,
    'plan_streak_days': 12,
    'reminder_time': '8:00 AM',
    'completed_habits_by_day': jsonEncode({
      _dayKey(today): ['am_water', 'am_posture', 'pm_prep'],
      _dayKey(today.subtract(const Duration(days: 1))): ['am_water'],
    }),
    'completed_weekly_habits': jsonEncode({}),
    'checkin_entries': jsonEncode([
      {
        'id': '2',
        'createdAt': today.toIso8601String(),
        'frontPath': '/missing/front.jpg',
        'sidePath': '/missing/side.jpg',
        'note': 'A fairly long note that should be truncated in the card.',
        'observations': {
          'face_shape': 'angular',
          'puffiness': 'tired',
          'style_fit': 'try_another',
        },
      },
      {
        'id': '1',
        'createdAt': today.subtract(const Duration(days: 20)).toIso8601String(),
        'frontPath': null,
        'sidePath': null,
        'note': 'Legacy entry',
        'observations': {
          'Symmetry cues':
              'I noticed small natural differences · Next step: Use a neutral pose; small differences are normal and need no correction.',
          'My own heading': 'Text that matches no known prompt',
        },
      },
    ]),
  };
}

Future<AppLocalizations> _pumpApp(WidgetTester tester, String language) async {
  tester.view.physicalSize = _screen;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = _textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  SharedPreferences.setMockInitialValues(_seed(language));
  final store = LocalStore();
  final controller = LanguageController(
    store: store,
    initial: await store.loadLanguage(),
  );
  await tester.pumpWidget(GlowUpApp(languageController: controller));
  await tester.pumpAndSettle();
  return AppLocalizations.of(tester.element(find.byType(NavigationBar)));
}

/// Scrolls the visible vertical list from top to bottom, pumping every step so
/// each part of the page is laid out and painted.
Future<void> _scrollThrough(WidgetTester tester) async {
  final finder = find
      .byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      )
      .hitTestable();
  final state = tester.state<ScrollableState>(finder.first);
  state.position.jumpTo(0);
  await tester.pumpAndSettle();
  while (state.position.pixels < state.position.maxScrollExtent) {
    state.position.jumpTo(
      math.min(state.position.pixels + 200, state.position.maxScrollExtent),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
  state.position.jumpTo(0);
  await tester.pumpAndSettle();
}

final _verticalList = find.byWidgetPredicate(
  (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
);

/// Scrolls the visible page until [finder] is on screen, then taps it.
Future<void> _scrollAndTap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: _verticalList.hitTestable().first,
  );
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

Future<void> _openTab(WidgetTester tester, int index) async {
  await tester.tap(find.byType(NavigationDestination).at(index));
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
}

void main() {
  for (final language in const ['en', 'ar']) {
    group('[$language] 360x690, text scale $_textScale', () {
      testWidgets('uses the expected direction', (tester) async {
        await _pumpApp(tester, language);
        final direction = Directionality.of(
          tester.element(find.byType(NavigationBar)),
        );
        expect(
          direction,
          language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );
      });

      testWidgets('Today page has no overflow', (tester) async {
        final l10n = await _pumpApp(tester, language);
        expect(find.text(l10n.todayRhythmLabel), findsOneWidget);
        await _scrollThrough(tester);
      });

      testWidgets('Check-In page has no overflow', (tester) async {
        final l10n = await _pumpApp(tester, language);
        await _openTab(tester, 1);
        expect(find.text(l10n.checkInTitle), findsOneWidget);
        await _scrollThrough(tester);
      });

      testWidgets('Library page and guide dialog have no overflow', (
        tester,
      ) async {
        final l10n = await _pumpApp(tester, language);
        await _openTab(tester, 2);
        expect(find.text(l10n.libraryTitle), findsWidgets);
        await _scrollThrough(tester);
        await tester.tap(find.byIcon(Icons.play_circle_outline).first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text(l10n.guideTimerStart), findsOneWidget);
      });

      testWidgets('Progress page and journal dialog have no overflow', (
        tester,
      ) async {
        final l10n = await _pumpApp(tester, language);
        await _openTab(tester, 3);
        expect(find.text(l10n.progressTitle), findsOneWidget);
        await _scrollThrough(tester);

        await _scrollAndTap(tester, find.text('Legacy entry'));
        // The recognised legacy observation is shown translated; the unknown
        // one is shown exactly as it was saved.
        expect(
          find.textContaining(l10n.obsSymmetrySmallDifferences),
          findsOneWidget,
        );
        expect(
          find.textContaining('Text that matches no known prompt'),
          findsOneWidget,
        );
      });

      testWidgets('Profile page, language sheet and account sheet have no '
          'overflow', (tester) async {
        final l10n = await _pumpApp(tester, language);
        await _openTab(tester, 4);
        expect(find.text(l10n.profileTitle), findsOneWidget);
        await _scrollThrough(tester);

        await _scrollAndTap(tester, find.byIcon(Icons.translate));
        expect(find.text(l10n.profileLanguageSheetTitle), findsOneWidget);
        Navigator.of(
          tester.element(find.text(l10n.profileLanguageSheetTitle)),
        ).pop();
        await tester.pumpAndSettle();

        await _scrollAndTap(tester, find.byIcon(Icons.mail_outline).first);
        expect(find.text(l10n.accountLocalModeNote), findsOneWidget);
      });
    });
  }

  testWidgets('follows an Arabic device when the setting is System', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('ar', 'EG')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final l10n = await _pumpApp(tester, 'system');
    expect(
      find.text(lookupAppLocalizations(const Locale('ar')).navToday),
      findsOneWidget,
    );
    expect(l10n, isNotNull);
  });

  testWidgets('follows a non-Arabic device with English', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await _pumpApp(tester, 'system');
    expect(find.text('Today'), findsOneWidget);
  });

  testWidgets(
    'changing the language updates the app immediately and is saved',
    (tester) async {
      await _pumpApp(tester, 'en');
      await _openTab(tester, 4);
      await _scrollAndTap(tester, find.byIcon(Icons.translate));
      await tester.tap(find.text('العربية').last);
      await tester.pumpAndSettle();

      final ar = lookupAppLocalizations(const Locale('ar'));
      expect(find.text(ar.navToday), findsOneWidget);
      expect(find.text(ar.profileLanguageTitle), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(NavigationBar))),
        TextDirection.rtl,
      );
      expect(await LocalStore().loadLanguage(), 'ar');
    },
  );
}
