import 'package:get/get.dart';
import 'package:homeplus_express/features/order/domain/models/order_status.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

class OrderStatusWidget extends StatelessWidget {
  final String? status;
  const OrderStatusWidget({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (status) {
      OrderStatus.paid => scheme.primary,
      OrderStatus.pendingPayment => scheme.tertiary,
      OrderStatus.paymentFailed => scheme.error,
      _ => scheme.onSurfaceVariant,
    };
    final key = OrderStatus.orderKey(status);
    return Text(
      key?.tr ?? status ?? '-',
      style: robotoMedium.copyWith(
        color: color,
        fontSize: Dimensions.fontSizeSmall,
      ),
    );
  }
}
