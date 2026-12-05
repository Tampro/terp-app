import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/cart/controllers/cart_controller.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

/// Add to cart through [CartController]; disabled with a note while the cart is not there yet.
class AddToCartWidget extends StatelessWidget {
  final String storeId;
  final ItemModel item;
  const AddToCartWidget({super.key, required this.storeId, required this.item});

  @override
  Widget build(BuildContext context) => GetBuilder<CartController>(
    builder: (cart) {
      final enabled = cart.isAvailable && !item.soldOut;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FilledButton.icon(
            onPressed: enabled
                ? () async {
                    if (await cart.addToCart(storeId, item)) {
                      showCustomSnackBar('item_added'.tr, isError: false);
                    }
                  }
                : null,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(Dimensions.touchTarget),
            ),
            icon: const Icon(Icons.add_shopping_cart),
            label: Text(
              item.soldOut ? 'item_sold_out'.tr : 'item_add_to_cart'.tr,
            ),
          ),
          if (!cart.isAvailable)
            Padding(
              padding: const EdgeInsets.only(
                top: Dimensions.paddingSizeExtraSmall,
              ),
              child: Text(
                'cart_coming_soon'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: Dimensions.fontSizeSmall,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      );
    },
  );
}
