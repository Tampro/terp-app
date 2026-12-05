import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/support/domain/models/support_model.dart';

abstract class SupportRepositoryInterface {
  Future<ApiResult<SupportPortalModel>> getPortal(String slug);

  /// [query]: keyword, category, page, size (null values are left out).
  Future<ApiResult<IPage<FaqModel>>> getFaqs(
    String slug,
    Map<String, Object?> query,
  );
  Future<ApiResult<List<FaqCategoryModel>>> getFaqCategories(String slug);
  Future<ApiResult<SupportPageModel>> getPage(String slug, String pageSlug);
}
