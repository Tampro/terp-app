abstract class LanguageServiceInterface {
  /// Saved pick → backend default → Korean.
  String resolveLanguage(String? backendDefault);
  bool hasSavedLanguage();
  Future<void> saveLanguage(String code);
}
