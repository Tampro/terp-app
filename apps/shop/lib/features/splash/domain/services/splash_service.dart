import 'package:homeplus_express/features/splash/domain/models/public_settings_model.dart';
import 'package:homeplus_express/features/splash/domain/repositories/splash_repository_interface.dart';
import 'package:homeplus_express/features/splash/domain/services/splash_service_interface.dart';

class SplashService implements SplashServiceInterface {
  final SplashRepositoryInterface splashRepository;
  SplashService({required this.splashRepository});

  @override
  Future<PublicSettingsModel?> getPublicSettings() async {
    final result = await splashRepository.getPublicSettings();
    return result.isSuccess ? result.data : null;
  }
}
