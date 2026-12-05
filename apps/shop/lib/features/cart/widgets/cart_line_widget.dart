import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/quantity_stepper_widget.dart';
import 'package:homeplus_express/features/cart/domain/models/cart_model.dart';
import 'package:homeplus_express/features/cart/domain/services/cart_service.dart';
import 'package:homeplus_express/helper/json_helper.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

class CartLineWidget extends StatelessWidget {
  final CartLineModel line;
  final bool busy;

  /// Orders blocked (paused / maintenance): the quantity can only go down.
  final bool blocked;
  final ValueChanged<int> onQuantity;
  final VoidCallback onRemove;

  const CartLineWidget({
    super.key,
    required this.line,
    required this.busy,
    this.blocked = false,
    required this.onQuantity,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final off = !line.isBuyable;
    final promo = JsonHelper.toNum(line.promoDiscount) ?? 0;
    return Card(
      child: Opacity(
        opacity: off ? 0.6 : 1,
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: line.itemId == null
                          ? null
                          : () => Get.toNamed(
                              RouteHelper.getItemRoute(line.itemId!),
                            ),
                      child: Padding(
                        padding: const EdgeInsets.all(
                          Dimensions.paddingSizeExtraSmall,
                        ),
                        child: Text(line.name ?? '-', style: robotoMedium),
                      ),
                    ),
                  ),
                  if ((line.buyQty ?? 0) > 0)
                    Chip(
                      label: Text(
                        'cart_plus_one'.trParams({'n': '${line.buyQty}'}),
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  IconButton(
                    tooltip: 'cart_remove'.tr,
                    onPressed: busy ? null : onRemove,
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeExtraSmall,
                ),
                child: off
                    ? Text(
                        line.soldOut
                            ? 'item_sold_out'.tr
                            : 'cart_unavailable'.tr,
                        style: TextStyle(color: scheme.error),
                      )
                    : Text(
                        PriceConverterHelper.convertPrice(line.salePrice),
                        style: TextStyle(color: scheme.onSurfaceVariant),
                      ),
              ),
              if (promo > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeExtraSmall,
                  ),
                  child: Text(
                    'cart_plus_one_saved'.trParams({
                      'name': line.promoName ?? '',
                      'amount': PriceConverterHelper.convertPrice(promo),
                    }),
                    style: TextStyle(
                      color: scheme.primary,
                      fontSize: Dimensions.fontSizeSmall,
                    ),
                  ),
                ),
              Row(
                children: [
                  QuantityStepperWidget(
                    quantity: line.quantity,
                    max: CartService.lineMax(
                      line.quantity,
                      line.purchaseLimitQty,
                      blocked: blocked,
                    ),
                    onChanged: off || busy ? null : onQuantity,
                  ),
                  const Spacer(),
                  Text(
                    PriceConverterHelper.convertPrice(line.lineTotal),
                    style: robotoBold,
                  ),
                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
