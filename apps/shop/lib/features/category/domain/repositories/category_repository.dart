import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/category/domain/models/category_model.dart';
import 'package:homeplus_express/features/category/domain/repositories/category_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class CategoryRepository implements CategoryRepositoryInterface {
  final ApiClient apiClient;
  CategoryRepository({required this.apiClient});

  @override
  Future<ApiResult<List<CategoryModel>>> getCategories() => apiClient.getData(
    AppConstants.categories,
    auth: false,
    parse: CategoryModel.listFromJson,
  );
}
