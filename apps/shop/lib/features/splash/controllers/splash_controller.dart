import 'package:get/get.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/features/language/controllers/language_controller.dart';
import 'package:homeplus_express/features/splash/domain/models/public_settings_model.dart';
import 'package:homeplus_express/features/splash/domain/services/splash_service_interface.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/theme/theme_controller.dart';

class SplashController extends GetxController {
  final SplashServiceInterface splashService;
  SplashController({required this.splashService});

  PublicSettingsModel? settings;

  /// Settings (brand, default language) → restore the session → dashboard. Never blocks on a backend failure.
  Future<void> init() async {
    settings = await splashService.getPublicSettings();
    Get.find<ThemeController>().applyBrand(settings?.themeColor);
    // The backend `system.defaultLanguage` is the ERP staff default, not the
    // shop's: the app keeps the saved choice or falls back to ko (AQ-07).
    await Get.find<LanguageController>().applyDefault(null);
    await Get.find<AuthController>().restore();
    Get.offAllNamed(RouteHelper.getDashboardRoute());
  }
}
