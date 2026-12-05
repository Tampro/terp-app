import 'package:get/get.dart';
import 'package:homeplus_express/features/app_version/controllers/app_version_controller.dart';
import 'package:homeplus_express/features/app_version/domain/models/app_version_model.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/features/language/controllers/language_controller.dart';
import 'package:homeplus_express/features/splash/domain/models/public_settings_model.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/features/splash/domain/services/splash_service_interface.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/theme/theme_controller.dart';

class SplashController extends GetxController {
  final SplashServiceInterface splashService;
  SplashController({required this.splashService});

  PublicSettingsModel? settings;

  /// Settings (brand, default language) → version check (AP-06) → shop status (maintenance AP-07, store pause)
  /// → restore the session → dashboard. Only a REQUIRED update stops here; a backend failure never blocks the app
  /// (maintenance is shown by the dashboard, not here).
  Future<void> init() async {
    settings = await splashService.getPublicSettings();
    Get.find<ThemeController>().applyBrand(settings?.themeColor);
    // The backend `system.defaultLanguage` is the ERP staff default, not the
    // shop's: the app keeps the saved choice or falls back to ko (AQ-07).
    await Get.find<LanguageController>().applyDefault(null);
    final versions = Get.find<AppVersionController>();
    final policy = await versions.check();
    if (policy?.update == AppUpdate.required) {
      Get.offAllNamed(RouteHelper.getUpdateRequiredRoute());
      return;
    }
    await Get.find<StoreController>().refreshStatus();
    await Get.find<AuthController>().restore();
    Get.offAllNamed(RouteHelper.getDashboardRoute());
    if (policy != null) await versions.offerOptional(policy);
  }
}
