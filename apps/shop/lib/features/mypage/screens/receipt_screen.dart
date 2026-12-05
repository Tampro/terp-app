import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_loader_widget.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/mypage/controllers/mypage_controller.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// P9 receipt (영수증) of a PAID (purchase) or REFUNDED (cancel) order: lines, discounts, points, fees, totals. A cancel
/// receipt is marked at the top. No PDF.
class ReceiptScreen extends StatefulWidget {
  final String orderNo;
  const ReceiptScreen({super.key, required this.orderNo});

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final MyPageController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    _controller.loadReceipt(widget.orderNo);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('rc_title'.tr)),
    body: MemberGateWidget(
      builder: (_) => GetBuilder<MyPageController>(
        builder: (c) {
          final result = c.receipts[widget.orderNo];
          final loading = c.receiptLoading.contains(widget.orderNo);
          if (result == null || (loading && result.data == null)) {
            return const Center(child: CustomLoaderWidget());
          }
          final receipt = result.data;
          if (!result.isSuccess || receipt == null) {
            return StateMessageWidget(
              icon: Icons.cloud_off_outlined,
              message: result.isNetworkError
                  ? 'common_offline'.tr
                  : (result.message ?? 'common_error'.tr),
              onRetry: () => c.loadReceipt(widget.orderNo),
            );
          }
          return RefreshIndicator(
            onRefresh: () => c.loadReceipt(widget.orderNo),
            child: _ReceiptBody(receipt: receipt, rows: c.receiptRows(receipt)),
          );
        },
      ),
    ),
  );
}

class _ReceiptBody extends StatelessWidget {
  final ReceiptModel receipt;
  final List<ReceiptRow> rows;
  const _ReceiptBody({required this.receipt, required this.rows});

  Future<void> _copyOrderNo(String orderNo) async {
    await Clipboard.setData(ClipboardData(text: orderNo));
    showCustomSnackBar('rc_order_no_copied'.tr, isError: false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final r = receipt;
    final muted = TextStyle(color: scheme.onSurfaceVariant);
    final orderNo = r.orderNo;
    return ListView(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      children: [
        if (r.isCancel)
          Card(
            color: scheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Text(
                'rc_cancel_banner'.tr,
                textAlign: TextAlign.center,
                style: robotoBold.copyWith(color: scheme.onErrorContainer),
              ),
            ),
          ),
        Text(
          r.type.labelKey.tr,
          style: robotoBold.copyWith(
            fontSize: Dimensions.fontSizeExtraLarge,
            color: r.isCancel ? scheme.error : null,
          ),
        ),
        if (r.storeName != null) Text(r.storeName!, style: robotoMedium),
        if (orderNo != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  'rc_order_no'.trParams({'no': orderNo}),
                  style: muted,
                ),
              ),
              IconButton(
                tooltip: 'rc_copy_order_no'.tr,
                icon: const Icon(Icons.copy, size: 18),
                onPressed: () => _copyOrderNo(orderNo),
              ),
            ],
          ),
        for (final (key, at) in [
          ('rc_ordered_at', r.orderedAt),
          ('rc_paid_at', r.paidAt),
          ('rc_refunded_at', r.refundedAt),
        ])
          if (at != null)
            Text(
              key.trParams({'date': DateConverterHelper.dateTimeToDisplay(at)}),
              style: muted,
            ),
        const Divider(height: Dimensions.paddingSizeLarge),
        for (final l in r.lines) _line(l, scheme),
        const Divider(height: Dimensions.paddingSizeLarge),
        for (final row in rows) _row(row),
        const Divider(height: Dimensions.paddingSizeLarge),
        if (r.issuedAt != null)
          Text(
            'rc_issued_at'.trParams({
              'date': DateConverterHelper.dateTimeToDisplay(r.issuedAt),
            }),
            style: muted,
          ),
        Text(
          'rc_note'.tr,
          style: muted.copyWith(fontSize: Dimensions.fontSizeSmall),
        ),
      ],
    );
  }

  Widget _line(ReceiptLineModel l, ColorScheme scheme) => Padding(
    padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.name ?? '-'),
              Text(
                '${PriceConverterHelper.convertPrice(l.unitPrice)} × ${l.quantity}',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
              if (l.promoDiscount != 0)
                Text(
                  '${'rc_promo_discount'.tr} -${PriceConverterHelper.convertPrice(l.promoDiscount)}',
                  style: TextStyle(color: scheme.primary),
                ),
            ],
          ),
        ),
        Text(PriceConverterHelper.convertPrice(l.amount)),
      ],
    ),
  );

  Widget _row(ReceiptRow row) {
    final style = row.emphasis
        ? robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)
        : robotoRegular;
    final text = row.amount < 0
        ? '-${PriceConverterHelper.convertPrice(-row.amount)}'
        : PriceConverterHelper.convertPrice(row.amount);
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraSmall),
      child: Row(
        children: [
          Expanded(child: Text(row.labelKey.tr, style: style)),
          Text(text, style: style),
        ],
      ),
    );
  }
}
