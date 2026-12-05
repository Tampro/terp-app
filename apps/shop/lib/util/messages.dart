import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// GetX translations loaded from assets/language/{code}.json.
class Messages extends Translations {
  final Map<String, Map<String, String>> languages;
  Messages({required this.languages});

  @override
  Map<String, Map<String, String>> get keys => languages;

  static Future<Map<String, Map<String, String>>> load() async {
    final result = <String, Map<String, String>>{};
    for (final language in AppConstants.languages) {
      final raw = await rootBundle.loadString(
        'assets/language/${language.code}.json',
      );
      final json = jsonDecode(raw) as Map<String, dynamic>;
      result[language.code] = json.map((k, v) => MapEntry(k, v.toString()));
    }
    return result;
  }
}
