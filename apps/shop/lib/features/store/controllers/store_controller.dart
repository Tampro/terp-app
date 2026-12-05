import 'package:get/get.dart';
import 'package:homeplus_express/features/store/domain/models/shop_status_model.dart';
import 'package:homeplus_express/features/store/domain/models/store_model.dart';
import 'package:homeplus_express/features/store/domain/services/store_service.dart';
import 'package:homeplus_express/features/store/domain/services/store_service_interface.dart';
import 'package:homeplus_express/util/material.dart';

/// The selected delivering store (C-04). Listeners (home, catalog, search, later cart / checkout) reload on change
/// through [addListener] / GetBuilder. Also holds the shop status (maintenance AP-07, the store's pause G-07), read at
/// splash, with every home load and when the app comes back to the foreground.
class StoreController extends GetxController with WidgetsBindingObserver {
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

  /// Last known maintenance; off until read (a failed read never blocks the shop).
  MaintenanceModel maintenance = MaintenanceModel.off;
  StoreStatusModel? storeStatus;
  bool isCheckingStatus = false;

  bool get underMaintenance => StoreService.showMaintenanceScreen(maintenance);
  bool get maintenanceAnnounced =>
      StoreService.showMaintenanceNotice(maintenance);

  /// The selected store's pause, null when it takes orders.
  PauseModel? get pause => StoreService.activePause(storeStatus, storeId);

  /// Cart increases and checkout are refused (ORD_032 / ORD_033).
  bool get ordersBlocked =>
      StoreService.ordersBlocked(maintenance, storeStatus, storeId);

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) refreshStatus();
  }

  Future<void> selectStore(SelectedStoreModel? store) async {
    _store = store;
    storeStatus = null;
    update();
    await storeService.saveSelectedStore(store);
    refreshStatus();
  }

  /// Reads `/status` (with the selected store). Keeps the last known status when the call fails.
  Future<void> refreshStatus() async {
    if (isCheckingStatus) return;
    isCheckingStatus = true;
    update();
    final storeId = this.storeId;
    final result = await storeService.getStatus(storeId: storeId);
    isCheckingStatus = false;
    if (result.isSuccess && result.data != null && storeId == this.storeId) {
      maintenance = result.data!.maintenance;
      storeStatus = result.data!.store;
    }
    update();
  }

  /// Status that came with the home (`maintenance`, `store`); null fields (older backend) leave it as is.
  void applyStatus(MaintenanceModel? maintenance, StoreStatusModel? store) {
    var changed = false;
    if (maintenance != null) {
      this.maintenance = maintenance;
      changed = true;
    }
    if (store != null && store.storeId == storeId) {
      storeStatus = store;
      changed = true;
    }
    if (changed) update();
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

  // Saved addresses select their `servingStore` through AddressController.chooseForShopping → selectStore(source: 'address').
}
