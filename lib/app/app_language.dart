import 'package:flutter/widgets.dart';

import 'package:glow_up/core/storage/local_store.dart';

const supportedAppLocales = <Locale>[Locale('en'), Locale('ar')];

/// "Follow the device": Arabic when the device's primary language is Arabic,
/// English otherwise.
Locale resolveDeviceLocale(List<Locale>? deviceLocales) {
  final primary = (deviceLocales == null || deviceLocales.isEmpty)
      ? null
      : deviceLocales.first;
  return primary?.languageCode == 'ar'
      ? const Locale('ar')
      : const Locale('en');
}

/// Holds the language preference ('system', 'en' or 'ar') and persists it.
class LanguageController extends ValueNotifier<String> {
  final LocalStore store;
  LanguageController({required this.store, String initial = 'system'})
    : super(LocalStore.languageValues.contains(initial) ? initial : 'system');

  /// The locale forced by the preference, or null to follow the device.
  Locale? get locale => value == 'system' ? null : Locale(value);

  Future<void> setLanguage(String language) async {
    if (!LocalStore.languageValues.contains(language)) return;
    value = language;
    await store.saveLanguage(language);
  }
}
