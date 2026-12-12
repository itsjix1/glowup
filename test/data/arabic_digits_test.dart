import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:glow_up/shared/utils/date_labels.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Arabic dates use Western digits only', () async {
    useWesternDigits();
    // Load the Arabic date data the same way the app does at runtime.
    await GlobalMaterialLocalizations.delegate.load(const Locale('ar'));

    final date = DateTime(2026, 12, 12);
    final easternDigits = RegExp('[٠-٩]');
    for (final text in [
      fullDayLabel(date, 'ar'),
      shortDate(date, 'ar'),
      chartWeekday(date, 'ar'),
    ]) {
      expect(easternDigits.hasMatch(text), isFalse, reason: text);
    }
    expect(shortDate(date, 'ar'), contains('2026'));
    expect(fullDayLabel(date, 'ar'), contains('12'));
  });
}
