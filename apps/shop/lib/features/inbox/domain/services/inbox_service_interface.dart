import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/inbox/domain/models/inbox_model.dart';

abstract class InboxServiceInterface {
  Future<ApiResult<IPage<InboxEntryModel>>> getEntries(String tab, int page);
  Future<ApiResult<InboxUnreadModel>> getUnread();
  Future<ApiResult<dynamic>> markRead(String id);
  Future<ApiResult<dynamic>> markAllRead(String? tab);

  /// Route of an entry's link, null when it leads nowhere.
  String? routeOf(InboxLink? link);
}
