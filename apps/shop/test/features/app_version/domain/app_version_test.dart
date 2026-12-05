import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/app_version/domain/models/app_version_model.dart';
import 'package:homeplus_express/features/app_version/domain/repositories/app_version_repository_interface.dart';
import 'package:homeplus_express/features/app_version/domain/services/app_version_service.dart';

/// AppVersionService.PublicAppVersionDto as the backend sends it.
Map<String, dynamic> _dto(String update) => {
  'appId': 'homeplus-express',
  'platform': 'ANDROID',
  'latestVersion': '1.4.0',
  'minSupportedVersion': '1.2.0',
  'storeUrl': 'https://play.google.com/store/apps/details?id=x',
  'releaseNotes': 'Bug fixes',
  'update': update,
  'forceUpdate': update == 'REQUIRED',
};

class _FakeRepo implements AppVersionRepositoryInterface {
  Future<ApiResult<AppVersionModel>> Function() answer;
  String? dismissed;
  String? sentPlatform;
  String? sentVersion;
  _FakeRepo(this.answer);

  @override
  Future<ApiResult<AppVersionModel>> getPolicy({
    required String platform,
    required String currentVersion,
  }) {
    sentPlatform = platform;
    sentVersion = currentVersion;
    return answer();
  }

  @override
  String? getDismissedVersion() => dismissed;

  @override
  Future<void> setDismissedVersion(String version) async => dismissed = version;
}

ApiResult<AppVersionModel> _ok(String update) =>
    ApiResult(statusCode: 200, data: AppVersionModel.fromJson(_dto(update)));

AppVersionService _service(_FakeRepo repo, {String? platform = 'ANDROID'}) =>
    AppVersionService(
      appVersionRepository: repo,
      platformSource: () => platform,
      versionSource: () async => '1.3.0',
      timeout: const Duration(milliseconds: 50),
    );

void main() {
  test('parses the DTO', () {
    final m = AppVersionModel.fromJson(_dto('OPTIONAL'));
    expect(m.update, AppUpdate.optional);
    expect(m.forceUpdate, isFalse);
    expect(m.latestVersion, '1.4.0');
    expect(m.storeUrl, startsWith('https://'));
    expect(AppVersionModel.fromJson(_dto('REQUIRED')).forceUpdate, isTrue);
    expect(AppVersionModel.fromJson({}).update, AppUpdate.none);
    expect(
      AppVersionModel.fromJson({'forceUpdate': true}).update,
      AppUpdate.required,
    );
  });

  test(
    'sends platform and current version; REQUIRED / OPTIONAL returned',
    () async {
      final repo = _FakeRepo(() async => _ok('REQUIRED'));
      final r = await _service(repo).check();
      expect(r?.update, AppUpdate.required);
      expect(repo.sentPlatform, 'ANDROID');
      expect(repo.sentVersion, '1.3.0');
      repo.answer = () async => _ok('OPTIONAL');
      expect((await _service(repo).check())?.update, AppUpdate.optional);
    },
  );

  test('NONE, 404 STO_043, network error and timeout → continue', () async {
    final repo = _FakeRepo(() async => _ok('NONE'));
    expect(await _service(repo).check(), isNull);
    repo.answer = () async =>
        const ApiResult(statusCode: 404, result: false, code: 'STO_043');
    expect(await _service(repo).check(), isNull);
    repo.answer = () async => const ApiResult.network();
    expect(await _service(repo).check(), isNull);
    repo.answer = () =>
        Future.delayed(const Duration(seconds: 1), () => _ok('REQUIRED'));
    expect(await _service(repo).check(), isNull);
    repo.answer = () async => throw Exception('boom');
    expect(await _service(repo).check(), isNull);
  });

  test('unsupported platform or unknown version skips the call', () async {
    final repo = _FakeRepo(() async => _ok('REQUIRED'));
    expect(await _service(repo, platform: null).check(), isNull);
    final noVersion = AppVersionService(
      appVersionRepository: repo,
      platformSource: () => 'IOS',
      versionSource: () async => throw Exception('no plugin'),
    );
    expect(await noVersion.check(), isNull);
    expect(repo.sentPlatform, isNull);
  });

  test('optional update is offered once per latestVersion', () async {
    final repo = _FakeRepo(() async => _ok('OPTIONAL'));
    final s = _service(repo);
    final p = AppVersionModel.fromJson(_dto('OPTIONAL'));
    expect(s.shouldOffer(p), isTrue);
    await s.dismiss(p);
    expect(repo.dismissed, '1.4.0');
    expect(s.shouldOffer(p), isFalse);
    final newer = AppVersionModel.fromJson({
      ..._dto('OPTIONAL'),
      'latestVersion': '1.5.0',
    });
    expect(s.shouldOffer(newer), isTrue);
    // A dismissed version never hides a required update.
    expect(s.shouldOffer(AppVersionModel.fromJson(_dto('REQUIRED'))), isTrue);
    expect(s.shouldOffer(AppVersionModel.fromJson(_dto('NONE'))), isFalse);
  });
}
