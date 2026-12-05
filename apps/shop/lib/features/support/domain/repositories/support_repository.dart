import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/support/domain/models/support_model.dart';
import 'package:homeplus_express/features/support/domain/repositories/support_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// Public support portal: no token is sent.
class SupportRepository implements SupportRepositoryInterface {
  final ApiClient apiClient;
  SupportRepository({required this.apiClient});

  @override
  Future<ApiResult<SupportPortalModel>> getPortal(String slug) =>
      apiClient.getData(
        AppConstants.support(slug),
        auth: false,
        parse: (d) => d is Map<String, dynamic>
            ? SupportPortalModel.fromJson(d)
            : const SupportPortalModel(),
      );

  @override
  Future<ApiResult<IPage<FaqModel>>> getFaqs(
    String slug,
    String? keyword,
    int page,
    int size,
  ) => apiClient.getData(
    AppConstants.supportFaqs(slug),
    auth: false,
    query: {'keyword': keyword, 'page': page, 'size': size},
    parse: FaqModel.pageFromJson,
  );

  @override
  Future<ApiResult<SupportPageModel>> getPage(String slug, String pageSlug) =>
      apiClient.getData(
        AppConstants.supportPage(slug, pageSlug),
        auth: false,
        parse: (d) => d is Map<String, dynamic>
            ? SupportPageModel.fromJson(d)
            : const SupportPageModel(),
      );
}
