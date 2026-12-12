import 'package:intl/intl.dart';

/// Date labels formatted with intl for the given locale tag (for example
/// `Localizations.localeOf(context).toLanguageTag()`). Both supported locales
/// use Western digits.

/// "Saturday, December 12" / "السبت، 12 ديسمبر".
String fullDayLabel(DateTime date, String locale) =>
    DateFormat.MMMMEEEEd(locale).format(date);

/// One-letter weekday used under the weekly bars: "S" / "س".
String narrowWeekday(DateTime date, String locale) =>
    DateFormat.EEEEE(locale).format(date);

/// "Dec 12, 2026" / "12 ديسمبر 2026".
String shortDate(DateTime date, String locale) =>
    DateFormat.yMMMd(locale).format(date);
