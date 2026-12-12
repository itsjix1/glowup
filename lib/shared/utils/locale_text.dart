import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' show Bidi;

/// True when the interface is in a script where Latin typography rules
/// (letter spacing, upper-casing) must not be applied.
bool usesArabicScript(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar';

/// Letter spacing breaks Arabic letter joining, so it is 0 for Arabic.
double trackingFor(BuildContext context, double value) =>
    usesArabicScript(context) ? 0 : value;

/// Upper-cases generated (non-translated) labels such as dates, only for
/// Latin-script locales.
String latinUpperCase(BuildContext context, String text) =>
    usesArabicScript(context) ? text : text.toUpperCase();

/// Direction of user-written [text] judged from its own content, so an
/// English note reads left to right in the Arabic interface and the other way
/// round. Null for empty text, meaning the surrounding direction applies.
TextDirection? contentDirection(String text) {
  if (text.trim().isEmpty) return null;
  return Bidi.detectRtlDirectionality(text)
      ? TextDirection.rtl
      : TextDirection.ltr;
}
