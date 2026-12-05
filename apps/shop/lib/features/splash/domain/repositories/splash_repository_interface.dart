import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/splash/domain/models/public_settings_model.dart';

abstract class SplashRepositoryInterface {
  Future<ApiResult<PublicSettingsModel>> getPublicSettings();
}
