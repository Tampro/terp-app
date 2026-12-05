import 'package:get/get.dart';
import 'package:homeplus_express/features/coupon/domain/models/coupon_model.dart';
import 'package:homeplus_express/helper/json_helper.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// "10% off (up to ₩5,000)" / "₩3,000 off".
String couponBenefitText(CouponSnapshotModel c) {
  if (c.isPercent) {
    final pct = JsonHelper.toNum(c.value)?.toString() ?? '-';
    final max = JsonHelper.toNum(c.maxDiscount) ?? 0;
    return max > 0
        ? 'coupon_percent_max'.trParams({
            'n': pct,
            'max': PriceConverterHelper.convertPrice(max),
          })
        : 'coupon_percent'.trParams({'n': pct});
  }
  return 'coupon_amount'.trParams({
    'amount': PriceConverterHelper.convertPrice(c.value),
  });
}

/// One coupon: benefit, name, conditions; [footer] lines (validity…) and a [trailing] action by screen.
class CouponCardWidget extends StatelessWidget {
  final CouponSnapshotModel coupon;
  final List<String> footer;
  final Widget? trailing;
  final bool dimmed;

  const CouponCardWidget({
    super.key,
    required this.coupon,
    this.footer = const [],
    this.trailing,
    this.dimmed = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final min = JsonHelper.toNum(coupon.minSubtotal) ?? 0;
    final muted = TextStyle(
      color: scheme.onSurfaceVariant,
      fontSize: Dimensions.fontSizeSmall,
    );
    return Opacity(
      opacity: dimmed ? 0.55 : 1,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Row(
            children: [
              Icon(Icons.local_offer_outlined, color: scheme.primary),
              const SizedBox(width: Dimensions.paddingSizeDefault),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      couponBenefitText(coupon),
                      style: robotoBold.copyWith(
                        fontSize: Dimensions.fontSizeLarge,
                        color: scheme.primary,
                      ),
                    ),
                    Text(coupon.name ?? '-', style: robotoMedium),
                    if (min > 0)
                      Text(
                        'coupon_min_subtotal'.trParams({
                          'amount': PriceConverterHelper.convertPrice(min),
                        }),
                        style: muted,
                      ),
                    if (coupon.minGrade != null)
                      Text(
                        'coupon_min_grade'.trParams({
                          'grade': coupon.minGrade!,
                        }),
                        style: muted,
                      ),
                    for (final line in footer) Text(line, style: muted),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
