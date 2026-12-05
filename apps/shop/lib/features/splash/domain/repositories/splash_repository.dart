import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/splash/domain/models/public_settings_model.dart';
import 'package:homeplus_express/features/splash/domain/repositories/splash_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class SplashRepository implements SplashRepositoryInterface {
  final ApiClient apiClient;
  SplashRepository({required this.apiClient});

  @override
  Future<ApiResult<PublicSettingsModel>> getPublicSettings() =>
      apiClient.getData(
        AppConstants.publicSettings,
        auth: false,
        parse: (d) => PublicSettingsModel.fromJson(d as Map<String, dynamic>),
      );
}
