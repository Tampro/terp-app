import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/util/app_constants.dart';

Map<String, dynamic> _load(String code) =>
    jsonDecode(File('assets/language/$code.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  test('ko, en and vi have the same keys and no empty value', () {
    final ko = _load('ko');
    for (final language in AppConstants.languages) {
      final other = _load(language.code);
      expect(
        other.keys.toSet(),
        ko.keys.toSet(),
        reason: '${language.code}.json keys differ from ko.json',
      );
      for (final entry in other.entries) {
        expect(
          (entry.value as String).trim(),
          isNotEmpty,
          reason: '${language.code}.${entry.key}',
        );
      }
    }
  });

  test('every .tr key used in lib exists in ko.json', () {
    final ko = _load('ko');
    final used = <String>{};
    final pattern = RegExp(r"'([a-z0-9_]+)'\.tr(Params)?\b");
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is File && file.path.endsWith('.dart')) {
        used.addAll(
          pattern.allMatches(file.readAsStringSync()).map((m) => m.group(1)!),
        );
      }
    }
    expect(used.difference(ko.keys.toSet()), isEmpty);
  });
}
