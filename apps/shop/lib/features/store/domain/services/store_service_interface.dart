import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/store/domain/models/shop_status_model.dart';
import 'package:homeplus_express/features/store/domain/models/store_model.dart';

enum StoreResolveStatus { selected, denied, locationFailed, noServing, error }

class StoreResolveOutcome {
  final StoreResolveStatus status;
  final SelectedStoreModel? store;

  /// The failed call when [status] is [StoreResolveStatus.error].
  final ApiResult<dynamic>? error;

  const StoreResolveOutcome(this.status, {this.store, this.error});
}

abstract class StoreServiceInterface {
  SelectedStoreModel? getSelectedStore();
  Future<void> saveSelectedStore(SelectedStoreModel? store);

  /// Position once → `/resolve` → the delivering store (not saved: the controller saves it).
  Future<StoreResolveOutcome> resolveFromLocation();

  /// Maintenance and, with [storeId], the store's pause (AP-07 / G-07).
  Future<ApiResult<ShopStatusModel>> getStatus({String? storeId});
}
