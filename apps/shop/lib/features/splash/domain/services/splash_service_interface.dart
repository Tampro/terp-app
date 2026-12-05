import 'package:homeplus_express/features/splash/domain/models/public_settings_model.dart';

abstract class SplashServiceInterface {
  /// Settings, or null when the backend cannot be reached (the app starts with defaults).
  Future<PublicSettingsModel?> getPublicSettings();
}
