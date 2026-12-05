import 'package:get/get.dart';
import 'package:homeplus_express/features/mypage/controllers/restock_controller.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// On a sold-out item: ask for a restock alert, or cancel the one already waiting. No push yet: the note says the
/// alert shows in the app (account → restock alerts).
class RestockButtonWidget extends StatelessWidget {
  final String storeId;
  final String itemId;
  const RestockButtonWidget({
    super.key,
    required this.storeId,
    required this.itemId,
  });

  @override
  Widget build(BuildContext context) => GetBuilder<RestockController>(
    builder: (c) {
      final alert = c.waitingFor(itemId, storeId);
      final scheme = Theme.of(context).colorScheme;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(Dimensions.touchTarget),
            ),
            onPressed: c.isActing
                ? null
                : alert == null
                ? () => c.subscribe(itemId, storeId)
                : () => c.cancel(alert),
            icon: Icon(
              alert == null
                  ? Icons.notifications_active_outlined
                  : Icons.notifications_off_outlined,
            ),
            label: Text((alert == null ? 'rs_subscribe' : 'rs_cancel').tr),
          ),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Text(
            (alert == null ? 'rs_in_app_note' : 'rs_waiting_note').tr,
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    },
  );
}
