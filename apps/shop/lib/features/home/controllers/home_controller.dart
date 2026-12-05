import 'package:get/get.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/home/domain/models/home_model.dart';
import 'package:homeplus_express/features/home/domain/services/home_service_interface.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';

class HomeController extends GetxController {
  final HomeServiceInterface homeService;
  final StoreController storeController;
  HomeController({required this.homeService, required this.storeController});

  HomeModel? home;
  ApiResult<dynamic>? error;
  bool isLoading = false;

  String? _storeId;
  void Function()? _removeStoreListener;

  @override
  void onInit() {
    super.onInit();
    _storeId = storeController.storeId;
    // Theme items and prices are per store: reload when it changes.
    _removeStoreListener = storeController.addListener(() {
      if (storeController.storeId == _storeId) return;
      _storeId = storeController.storeId;
      getHome();
    });
    getHome();
  }

  @override
  void onClose() {
    _removeStoreListener?.call();
    super.onClose();
  }

  Future<void> getHome() async {
    isLoading = true;
    update();
    final storeId = _storeId;
    final result = await homeService.getHome(storeId: storeId);
    // A newer call (store changed meanwhile) owns the state.
    if (storeId != _storeId) return;
    if (result.isSuccess) {
      home = result.data ?? const HomeModel();
      error = null;
      storeController.applyStatus(home!.maintenance, home!.store);
    } else {
      error = result;
    }
    isLoading = false;
    update();
  }
}
