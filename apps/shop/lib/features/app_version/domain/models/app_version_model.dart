/// What the app must do about its version (store-service `AppVersions.EUpdate`).
enum AppUpdate {
  /// Below minSupportedVersion: block the app until it is updated.
  required,

  /// Below latestVersion: offer the update, the customer may skip it.
  optional,

  /// Up to date, no policy (404 STO_043) or the check failed.
  none;

  static AppUpdate parse(Object? value) => switch (value?.toString()) {
    'REQUIRED' => AppUpdate.required,
    'OPTIONAL' => AppUpdate.optional,
    _ => AppUpdate.none,
  };
}

/// `PublicAppVersionDto` of GET /v1/public/shop/{slug}/app-versions/{appId}.
class AppVersionModel {
  final String? appId;
  final String? platform;
  final String? latestVersion;
  final String? minSupportedVersion;
  final String? storeUrl;
  final String? releaseNotes;
  final AppUpdate update;
  final bool forceUpdate;

  const AppVersionModel({
    this.appId,
    this.platform,
    this.latestVersion,
    this.minSupportedVersion,
    this.storeUrl,
    this.releaseNotes,
    this.update = AppUpdate.none,
    this.forceUpdate = false,
  });

  factory AppVersionModel.fromJson(Map<String, dynamic> json) {
    final update = AppUpdate.parse(json['update']);
    return AppVersionModel(
      appId: json['appId']?.toString(),
      platform: json['platform']?.toString(),
      latestVersion: json['latestVersion']?.toString(),
      minSupportedVersion: json['minSupportedVersion']?.toString(),
      storeUrl: json['storeUrl']?.toString(),
      releaseNotes: json['releaseNotes']?.toString(),
      // forceUpdate == (update == REQUIRED); either one blocks the app.
      update: json['forceUpdate'] == true ? AppUpdate.required : update,
      forceUpdate: json['forceUpdate'] == true || update == AppUpdate.required,
    );
  }
}
