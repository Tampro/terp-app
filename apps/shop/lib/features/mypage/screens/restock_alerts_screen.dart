import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/mypage/controllers/restock_controller.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// P9 restock alerts: WAITING (cancel) and NOTIFIED (back in stock → open the item). No push yet, so this list is
/// where the customer sees that an item came back.
class RestockAlertsScreen extends StatefulWidget {
  const RestockAlertsScreen({super.key});

  @override
  State<RestockAlertsScreen> createState() => _RestockAlertsScreenState();
}

class _RestockAlertsScreenState extends State<RestockAlertsScreen> {
  final RestockController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    for (final p in _controller.lists.values) {
      p.refresh();
    }
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: RestockStatus.values.length,
    child: Scaffold(
      appBar: AppBar(
        title: Text('rs_title'.tr),
        bottom: TabBar(
          tabs: [
            for (final s in RestockStatus.values) Tab(text: s.labelKey.tr),
          ],
        ),
      ),
      body: MemberGateWidget(
        builder: (_) => TabBarView(
          children: [
            for (final s in RestockStatus.values)
              PaginatedListWidget<RestockAlertModel>(
                paginator: _controller.lists[s]!,
                grid: false,
                headers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        Dimensions.paddingSizeDefault,
                        Dimensions.paddingSizeDefault,
                        Dimensions.paddingSizeDefault,
                        0,
                      ),
                      child: Text(
                        'rs_list_note'.tr,
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ],
                emptyMessage:
                    (s == RestockStatus.waiting
                            ? 'rs_empty_waiting'
                            : 'rs_empty_notified')
                        .tr,
                itemBuilder: (context, a) => _AlertTile(alert: a),
              ),
          ],
        ),
      ),
    ),
  );
}

class _AlertTile extends StatelessWidget {
  final RestockAlertModel alert;
  const _AlertTile({required this.alert});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final notified = alert.status == RestockStatus.notified;
    final itemId = alert.itemId;
    return Card(
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      child: ListTile(
        leading: Icon(
          notified
              ? Icons.inventory_2_outlined
              : Icons.notifications_active_outlined,
          color: notified ? scheme.primary : scheme.onSurfaceVariant,
        ),
        title: Text(alert.itemName ?? '-'),
        subtitle: Text(
          [
            if (notified)
              'rs_back_in_stock'.trParams({
                'date': DateConverterHelper.dateTimeToDisplay(alert.notifiedAt),
              }),
            'rs_requested_at'.trParams({
              'date': DateConverterHelper.dateToDisplay(alert.requestedAt),
            }),
          ].join('\n'),
          style: notified ? TextStyle(color: scheme.primary) : null,
        ),
        isThreeLine: notified,
        onTap: itemId == null
            ? null
            : () => Get.toNamed(RouteHelper.getItemRoute(itemId)),
        trailing: notified
            ? const Icon(Icons.chevron_right)
            : GetBuilder<RestockController>(
                builder: (c) => TextButton(
                  onPressed: c.isActing ? null : () => c.cancel(alert),
                  child: Text('rs_cancel_short'.tr),
                ),
              ),
      ),
    );
  }
}
