import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/common/widgets/quantity_stepper_widget.dart';
import 'package:homeplus_express/features/cart/controllers/cart_controller.dart';
import 'package:homeplus_express/features/cart/domain/services/cart_service.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// Quantity + add to cart through [CartController] (PUT sets the line's quantity, so the stepper starts at 1), and the
/// item's N+1 badge when the store runs one (members only: the plus-one list is a customer endpoint).
class AddToCartWidget extends StatefulWidget {
  final String storeId;
  final ItemModel item;
  const AddToCartWidget({super.key, required this.storeId, required this.item});

  @override
  State<AddToCartWidget> createState() => _AddToCartWidgetState();
}

class _AddToCartWidgetState extends State<AddToCartWidget> {
  int _quantity = 1;
  bool _adding = false;

  Future<void> _add(CartController cart) async {
    setState(() => _adding = true);
    final ok = await cart.addToCart(
      widget.storeId,
      widget.item,
      quantity: _quantity,
    );
    if (!mounted) return;
    setState(() => _adding = false);
    if (ok) showCustomSnackBar('item_added'.tr, isError: false);
  }

  @override
  Widget build(BuildContext context) => GetBuilder<CartController>(
    builder: (cart) {
      final item = widget.item;
      final enabled = cart.isAvailable && !item.soldOut && !_adding;
      final promo = cart.plusOneFor(item.itemId);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (promo != null)
            Padding(
              padding: const EdgeInsets.only(
                bottom: Dimensions.paddingSizeSmall,
              ),
              child: Text(
                '${'cart_plus_one'.trParams({'n': '${promo.buyQty}'})} · ${promo.name ?? ''}',
                style: robotoMedium.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            ),
          Row(
            children: [
              QuantityStepperWidget(
                quantity: _quantity,
                max: CartService.maxQuantity(item.purchaseLimitQty),
                onChanged: item.soldOut
                    ? null
                    : (q) => setState(() => _quantity = q),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Expanded(
                child: FilledButton.icon(
                  onPressed: enabled ? () => _add(cart) : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(Dimensions.touchTarget),
                  ),
                  icon: _adding
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_shopping_cart),
                  label: Text(
                    item.soldOut
                        ? 'item_sold_out'.tr
                        : cart.ordersBlocked
                        ? 'cart_orders_paused'.tr
                        : 'item_add_to_cart'.tr,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}
