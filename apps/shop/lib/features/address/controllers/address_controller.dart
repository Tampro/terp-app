import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/address/domain/models/address_model.dart';
import 'package:homeplus_express/features/address/domain/services/address_service_interface.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';

/// C-04 the member's delivery addresses (member-service): default first, the store serving each one. Choosing an
/// address selects its serving store.
class AddressController extends GetxController {
  final AddressServiceInterface addressService;
  final StoreController storeController;
  AddressController({
    required this.addressService,
    required this.storeController,
  });

  /// null until loaded.
  List<AddressModel>? addresses;
  bool isLoading = false;
  bool isSaving = false;
  bool isLocating = false;
  ApiResult<dynamic>? error;

  AddressModel? byId(String? id) =>
      addresses?.firstWhereOrNull((a) => a.id == id);

  AddressModel? get defaultAddress =>
      addresses?.firstWhereOrNull((a) => a.isDefault) ?? addresses?.firstOrNull;

  Future<void> getAddresses() async {
    isLoading = true;
    error = null;
    update();
    final result = await addressService.getList();
    isLoading = false;
    if (result.isSuccess) {
      addresses = result.data ?? const [];
    } else {
      error = result;
    }
    update();
  }

  Map<AddressField, String> validate(AddressDraft draft) =>
      addressService.validate(draft);

  /// Returns true when saved (the list is reloaded).
  Future<bool> save(String? id, AddressDraft draft) async {
    if (validate(draft).isNotEmpty || isSaving) return false;
    isSaving = true;
    update();
    final result = await addressService.save(id, draft);
    isSaving = false;
    update();
    if (!result.isSuccess) {
      ApiChecker.checkApi(result);
      return false;
    }
    await getAddresses();
    return true;
  }

  Future<void> delete(AddressModel address) =>
      _act(address.id, (id) => addressService.delete(id));

  Future<void> makeDefault(AddressModel address) =>
      _act(address.id, (id) => addressService.makeDefault(id));

  Future<void> _act(
    String? id,
    Future<ApiResult<dynamic>> Function(String id) call,
  ) async {
    if (id == null) return;
    final result = await call(id);
    if (!result.isSuccess) ApiChecker.checkApi(result);
    await getAddresses();
  }

  /// Fills the draft's position from the phone; returns the failure message key, or null when it worked.
  Future<String?> locate(AddressDraft draft) async {
    isLocating = true;
    update();
    final p = await addressService.currentPosition();
    isLocating = false;
    String? problem;
    if (p.denied) {
      problem = 'store_denied';
    } else if (!p.hasFix) {
      problem = 'store_location_failed';
    } else {
      draft
        ..lat = p.lat
        ..lon = p.lon;
    }
    update();
    return problem;
  }

  /// Shops from the store serving [address]. Returns false (with a message) when no store delivers there.
  Future<bool> chooseForShopping(AddressModel address) async {
    final store = address.toSelectedStore();
    if (store == null) {
      showCustomSnackBar('addr_not_served'.tr);
      return false;
    }
    await storeController.selectStore(store);
    return true;
  }
}
