import 'package:get/get.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/features/inbox/controllers/inbox_controller.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/material.dart';

/// App bar bell with the unread count; members only. Re-reads the count when the inbox closes.
class InboxBellWidget extends StatelessWidget {
  const InboxBellWidget({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<InboxController>(
    builder: (c) {
      if (!Get.find<AuthController>().isMember) return const SizedBox.shrink();
      final total = c.unread.total;
      return IconButton(
        tooltip: 'inbox_title'.tr,
        icon: Badge(
          isLabelVisible: total > 0,
          label: Text(total > 99 ? '99+' : '$total'),
          child: const Icon(Icons.notifications_outlined),
        ),
        onPressed: () async {
          await Get.toNamed(RouteHelper.getInboxRoute());
          c.refreshUnread();
        },
      );
    },
  );
}
