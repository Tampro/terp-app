import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/store/domain/models/shop_status_model.dart';
import 'package:homeplus_express/features/store/domain/models/store_model.dart';

abstract class StoreRepositoryInterface {
  Future<ApiResult<ResolveModel>> resolve(double lat, double lon);
  Future<ApiResult<ShopStatusModel>> getStatus({String? storeId});
  SelectedStoreModel? getSelectedStore();
  Future<void> saveSelectedStore(SelectedStoreModel? store);
}

/// The phone's position, asked once; never stored by the app.
abstract class LocationProviderInterface {
  Future<PositionResult> currentPosition();
}
