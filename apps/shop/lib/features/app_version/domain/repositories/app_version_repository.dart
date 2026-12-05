import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/app_version/domain/models/app_version_model.dart';
import 'package:homeplus_express/features/app_version/domain/repositories/app_version_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppVersionRepository implements AppVersionRepositoryInterface {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  AppVersionRepository({
    required this.apiClient,
    required this.sharedPreferences,
  });

  @override
  Future<ApiResult<AppVersionModel>> getPolicy({
    required String platform,
    required String currentVersion,
  }) => apiClient.getData(
    AppConstants.appVersionPolicy(AppConstants.appId),
    query: {'platform': platform, 'currentVersion': currentVersion},
    auth: false,
    parse: (d) => d is Map<String, dynamic>
        ? AppVersionModel.fromJson(d)
        : const AppVersionModel(),
  );

  /// Not sensitive (a public version number), so SharedPreferences is fine.
  @override
  String? getDismissedVersion() =>
      sharedPreferences.getString(AppConstants.dismissedVersionKey);

  @override
  Future<void> setDismissedVersion(String version) =>
      sharedPreferences.setString(AppConstants.dismissedVersionKey, version);
}
