import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _readArb(String name) =>
    jsonDecode(File('lib/l10n/$name').readAsStringSync())
        as Map<String, dynamic>;

Set<String> _messageKeys(Map<String, dynamic> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

final _placeholder = RegExp(r'\{(\w+)[,}]');

void main() {
  final en = _readArb('app_en.arb');
  final ar = _readArb('app_ar.arb');

  test('app_en.arb and app_ar.arb have exactly the same keys', () {
    final enKeys = _messageKeys(en);
    final arKeys = _messageKeys(ar);
    expect(
      enKeys.difference(arKeys),
      isEmpty,
      reason: 'Keys missing from app_ar.arb',
    );
    expect(
      arKeys.difference(enKeys),
      isEmpty,
      reason: 'Keys missing from app_en.arb',
    );
  });

  test('every Arabic message is non-empty and uses the same placeholders', () {
    for (final key in _messageKeys(en)) {
      final enText = en[key] as String;
      final arText = ar[key] as String;
      expect(arText.trim(), isNotEmpty, reason: key);
      Set<String> names(String text) =>
          _placeholder.allMatches(text).map((m) => m.group(1)!).toSet();
      expect(names(arText), names(enText), reason: key);
    }
  });

  test('Arabic messages use Western digits only', () {
    final easternDigits = RegExp('[٠-٩۰-۹]');
    for (final key in _messageKeys(ar)) {
      expect(easternDigits.hasMatch(ar[key] as String), isFalse, reason: key);
    }
  });
}
