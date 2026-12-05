import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/models/page_model.dart';
import 'package:homeplus_express/features/inbox/domain/models/inbox_model.dart';
import 'package:homeplus_express/features/inbox/domain/repositories/inbox_repository_interface.dart';
import 'package:homeplus_express/features/inbox/domain/services/inbox_service_interface.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/app_constants.dart';

/// Customer inbox (AP-02): three tabs, newest first; an entry opens its order, inquiry or item.
class InboxService implements InboxServiceInterface {
  final InboxRepositoryInterface inboxRepository;
  InboxService({required this.inboxRepository});

  static Map<String, Object?> listQuery(String tab, int page) => {
    'tab': InboxTab.values.contains(tab) ? tab : null,
    'page': page,
    'size': AppConstants.pageSize,
  };

  @override
  Future<ApiResult<IPage<InboxEntryModel>>> getEntries(String tab, int page) =>
      inboxRepository.getEntries(listQuery(tab, page));

  @override
  Future<ApiResult<InboxUnreadModel>> getUnread() =>
      inboxRepository.getUnread();

  @override
  Future<ApiResult<dynamic>> markRead(String id) =>
      inboxRepository.markRead(id);

  @override
  Future<ApiResult<dynamic>> markAllRead(String? tab) =>
      inboxRepository.markAllRead(tab);

  @override
  String? routeOf(InboxLink? link) => switch (link?.kind) {
    InboxLink.order when link!.orderNo != null =>
      RouteHelper.getOrderDetailRoute(link.orderNo!),
    InboxLink.inquiry when link!.inquiryId != null =>
      RouteHelper.getInquiryDetailRoute(link.inquiryId!),
    InboxLink.item when link!.itemId != null => RouteHelper.getItemRoute(
      link.itemId!,
    ),
    _ => null,
  };
}
