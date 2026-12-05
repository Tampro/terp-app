import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/inbox/domain/models/inbox_model.dart';
import 'package:homeplus_express/features/inbox/domain/repositories/inbox_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// notification-service CustomerInboxController (`/shop/{slug}/me/inbox`), customer token.
class InboxRepository implements InboxRepositoryInterface {
  final ApiClient apiClient;
  InboxRepository({required this.apiClient});

  @override
  Future<ApiResult<IPage<InboxEntryModel>>> getEntries(
    Map<String, Object?> query,
  ) => apiClient.getData(
    AppConstants.inbox,
    query: query,
    parse: InboxEntryModel.pageFromJson,
  );

  @override
  Future<ApiResult<InboxUnreadModel>> getUnread() => apiClient.getData(
    AppConstants.inboxUnreadCount,
    parse: (d) => d is Map<String, dynamic>
        ? InboxUnreadModel.fromJson(d)
        : const InboxUnreadModel(),
  );

  @override
  Future<ApiResult<dynamic>> markRead(String id) =>
      apiClient.postData(AppConstants.inboxRead(id), null);

  @override
  Future<ApiResult<dynamic>> markAllRead(String? tab) => apiClient.postData(
    tab == null
        ? AppConstants.inboxReadAll
        : '${AppConstants.inboxReadAll}?tab=${Uri.encodeQueryComponent(tab)}',
    null,
  );
}
