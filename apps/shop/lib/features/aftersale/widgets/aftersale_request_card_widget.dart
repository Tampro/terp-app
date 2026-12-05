import 'package:get/get.dart';
import 'package:homeplus_express/features/aftersale/domain/models/aftersale_model.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// One return / exchange request: kind, number, status, reason, lines, refund (returns) and the rejection note. Tapping
/// it opens the request's detail (cancel while REQUESTED).
class AftersaleRequestCardWidget extends StatelessWidget {
  final AftersaleRequestModel request;

  /// Show the order number (lists across orders).
  final bool showOrder;
  const AftersaleRequestCardWidget({
    super.key,
    required this.request,
    this.showOrder = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final muted = TextStyle(color: scheme.onSurfaceVariant);
    final r = request;
    final status = AftersaleStatus.labelKey(r.status)?.tr ?? r.status ?? '-';
    final reason = AftersaleStatus.reasonKey(r.reason)?.tr ?? r.reason ?? '';
    final no = r.number;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: no == null
            ? null
            : () =>
                  Get.toNamed(RouteHelper.getAftersaleDetailRoute(r.kind, no)),
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${r.kind.labelKey.tr}'
                      ' ${r.number ?? ''}',
                      style: robotoBold,
                    ),
                  ),
                  Chip(label: Text(status)),
                ],
              ),
              if (showOrder && r.orderNo != null)
                Text('as_order_no'.trParams({'no': r.orderNo!}), style: muted),
              Text(
                [
                  reason,
                  DateConverterHelper.dateToDisplay(r.createdDate),
                ].where((s) => s.isNotEmpty).join(' · '),
                style: muted,
              ),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              for (final l in r.lines) Text('${l.name ?? '-'} × ${l.quantity}'),
              if (r.kind == AftersaleKind.ret && r.refundAmount != null)
                Text(
                  'as_refund'.trParams({
                    'amount': PriceConverterHelper.convertPrice(r.refundAmount),
                    'fee': PriceConverterHelper.convertPrice(r.pickupFee),
                  }),
                ),
              if (r.note?.isNotEmpty == true) Text(r.note!, style: muted),
              if (r.rejectNote?.isNotEmpty == true)
                Text(
                  'as_rejected'.trParams({'note': r.rejectNote!}),
                  style: TextStyle(color: scheme.error),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
