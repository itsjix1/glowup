import 'package:intl/intl.dart';

/// Date labels formatted with intl for the given locale tag (for example
/// `Localizations.localeOf(context).toLanguageTag()`). Both supported locales
/// use Western digits.

/// Makes Arabic dates use Western digits (0-9), like the rest of the app.
/// Called once at startup, before the first date is formatted.
void useWesternDigits() => DateFormat.useNativeDigitsByDefaultFor('ar', false);

/// "Saturday, December 12" / "السبت، 12 ديسمبر".
String fullDayLabel(DateTime date, String locale) =>
    DateFormat.MMMMEEEEd(locale).format(date);

/// Arabic short day names by [DateTime.weekday] (1 = Monday).
const _arabicShortWeekdays = [
  'اثنين',
  'ثلاثاء',
  'أربعاء',
  'خميس',
  'جمعة',
  'سبت',
  'أحد',
];

/// Weekday under the weekly bars: one letter in English ("S"), a short day
/// name in Arabic ("سبت"), since single Arabic letters are ambiguous.
String chartWeekday(DateTime date, String locale) => locale.startsWith('ar')
    ? _arabicShortWeekdays[date.weekday - 1]
    : DateFormat.EEEEE(locale).format(date);

/// "Dec 12, 2026" / "12 ديسمبر 2026".
String shortDate(DateTime date, String locale) =>
    DateFormat.yMMMd(locale).format(date);
