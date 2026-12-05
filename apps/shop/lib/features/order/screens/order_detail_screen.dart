import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/custom_shimmer_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/cart/widgets/cart_totals_widget.dart';
import 'package:homeplus_express/features/order/controllers/order_controller.dart';
import 'package:homeplus_express/features/order/domain/models/order_model.dart';
import 'package:homeplus_express/features/order/domain/models/order_status.dart';
import 'package:homeplus_express/features/order/widgets/order_status_widget.dart';
import 'package:homeplus_express/features/review/controllers/review_controller.dart';
import 'package:homeplus_express/helper/json_helper.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// C-11 order detail + C-10 payment entry. Card payment = Smartro: the backend prepares it, but the mobile page / return
/// flow is backend gap AP-03, so the screen says payment on the phone is not available yet. Debug builds get the
/// sandbox approve / decline buttons (the backend's sandbox flag decides too). Cancel only before payment.
class OrderDetailScreen extends StatefulWidget {
  final String orderNo;
  const OrderDetailScreen({super.key, required this.orderNo});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final OrderController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    _controller.getOrder(widget.orderNo);
    Get.find<ReviewController>().loadOrderReviewable(widget.orderNo);
  }

  Future<void> _cancel({required bool refund}) async {
    // Not disposed: the dialog's closing animation may still read it; it is tiny and short-lived.
    final reason = TextEditingController();
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('ord_cancel'.tr),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ord_cancel_confirm'.trParams({'no': widget.orderNo})),
            if (refund) ...[
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Text('ord_cancel_refund_note'.tr),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              TextField(
                controller: reason,
                maxLength: OrderStatus.cancelReasonMax,
                decoration: InputDecoration(
                  labelText: 'ord_cancel_reason_hint'.tr,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('common_cancel'.tr),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text('common_confirm'.tr),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _controller.cancel(
        widget.orderNo,
        reason: refund ? reason.text : null,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.orderNo)),
    body: MemberGateWidget(
      builder: (_) => GetBuilder<OrderController>(
        builder: (c) {
          final o = c.order;
          if (o == null && c.isLoading) return const CustomShimmerListWidget();
          if (o == null) {
            return StateMessageWidget(
              icon: Icons.cloud_off_outlined,
              message: c.error?.isNetworkError == true
                  ? 'common_offline'.tr
                  : (c.error?.message ?? 'common_error'.tr),
              onRetry: () => c.getOrder(widget.orderNo),
            );
          }
          return RefreshIndicator(
            onRefresh: () => c.getOrder(widget.orderNo, reset: false),
            child: _body(context, c, o),
          );
        },
      ),
    ),
  );

  /// "Write a review" only for lines in the reviewable list of this order (delivered, not reviewed, within 30 days).
  /// When that list could not be loaded, fall back to every delivered line that was not fully cancelled; the backend
  /// still refuses a duplicate or late review (REV_001..004).
  bool _canReview(ReviewController rc, OrderModel o, OrderLineModel l) {
    final id = l.itemId;
    if (id == null || l.quantity <= l.cancelledQuantity) return false;
    final ids = rc.reviewableOrderNo == (o.orderNo ?? widget.orderNo)
        ? rc.orderReviewable
        : null;
    return ids == null || ids.contains(id);
  }

  Widget _body(BuildContext context, OrderController c, OrderModel o) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant);
    final deliveryKey = OrderStatus.deliveryKey(o.deliveryStatus);
    final adjusted = JsonHelper.toNum(o.adjustedAmount) ?? 0;
    // C-12 / C-13: returns, exchanges and reviews are for delivered orders only (the backend checks the window).
    final delivered = o.deliveryStatus == OrderStatus.delivered;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        o.orderNo ?? '-',
                        style: robotoBold.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                        ),
                      ),
                    ),
                    OrderStatusWidget(status: o.status),
                  ],
                ),
                if (o.storeName != null) Text(o.storeName!, style: muted),
                if (deliveryKey != null)
                  Text('ord_delivery'.trParams({'status': deliveryKey.tr})),
                if (o.failureReason != null)
                  Text(o.failureReason!, style: TextStyle(color: scheme.error)),
                if (o.status == OrderStatus.pendingPayment)
                  Text('ord_expires_hint'.tr, style: muted),
              ],
            ),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Column(
              children: [
                for (final l in o.lines)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: Dimensions.paddingSizeExtraSmall,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            '${l.name ?? '-'} × ${l.quantity}'
                            '${l.cancelledQuantity > 0 ? ' (${'ord_cancelled_qty'.trParams({'n': '${l.cancelledQuantity}'})})' : ''}',
                          ),
                        ),
                        Text(PriceConverterHelper.convertPrice(l.lineTotal)),
                      ],
                    ),
                  ),
                if (delivered)
                  GetBuilder<ReviewController>(
                    builder: (rc) => Column(
                      children: [
                        for (final l in o.lines)
                          if (_canReview(rc, o, l))
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                icon: const Icon(Icons.rate_review_outlined),
                                label: Text(
                                  '${'rv_write'.tr} · ${l.name ?? ''}',
                                ),
                                onPressed: () => Get.toNamed(
                                  RouteHelper.getReviewWriteRoute(
                                    orderNo: o.orderNo ?? widget.orderNo,
                                    itemId: l.itemId,
                                    itemName: l.name,
                                  ),
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        CartTotalsWidget(
          data: TotalsData(
            subtotal: o.subtotal,
            promoDiscount: o.promoDiscount,
            discount: o.discount,
            pointsUsed: o.pointsUsed,
            deliveryFee: o.deliveryFee,
            bagFee: o.bagFee,
            bagRequested: (JsonHelper.toNum(o.bagFee) ?? 0) > 0,
            total: o.total,
          ),
        ),
        if (adjusted != 0)
          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: Text(
              'ord_adjusted'.trParams({
                'amount': PriceConverterHelper.convertPrice(adjusted),
              }),
            ),
          ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(o.recipientName ?? '-'),
            subtitle: Text(
              [
                o.phone,
                [
                  o.address1,
                  o.address2,
                ].where((s) => s != null && s.isNotEmpty).join(' '),
                o.note,
              ].where((s) => s != null && s.isNotEmpty).join('\n'),
            ),
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        if (OrderStatus.canPay(o.status)) ...[
          CustomButtonWidget(
            buttonText: 'ord_pay'.trParams({
              'amount': PriceConverterHelper.convertPrice(o.total),
            }),
            isLoading: c.isActing,
            icon: Icons.credit_card,
            onPressed: () => c.pay(widget.orderNo),
          ),
          if (c.payNotReady)
            Card(
              color: scheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: scheme.onTertiaryContainer),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Expanded(
                      child: Text(
                        'ord_pay_not_ready'.tr,
                        style: TextStyle(color: scheme.onTertiaryContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (kDebugMode)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('ord_sandbox'.tr, style: robotoMedium),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButtonWidget(
                            buttonText: 'ord_sandbox_ok'.tr,
                            onPressed: c.isActing
                                ? null
                                : () => c.sandboxPay(
                                    widget.orderNo,
                                    approve: true,
                                  ),
                          ),
                        ),
                        const SizedBox(width: Dimensions.paddingSizeSmall),
                        Expanded(
                          child: CustomButtonWidget(
                            buttonText: 'ord_sandbox_fail'.tr,
                            outlined: true,
                            onPressed: c.isActing
                                ? null
                                : () => c.sandboxPay(
                                    widget.orderNo,
                                    approve: false,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
        const SizedBox(height: Dimensions.paddingSizeSmall),
        if (OrderStatus.canCancel(o.status, deliveryStatus: o.deliveryStatus))
          CustomButtonWidget(
            buttonText: 'ord_cancel'.tr,
            outlined: true,
            onPressed: c.isActing
                ? null
                : () => _cancel(
                    refund: OrderStatus.isRefundCancel(
                      o.status,
                      deliveryStatus: o.deliveryStatus,
                    ),
                  ),
          )
        else if (o.status == OrderStatus.paid)
          Text('ord_paid_no_cancel'.tr, style: muted),
        if (OrderStatus.hasReceipt(o.status)) ...[
          const SizedBox(height: Dimensions.paddingSizeSmall),
          CustomButtonWidget(
            buttonText: 'rc_title'.tr,
            outlined: true,
            icon: Icons.receipt_outlined,
            onPressed: () => Get.toNamed(
              RouteHelper.getReceiptRoute(o.orderNo ?? widget.orderNo),
            ),
          ),
        ],
        if (delivered) ...[
          const SizedBox(height: Dimensions.paddingSizeSmall),
          CustomButtonWidget(
            buttonText: 'as_my_requests'.tr,
            outlined: true,
            icon: Icons.assignment_return_outlined,
            onPressed: () =>
                Get.toNamed(RouteHelper.getAftersaleRoute(widget.orderNo)),
          ),
        ],
        const SizedBox(height: Dimensions.paddingSizeSmall),
        CustomButtonWidget(
          buttonText: 'iq_ask_about_order'.tr,
          outlined: true,
          onPressed: () => Get.toNamed(
            RouteHelper.getInquiryAskRoute(
              orderNo: o.orderNo ?? widget.orderNo,
            ),
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),
      ],
    );
  }
}
