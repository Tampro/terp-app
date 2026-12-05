import 'package:get/get.dart';
import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/features/language/domain/services/language_service_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';
import 'package:homeplus_express/util/material.dart';

class LanguageController extends GetxController {
  final LanguageServiceInterface languageService;
  final ApiClient apiClient;
  LanguageController({required this.languageService, required this.apiClient});

  late String languageCode = languageService.resolveLanguage(null);
  Locale get locale => Locale(languageCode);

  /// At start: the backend default applies only when the user never picked a language.
  Future<void> applyDefault(String? backendDefault) async {
    if (languageService.hasSavedLanguage()) return _apply(languageCode);
    await _apply(languageService.resolveLanguage(backendDefault));
  }

  Future<void> setLanguage(String code) async {
    if (!AppConstants.isSupportedLanguage(code)) return;
    await languageService.saveLanguage(code);
    await _apply(code);
  }

  Future<void> _apply(String code) async {
    languageCode = code;
    apiClient.languageCode = code;
    await Get.updateLocale(Locale(code));
    update();
  }
}
