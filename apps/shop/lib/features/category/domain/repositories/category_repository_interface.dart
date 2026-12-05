import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/category/domain/models/category_model.dart';

abstract class CategoryRepositoryInterface {
  Future<ApiResult<List<CategoryModel>>> getCategories();
}
