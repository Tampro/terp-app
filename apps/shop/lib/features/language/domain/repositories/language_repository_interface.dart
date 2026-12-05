abstract class LanguageRepositoryInterface {
  /// The user's own pick, or null when they never chose.
  String? getSavedLanguage();
  Future<void> saveLanguage(String code);
}
