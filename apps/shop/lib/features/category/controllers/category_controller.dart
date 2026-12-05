import 'package:get/get.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/category/domain/models/category_model.dart';
import 'package:homeplus_express/features/category/domain/services/category_service_interface.dart';

class CategoryController extends GetxController {
  final CategoryServiceInterface categoryService;
  CategoryController({required this.categoryService});

  List<CategoryModel>? categories;
  ApiResult<dynamic>? error;
  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    getCategories();
  }

  Future<void> getCategories() async {
    isLoading = true;
    update();
    final result = await categoryService.getCategories();
    if (result.isSuccess) {
      categories = result.data ?? const [];
      error = null;
    } else {
      error = result;
    }
    isLoading = false;
    update();
  }
}
