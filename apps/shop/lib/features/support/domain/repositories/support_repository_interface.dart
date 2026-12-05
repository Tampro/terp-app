import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/support/domain/models/support_model.dart';

abstract class SupportRepositoryInterface {
  Future<ApiResult<SupportPortalModel>> getPortal(String slug);
  Future<ApiResult<IPage<FaqModel>>> getFaqs(
    String slug,
    String? keyword,
    int page,
    int size,
  );
  Future<ApiResult<SupportPageModel>> getPage(String slug, String pageSlug);
}
