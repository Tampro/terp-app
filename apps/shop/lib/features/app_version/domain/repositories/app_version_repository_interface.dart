import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/app_version/domain/models/app_version_model.dart';

abstract class AppVersionRepositoryInterface {
  /// The version policy of this app for [platform] (ANDROID / IOS), decided for [currentVersion]. No token.
  Future<ApiResult<AppVersionModel>> getPolicy({
    required String platform,
    required String currentVersion,
  });

  /// The latestVersion whose optional update the customer dismissed, if any.
  String? getDismissedVersion();
  Future<void> setDismissedVersion(String version);
}
