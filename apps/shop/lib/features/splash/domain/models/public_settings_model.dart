/// Subset of `/v1/settings/public` (iam PublicSettings) the app uses. All fields optional.
class PublicSettingsModel {
  final String? themeColor;
  final String? themeMode;
  final String? titleText;
  final String? logoLightUrl;
  final String? logoDarkUrl;
  final String? defaultLanguage;

  const PublicSettingsModel({
    this.themeColor,
    this.themeMode,
    this.titleText,
    this.logoLightUrl,
    this.logoDarkUrl,
    this.defaultLanguage,
  });

  factory PublicSettingsModel.fromJson(Map<String, dynamic> json) {
    final brand = json['brand'] is Map<String, dynamic>
        ? json['brand'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final system = json['system'] is Map<String, dynamic>
        ? json['system'] as Map<String, dynamic>
        : const <String, dynamic>{};
    return PublicSettingsModel(
      themeColor: brand['themeColor'] as String?,
      themeMode: brand['themeMode'] as String?,
      titleText: brand['titleText'] as String?,
      logoLightUrl: brand['logoLightUrl'] as String?,
      logoDarkUrl: brand['logoDarkUrl'] as String?,
      defaultLanguage: system['defaultLanguage'] as String?,
    );
  }
}
