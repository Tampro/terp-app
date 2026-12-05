import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/common/widgets/custom_shimmer_widget.dart';
import 'package:homeplus_express/common/widgets/member_gate_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/aftersale/controllers/aftersale_controller.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// C-12 one return or exchange: status, reason, lines, the refund breakdown (returns), the rejection note and the
/// "cancel request" button while the request is still REQUESTED.
class AftersaleDetailScreen extends StatefulWidget {
  final AftersaleKind kind;
  final String number;
  const AftersaleDetailScreen({
    super.key,
    required this.kind,
    required this.number,
  });

  @override
  State<AftersaleDetailScreen> createState() => _AftersaleDetailScreenState();
}

class _AftersaleDetailScreenState extends State<AftersaleDetailScreen> {
  final AftersaleController _controller = Get.find();

  @override
  void initState() {
    super.initState();
    _controller.loadDetail(widget.kind, widget.number);
  }

  Future<void> _cancel() async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('as_cancel_request'.tr),
        content: Text('as_cancel_confirm'.trParams({'no': widget.number})),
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
    if (ok == true) await _controller.cancelDetail();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${widget.kind.labelKey.tr} ${widget.number}')),
    body: MemberGateWidget(
      builder: (_) => GetBuilder<AftersaleController>(
        builder: (c) {
          final d = c.detail;
          final shown =
              d != null && d.kind == widget.kind && d.number == widget.number;
          if (!shown && c.detailError == null) {
            return const CustomShimmerListWidget();
          }
          if (!shown) {
            return StateMessageWidget(
              icon: Icons.cloud_off_outlined,
              message: c.detailError!.isNetworkError
                  ? 'common_offline'.tr
                  : (c.detailError!.message ?? 'common_error'.tr),
              onRetry: () => c.loadDetail(widget.kind, widget.number),
            );
          }
          return RefreshIndicator(
            onRefresh: () => c.loadDetail(widget.kind, widget.number),
            child: _body(context, c, d),
          );
        },
      ),
    ),
  );

  Widget _row(String label, String value, {TextStyle? style}) => Padding(
    padding: const EdgeInsets.symmetric(
      vertical: Dimensions.paddingSizeExtraSmall,
    ),
    child: Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    ),
  );

  Widget _body(
    BuildContext context,
    AftersaleController c,
    AftersaleRequestModel d,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant);
    final status = AftersaleStatus.labelKey(d.status)?.tr ?? d.status ?? '-';
    final reason = AftersaleStatus.reasonKey(d.reason)?.tr ?? d.reason ?? '-';
    String money(Object? v) => PriceConverterHelper.convertPrice(v);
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
                        '${d.kind.labelKey.tr} ${d.number ?? ''}',
                        style: robotoBold.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                        ),
                      ),
                    ),
                    Chip(label: Text(status)),
                  ],
                ),
                if (d.orderNo != null)
                  Text(
                    'as_order_no'.trParams({'no': d.orderNo!}),
                    style: muted,
                  ),
                if (d.storeName != null) Text(d.storeName!, style: muted),
                Text(
                  'as_requested_at'.trParams({
                    'date': DateConverterHelper.dateTimeToDisplay(
                      d.createdDate,
                    ),
                  }),
                  style: muted,
                ),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Text('${'as_reason'.tr}: $reason'),
                if (d.note?.isNotEmpty == true) Text(d.note!, style: muted),
                if (d.rejectNote?.isNotEmpty == true)
                  Text(
                    'as_rejected'.trParams({'note': d.rejectNote!}),
                    style: TextStyle(color: scheme.error),
                  ),
              ],
            ),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('as_pick_items'.tr, style: robotoMedium),
                for (final l in d.lines)
                  _row(
                    '${l.name ?? '-'} × ${l.quantity}',
                    d.kind == AftersaleKind.ret && l.share != null
                        ? money(l.share)
                        : '',
                  ),
              ],
            ),
          ),
        ),
        if (d.kind == AftersaleKind.ret)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Column(
                children: [
                  _row('as_goods_amount'.tr, money(d.goodsAmount)),
                  _row('as_refund_share'.tr, money(d.refundShare)),
                  _row('as_pickup_fee'.tr, '- ${money(d.pickupFee)}'),
                  const Divider(),
                  _row(
                    'as_refund_amount'.tr,
                    money(d.refundAmount),
                    style: robotoBold,
                  ),
                  if (d.pointsBack > 0)
                    _row('as_points_back'.tr, '+${d.pointsBack}P'),
                  if (d.earnedBack > 0)
                    _row('as_earned_back'.tr, '-${d.earnedBack}P'),
                ],
              ),
            ),
          ),
        if (d.isCancellable)
          Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: CustomButtonWidget(
              buttonText: 'as_cancel_request'.tr,
              outlined: true,
              isLoading: c.isCancelling,
              onPressed: _cancel,
            ),
          ),
      ],
    );
  }
}
