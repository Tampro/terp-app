import 'package:homeplus_express/features/language/domain/repositories/language_repository_interface.dart';
import 'package:homeplus_express/features/language/domain/services/language_service_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class LanguageService implements LanguageServiceInterface {
  final LanguageRepositoryInterface languageRepository;
  LanguageService({required this.languageRepository});

  @override
  String resolveLanguage(String? backendDefault) {
    final saved = languageRepository.getSavedLanguage();
    if (AppConstants.isSupportedLanguage(saved)) return saved!;
    final base = backendDefault?.split('-').first;
    if (AppConstants.isSupportedLanguage(base)) return base!;
    return AppConstants.defaultLanguage;
  }

  @override
  bool hasSavedLanguage() =>
      AppConstants.isSupportedLanguage(languageRepository.getSavedLanguage());

  @override
  Future<void> saveLanguage(String code) =>
      languageRepository.saveLanguage(code);
}
