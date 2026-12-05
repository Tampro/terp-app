import 'package:get/get.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/features/inbox/domain/models/inbox_model.dart';
import 'package:homeplus_express/features/inbox/domain/services/inbox_service_interface.dart';
import 'package:homeplus_express/helper/paginator.dart';

/// Customer inbox (AP-02): one paged list per tab, the unread counts (home bell badge), read / read-all.
class InboxController extends GetxController {
  final InboxServiceInterface inboxService;
  InboxController({required this.inboxService});

  late final Map<String, Paginator<InboxEntryModel>> lists = {
    for (final tab in InboxTab.values)
      tab: Paginator((page) => inboxService.getEntries(tab, page)),
  };

  InboxUnreadModel unread = const InboxUnreadModel();

  void Function()? _removeAuthListener;
  bool? _wasMember;

  @override
  void onInit() {
    super.onInit();
    // Sign-in / sign-out changes whose inbox this is.
    final auth = Get.find<AuthController>();
    _removeAuthListener = auth.addListener(() {
      if (auth.isMember == _wasMember) return;
      _wasMember = auth.isMember;
      for (final p in lists.values) {
        p.clear();
      }
      refreshUnread();
    });
    _wasMember = auth.isMember;
    refreshUnread();
  }

  /// Only members have an inbox; guests show no badge.
  Future<void> refreshUnread() async {
    if (!Get.find<AuthController>().isMember) {
      unread = const InboxUnreadModel();
      update();
      return;
    }
    final result = await inboxService.getUnread();
    if (result.isSuccess && result.data != null) {
      unread = result.data!;
      update();
    }
  }

  /// Marks [entry] read (best effort) and opens its link.
  Future<void> open(String tab, InboxEntryModel entry) async {
    if (!entry.read && entry.id != null) {
      final items = lists[tab]?.items;
      final i = items?.indexOf(entry) ?? -1;
      if (i >= 0) items![i] = entry.markedRead();
      update();
      inboxService.markRead(entry.id!).then((_) => refreshUnread());
    }
    final route = inboxService.routeOf(entry.link);
    if (route != null) Get.toNamed(route);
  }

  Future<void> readAll(String tab) async {
    final result = await inboxService.markAllRead(tab);
    if (result.isSuccess) {
      await lists[tab]?.refresh();
      await refreshUnread();
    }
  }

  @override
  void onClose() {
    _removeAuthListener?.call();
    for (final p in lists.values) {
      p.dispose();
    }
    super.onClose();
  }
}
