import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/support/domain/models/support_model.dart';
import 'package:homeplus_express/features/support/domain/repositories/support_repository_interface.dart';
import 'package:homeplus_express/features/support/domain/services/support_service_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// Where the portal slug comes from: the storefront home already loaded, else a fresh home call.
typedef SupportSlugSource = Future<String?> Function();

/// C-19 customer centre = the company's public support portal (support-service PublicSupportController, no token).
/// The slug is not configuration: store-service returns it in the public home as `supportSlug` (null while the portal
/// is off or support-service is down). SUP_009 = portal off / unknown slug, SUP_026 = no such page.
class SupportService implements SupportServiceInterface {
  final SupportRepositoryInterface supportRepository;
  final SupportSlugSource slugSource;
  SupportService({required this.supportRepository, required this.slugSource});

  static String? normalizeKeyword(String? keyword) {
    final k = keyword?.trim();
    return k == null || k.isEmpty ? null : k;
  }

  /// Query of `…/faqs`: the backend parameter is `category` (a numeric id); a blank or non-numeric id means all.
  static Map<String, Object?> faqQuery(
    String? keyword,
    int page, {
    String? categoryId,
    int size = AppConstants.pageSize,
  }) {
    final id = categoryId?.trim();
    return {
      'keyword': normalizeKeyword(keyword),
      'category': id != null && int.tryParse(id) != null ? id : null,
      'page': page,
      'size': size,
    };
  }

  /// Categories by sortOrder (the backend already sorts; kept stable here).
  static List<FaqCategoryModel> sortCategories(List<FaqCategoryModel> list) =>
      [...list]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  @override
  Future<String?> resolveSlug() async {
    final s = (await slugSource())?.trim();
    return s == null || s.isEmpty ? null : s;
  }

  @override
  Future<ApiResult<SupportPortalModel>> getPortal(String slug) =>
      supportRepository.getPortal(slug);

  @override
  Future<ApiResult<IPage<FaqModel>>> getFaqs(
    String slug,
    String? keyword,
    int page, {
    String? categoryId,
  }) => supportRepository.getFaqs(
    slug,
    faqQuery(keyword, page, categoryId: categoryId),
  );

  @override
  Future<ApiResult<List<FaqCategoryModel>>> getFaqCategories(
    String slug,
  ) async {
    final result = await supportRepository.getFaqCategories(slug);
    if (!result.isSuccess) return result;
    return ApiResult(
      statusCode: result.statusCode,
      code: result.code,
      message: result.message,
      data: sortCategories(result.data ?? const []),
    );
  }

  @override
  Future<ApiResult<SupportPageModel>> getPage(String slug, String pageSlug) =>
      supportRepository.getPage(slug, pageSlug);
}
