import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:glow_up/core/storage/local_store.dart';

void main() {
  final morning = DateTime(2026, 12, 12, 8);
  final evening = DateTime(2026, 12, 12, 21, 30);
  final nextDay = DateTime(2026, 12, 13, 7);

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('celebrates only the first time on a calendar day', () async {
    final store = LocalStore();
    expect(await store.claimDailyCelebration(morning), isTrue);
    // Unchecking and re-checking a habit later the same day.
    expect(await store.claimDailyCelebration(morning), isFalse);
    expect(await store.claimDailyCelebration(evening), isFalse);
  });

  test('the rule holds after an app restart', () async {
    expect(await LocalStore().claimDailyCelebration(morning), isTrue);
    // A new store reads the saved date, as after restarting the app.
    expect(await LocalStore().claimDailyCelebration(evening), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('last_celebration_date'), '2026-12-12');
  });

  test('celebrates again on the next calendar day', () async {
    final store = LocalStore();
    expect(await store.claimDailyCelebration(morning), isTrue);
    expect(await store.claimDailyCelebration(nextDay), isTrue);
    expect(await store.claimDailyCelebration(nextDay), isFalse);
  });
}
