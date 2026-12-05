import 'package:get/get.dart';
import 'package:homeplus_express/features/store/domain/models/store_model.dart';
import 'package:homeplus_express/features/store/domain/services/store_service_interface.dart';

/// The selected delivering store (C-04). Listeners (home, catalog, search, later cart / checkout) reload on change
/// through [addListener] / GetBuilder.
class StoreController extends GetxController {
  final StoreServiceInterface storeService;
  StoreController({required this.storeService})
    : _store = storeService.getSelectedStore();

  SelectedStoreModel? _store;
  bool isResolving = false;

  /// Translation key of the last failure on the store screen, or the backend message.
  String? errorMessage;

  SelectedStoreModel? get selectedStore => _store;
  String? get storeId => _store?.id;
  bool get hasStore => _store != null;

  Future<void> selectStore(SelectedStoreModel? store) async {
    _store = store;
    update();
    await storeService.saveSelectedStore(store);
  }

  /// Returns true when a store was found and selected.
  Future<bool> useLocation() async {
    isResolving = true;
    errorMessage = null;
    update();
    final outcome = await storeService.resolveFromLocation();
    isResolving = false;
    switch (outcome.status) {
      case StoreResolveStatus.selected:
        await selectStore(outcome.store);
        return true;
      case StoreResolveStatus.denied:
        errorMessage = 'store_denied'.tr;
      case StoreResolveStatus.locationFailed:
        errorMessage = 'store_location_failed'.tr;
      case StoreResolveStatus.noServing:
        errorMessage = 'store_no_serving'.tr;
      case StoreResolveStatus.error:
        errorMessage = outcome.error?.isNetworkError == true
            ? 'common_offline'.tr
            : (outcome.error?.message ?? 'common_error'.tr);
    }
    update();
    return false;
  }

  // TODO(addresses, next batch): list the member's saved addresses with their `servingStore` and select one with
  // selectStore(SelectedStoreModel(id: …, name: …, orderableNow: …, opensAt: …, source: 'address')).
}
