import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/preferences/domain/models/preferences_model.dart';
import 'package:homeplus_express/features/preferences/domain/repositories/preferences_repository_interface.dart';
import 'package:homeplus_express/features/preferences/domain/services/preferences_service.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// PreferenceService.PreferencesDto.
const _prefs = {
  'pushOrder': true,
  'marketingAgreed': true,
  'marketingAgreedAt': '2026-12-01T01:00:00Z',
  'pushMarketing': true,
  'pushMarketingAt': '2026-12-02T01:00:00Z',
  'marketingVersion': '2026-11',
};

/// PreferenceService.ConsentHistoryDto list, newest first.
const _history = [
  {
    'id': '12',
    'channel': 'PUSH',
    'agreed': false,
    'termsVersion': '2026-11',
    'source': 'APP',
    'changedAt': '2026-12-03T01:00:00Z',
  },
  {
    'id': '3',
    'channel': 'MARKETING',
    'agreed': true,
    'termsVersion': '2026-11',
    'source': 'JOIN',
    'changedAt': '2026-11-20T01:00:00Z',
  },
];

class _Repo implements PreferencesRepositoryInterface {
  PreferencesUpdate? sent;
  @override
  Future<ApiResult<PreferencesModel>> getPreferences() async =>
      ApiResult(statusCode: 200, data: PreferencesModel.fromJson(_prefs));
  @override
  Future<ApiResult<List<ConsentHistoryModel>>> getHistory() async =>
      const ApiResult(statusCode: 200, data: []);
  @override
  Future<ApiResult<PreferencesModel>> updatePreferences(
    PreferencesUpdate body,
  ) async {
    sent = body;
    return const ApiResult(statusCode: 200, data: PreferencesModel());
  }
}

void main() {
  test('parses preferences and history', () {
    final p = PreferencesModel.fromJson(_prefs);
    expect(p.pushOrder, isTrue);
    expect(p.marketingAgreed, isTrue);
    expect(p.pushMarketing, isTrue);
    expect(p.marketingVersion, '2026-11');
    expect(PreferencesModel.fromJson({}).pushOrder, isTrue);

    final h = [for (final e in _history) ConsentHistoryModel.fromJson(e)];
    expect(h.first.channel, ConsentChannel.push);
    expect(h.first.agreed, isFalse);
    expect(h.first.source, ConsentSource.app);
    expect(h.last.channel, ConsentChannel.marketing);
    expect(h.last.source, ConsentSource.join);
    expect(ConsentSource.parse('MIGRATION'), ConsentSource.migration);
    expect(ConsentSource.parse('WEB'), ConsentSource.web);
    expect(ConsentSource.parse('X'), ConsentSource.unknown);
  });

  test('turning consent off also turns ad push off', () {
    final s = PreferencesService(preferencesRepository: _Repo());
    final p = PreferencesModel.fromJson(_prefs);
    final off = s.withMarketing(p, false);
    expect(off.marketingAgreed, isFalse);
    expect(off.pushMarketing, isFalse);
    // Turning consent back on does not switch push on by itself.
    expect(s.withMarketing(off, true).pushMarketing, isFalse);
  });

  test('ad push needs consent', () {
    final s = PreferencesService(preferencesRepository: _Repo());
    const none = PreferencesModel();
    expect(s.withPushMarketing(none, true), isNull);
    expect(s.withPushMarketing(none, false)?.pushMarketing, isFalse);
    final agreed = none.copyWith(marketingAgreed: true);
    expect(s.withPushMarketing(agreed, true)?.pushMarketing, isTrue);
  });

  test('PUT body: pushOrder true, source APP, marketing version', () async {
    final repo = _Repo();
    final s = PreferencesService(preferencesRepository: repo);
    await s.save(
      const PreferencesModel(marketingAgreed: false, pushMarketing: true),
    );
    expect(repo.sent!.toJson(), {
      'pushOrder': true,
      'marketingAgreed': false,
      'pushMarketing': false, // never push without consent (MEM_011)
      'marketingVersion': AppConstants.marketingVersion,
      'source': 'APP',
    });
    expect(AppConstants.marketingVersion.length, lessThanOrEqualTo(20));
  });

  test('channel and source label keys exist in ko/en/vi', () {
    for (final lang in ['ko', 'en', 'vi']) {
      final map = jsonDecode(
        File('assets/language/$lang.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      for (final k in [
        for (final c in ConsentChannel.values) c.labelKey,
        for (final s in ConsentSource.values) s.labelKey,
      ]) {
        expect(map.containsKey(k), isTrue, reason: '$lang: $k');
      }
    }
  });
}
