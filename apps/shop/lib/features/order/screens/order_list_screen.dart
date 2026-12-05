import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/paginated_list_widget.dart';
import 'package:homeplus_express/features/order/controllers/order_controller.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';
import 'package:homeplus_express/features/order/widgets/order_status_widget.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// C-11 my orders, newest first.
class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});

  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final OrderController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    _controller.orders.refresh();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('ord_title'.tr)),
    body: MemberGateWidget(
      builder: (_) => PaginatedListWidget<OrderModel>(
        paginator: _controller.orders,
        grid: false,
        emptyMessage: 'ord_empty'.tr,
        itemBuilder: (context, o) => _OrderRow(order: o),
      ),
    ),
  );
}

class _OrderRow extends StatelessWidget {
  final OrderModel order;
  const _OrderRow({required this.order});

  @override
  Widget build(BuildContext context) {
    final o = order;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: ListTile(
        onTap: o.orderNo == null
            ? null
            : () => Get.toNamed(RouteHelper.getOrderDetailRoute(o.orderNo!)),
        title: Row(
          children: [
            Expanded(child: Text(o.orderNo ?? '-', style: robotoMedium)),
            OrderStatusWidget(status: o.status),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                o.storeName,
                DateConverterHelper.dateTimeToDisplay(o.createdDate),
              ].where((s) => s != null && s.isNotEmpty).join(' · '),
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Text(PriceConverterHelper.convertPrice(o.total), style: robotoBold),
          ],
        ),
      ),
    );
  }
}
