import 'package:homeplus_express/features/language/domain/repositories/language_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageRepository implements LanguageRepositoryInterface {
  final SharedPreferences sharedPreferences;
  LanguageRepository({required this.sharedPreferences});

  @override
  String? getSavedLanguage() =>
      sharedPreferences.getString(AppConstants.languageKey);

  @override
  Future<void> saveLanguage(String code) =>
      sharedPreferences.setString(AppConstants.languageKey, code);
}
