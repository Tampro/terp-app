import 'package:get/get.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/home/domain/models/home_model.dart';
import 'package:homeplus_express/features/home/domain/services/home_service_interface.dart';

class HomeController extends GetxController {
  final HomeServiceInterface homeService;
  HomeController({required this.homeService});

  HomeModel? home;
  ApiResult<dynamic>? error;
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    getHome();
  }

  Future<void> getHome() async {
    isLoading = true;
    update();
    final result = await homeService.getHome();
    if (result.isSuccess) {
      home = result.data ?? const HomeModel();
      error = null;
    } else {
      error = result;
    }
    isLoading = false;
    update();
  }
}
