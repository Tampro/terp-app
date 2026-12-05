import 'package:get/get.dart';
import 'package:homeplus_express/features/cart/domain/models/cart_model.dart';
import 'package:homeplus_express/helper/json_helper.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// The amounts of a cart or an order, in the backend's order: items − N+1 − coupon − points + delivery + bag = total.
class TotalsData {
  final Object? subtotal;
  final Object? promoDiscount;
  final Object? discount;
  final Object? pointsUsed;
  final Object? deliveryFee;
  final Object? bagFee;
  final bool bagRequested;
  final Object? total;
  final Object? freeDeliveryThreshold;
  final bool minimumReached;
  final Object? minOrderAmount;

  const TotalsData({
    this.subtotal,
    this.promoDiscount,
    this.discount,
    this.pointsUsed,
    this.deliveryFee,
    this.bagFee,
    this.bagRequested = false,
    this.total,
    this.freeDeliveryThreshold,
    this.minimumReached = true,
    this.minOrderAmount,
  });

  factory TotalsData.ofCart(CartModel c) => TotalsData(
    subtotal: c.subtotal,
    promoDiscount: c.promoDiscount,
    discount: c.discount,
    pointsUsed: c.pointsUsed,
    deliveryFee: c.deliveryFee,
    bagFee: c.bagFee,
    bagRequested: c.bagRequested,
    total: c.total,
    freeDeliveryThreshold: c.freeDeliveryThreshold,
    minimumReached: c.minimumReached,
    minOrderAmount: c.minOrderAmount,
  );
}

class CartTotalsWidget extends StatelessWidget {
  final TotalsData data;
  const CartTotalsWidget({super.key, required this.data});

  static num _n(Object? v) => JsonHelper.toNum(v) ?? 0;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget row(String label, String value, {Color? color, bool bold = false}) =>
        Padding(
          padding: const EdgeInsets.symmetric(
            vertical: Dimensions.paddingSizeExtraSmall,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: bold
                      ? robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)
                      : TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
              Text(
                value,
                style: (bold ? robotoBold : robotoMedium).copyWith(
                  color: color,
                  fontSize: bold ? Dimensions.fontSizeLarge : null,
                ),
              ),
            ],
          ),
        );
    String minus(Object? v) => '−${PriceConverterHelper.convertPrice(v)}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            row(
              'cart_subtotal'.tr,
              PriceConverterHelper.convertPrice(data.subtotal),
            ),
            if (_n(data.promoDiscount) > 0)
              row(
                'cart_promo'.tr,
                minus(data.promoDiscount),
                color: scheme.primary,
              ),
            if (_n(data.discount) > 0)
              row(
                'cart_coupon'.tr,
                minus(data.discount),
                color: scheme.primary,
              ),
            if (_n(data.pointsUsed) > 0)
              row(
                'cart_points'.tr,
                minus(data.pointsUsed),
                color: scheme.primary,
              ),
            row(
              'cart_delivery'.tr,
              _n(data.deliveryFee) == 0
                  ? 'cart_free'.tr
                  : PriceConverterHelper.convertPrice(data.deliveryFee),
            ),
            if (data.bagRequested)
              row(
                'cart_bag_fee'.tr,
                PriceConverterHelper.convertPrice(data.bagFee),
              ),
            const Divider(),
            row(
              'cart_total'.tr,
              PriceConverterHelper.convertPrice(data.total),
              bold: true,
            ),
            if (_n(data.freeDeliveryThreshold) > 0)
              Text(
                'cart_free_from'.trParams({
                  'amount': PriceConverterHelper.convertPrice(
                    data.freeDeliveryThreshold,
                  ),
                }),
                style: TextStyle(
                  fontSize: Dimensions.fontSizeSmall,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            if (!data.minimumReached)
              Text(
                'cart_minimum'.trParams({
                  'amount': PriceConverterHelper.convertPrice(
                    data.minOrderAmount,
                  ),
                }),
                style: TextStyle(
                  fontSize: Dimensions.fontSizeSmall,
                  color: scheme.error,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
