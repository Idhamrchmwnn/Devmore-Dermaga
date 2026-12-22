import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, String> readMessages(String locale) {
  final file = File('lib/l10n/app_$locale.arb');
  final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  return {
    for (final entry in json.entries)
      if (!entry.key.startsWith('@')) entry.key: entry.value as String,
  };
}

void main() {
  test('English and Indonesian have the same messages', () {
    final english = readMessages('en');
    final indonesian = readMessages('id');

    expect(indonesian.keys.toSet(), english.keys.toSet());
    expect(english.values.where((text) => text.trim().isEmpty), isEmpty);
    expect(indonesian.values.where((text) => text.trim().isEmpty), isEmpty);
  });
}
