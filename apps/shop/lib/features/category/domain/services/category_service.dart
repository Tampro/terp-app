import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/category/domain/models/category_model.dart';
import 'package:homeplus_express/features/category/domain/repositories/category_repository_interface.dart';
import 'package:homeplus_express/features/category/domain/services/category_service_interface.dart';

class CategoryService implements CategoryServiceInterface {
  final CategoryRepositoryInterface categoryRepository;
  CategoryService({required this.categoryRepository});

  @override
  Future<ApiResult<List<CategoryModel>>> getCategories() =>
      categoryRepository.getCategories();
}
