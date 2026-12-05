import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/inbox/domain/models/inbox_model.dart';

abstract class InboxRepositoryInterface {
  Future<ApiResult<IPage<InboxEntryModel>>> getEntries(
    Map<String, Object?> query,
  );
  Future<ApiResult<InboxUnreadModel>> getUnread();
  Future<ApiResult<dynamic>> markRead(String id);
  Future<ApiResult<dynamic>> markAllRead(String? tab);
}
