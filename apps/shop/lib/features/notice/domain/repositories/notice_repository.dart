import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/notice/domain/models/notice_model.dart';
import 'package:homeplus_express/features/notice/domain/repositories/notice_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// Public storefront notices (store-service PublicSiteController): no token.
class NoticeRepository implements NoticeRepositoryInterface {
  final ApiClient apiClient;
  NoticeRepository({required this.apiClient});

  @override
  Future<ApiResult<IPage<NoticeModel>>> getNotices(
    Map<String, Object?> query,
  ) => apiClient.getData(
    AppConstants.notices,
    query: query,
    auth: false,
    parse: NoticeModel.pageFromJson,
  );

  @override
  Future<ApiResult<NoticeModel>> getNotice(String id) => apiClient.getData(
    AppConstants.notice(id),
    auth: false,
    parse: (d) => d is Map<String, dynamic>
        ? NoticeModel.fromJson(d)
        : const NoticeModel(),
  );
}
