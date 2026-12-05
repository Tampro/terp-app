import 'package:flutter/foundation.dart';
import 'package:homeplus_express/features/app_version/domain/models/app_version_model.dart';
import 'package:homeplus_express/features/app_version/domain/repositories/app_version_repository_interface.dart';
import 'package:homeplus_express/features/app_version/domain/services/app_version_service_interface.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// AP-06: asks the backend at start whether this build must or may update.
class AppVersionService implements AppVersionServiceInterface {
  final AppVersionRepositoryInterface appVersionRepository;

  /// ANDROID / IOS, or null on a platform the backend has no policy for.
  final String? platform;
  final Future<String?> Function() versionSource;

  /// The splash waits at most this long for the answer.
  final Duration timeout;

  AppVersionService({
    required this.appVersionRepository,
    String? Function() platformSource = currentPlatform,
    Future<String?> Function()? versionSource,
    this.timeout = const Duration(seconds: 5),
  }) : platform = platformSource(),
       versionSource = versionSource ?? _packageVersion;

  static String? currentPlatform() {
    if (kIsWeb) return null;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'ANDROID',
      TargetPlatform.iOS => 'IOS',
      _ => null,
    };
  }

  static Future<String?> _packageVersion() async =>
      (await PackageInfo.fromPlatform()).version;

  String? _version;

  @override
  Future<String?> getCurrentVersion() async {
    if (_version != null) return _version;
    try {
      final v = (await versionSource())?.trim();
      _version = (v == null || v.isEmpty) ? null : v;
    } catch (_) {
      _version = null;
    }
    return _version;
  }

  @override
  Future<AppVersionModel?> check() async {
    final os = platform;
    final version = await getCurrentVersion();
    if (os == null || version == null) return null;
    try {
      final r = await appVersionRepository
          .getPolicy(platform: os, currentVersion: version)
          .timeout(timeout);
      final policy = r.data;
      if (!r.isSuccess || policy == null) return null;
      return policy.update == AppUpdate.none ? null : policy;
    } catch (_) {
      return null;
    }
  }

  @override
  bool shouldOffer(AppVersionModel policy) {
    if (policy.update == AppUpdate.required) return true;
    if (policy.update != AppUpdate.optional) return false;
    final latest = policy.latestVersion;
    return latest == null ||
        appVersionRepository.getDismissedVersion() != latest;
  }

  @override
  Future<void> dismiss(AppVersionModel policy) async {
    final latest = policy.latestVersion;
    if (latest != null) await appVersionRepository.setDismissedVersion(latest);
  }
}
