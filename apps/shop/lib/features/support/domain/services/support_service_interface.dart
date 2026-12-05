import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/support/domain/models/support_model.dart';

abstract class SupportServiceInterface {
  /// The portal slug from the storefront home (`supportSlug`); null while the portal is off.
  Future<String?> resolveSlug();
  Future<ApiResult<SupportPortalModel>> getPortal(String slug);

  /// [keyword] is trimmed; blank = all. [categoryId] null = all categories.
  Future<ApiResult<IPage<FaqModel>>> getFaqs(
    String slug,
    String? keyword,
    int page, {
    String? categoryId,
  });

  /// Active FAQ categories by sortOrder (G-08).
  Future<ApiResult<List<FaqCategoryModel>>> getFaqCategories(String slug);
  Future<ApiResult<SupportPageModel>> getPage(String slug, String pageSlug);
}
