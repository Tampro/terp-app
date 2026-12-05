import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/store/domain/models/shop_status_model.dart';
import 'package:homeplus_express/features/store/domain/models/store_model.dart';
import 'package:homeplus_express/features/store/domain/repositories/store_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StoreRepository implements StoreRepositoryInterface {
  final ApiClient apiClient;
  final SharedPreferences sharedPreferences;
  StoreRepository({required this.apiClient, required this.sharedPreferences});

  @override
  Future<ApiResult<ResolveModel>> resolve(double lat, double lon) =>
      apiClient.getData(
        AppConstants.resolveStore,
        query: {'lat': lat.toStringAsFixed(6), 'lon': lon.toStringAsFixed(6)},
        auth: false,
        parse: (d) => d is Map<String, dynamic>
            ? ResolveModel.fromJson(d)
            : const ResolveModel(),
      );

  @override
  Future<ApiResult<ShopStatusModel>> getStatus({String? storeId}) =>
      apiClient.getData(
        AppConstants.shopStatus,
        query: {'storeId': storeId},
        auth: false,
        parse: (d) => d is Map<String, dynamic>
            ? ShopStatusModel.fromJson(d)
            : const ShopStatusModel(),
      );

  @override
  SelectedStoreModel? getSelectedStore() {
    final raw = sharedPreferences.getString(AppConstants.storeKey);
    if (raw == null) return null;
    try {
      return SelectedStoreModel.fromJson(jsonDecode(raw));
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveSelectedStore(SelectedStoreModel? store) => store == null
      ? sharedPreferences.remove(AppConstants.storeKey)
      : sharedPreferences.setString(
          AppConstants.storeKey,
          jsonEncode(store.toJson()),
        );
}

/// geolocator: high accuracy (GPS works without Google's network location), falls back to the last known fix.
class GeolocatorLocationProvider implements LocationProviderInterface {
  const GeolocatorLocationProvider();

  @override
  Future<PositionResult> currentPosition() async {
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return const PositionResult.denied();
      }
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          // Store resolution needs ~100 m; `high` triggers Google's accuracy dialog.
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 20),
          ),
        );
      } catch (_) {
        position = await Geolocator.getLastKnownPosition();
      }
      return position == null
          ? const PositionResult.unavailable()
          : PositionResult(position.latitude, position.longitude);
    } catch (_) {
      return const PositionResult.unavailable();
    }
  }
}
