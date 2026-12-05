import 'package:homeplus_express/features/app_version/domain/models/app_version_model.dart';

abstract class AppVersionServiceInterface {
  /// The running app's version (pubspec `version`, without the build number); null when unknown.
  Future<String?> getCurrentVersion();

  /// The update the app must show at start, or null to continue normally: up to date, no policy (404 STO_043),
  /// an unsupported platform, a network error or a slow backend never block the app.
  Future<AppVersionModel?> check();

  /// Whether the optional update of [policy] should still be offered (not dismissed for this latestVersion).
  bool shouldOffer(AppVersionModel policy);

  /// Remembers that the customer skipped [policy]'s latestVersion.
  Future<void> dismiss(AppVersionModel policy);
}
