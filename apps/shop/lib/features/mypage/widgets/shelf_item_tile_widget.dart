import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_image_widget.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/cart/controllers/cart_controller.dart';
import 'package:homeplus_express/features/mypage/domain/models/mypage_model.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// One wishlist / frequently-bought row at the selected store: name, price or sold-out / not-on-sale state, [details]
/// lines, add to cart (through [CartController], so paused stores and maintenance block it) and an optional [trailing]
/// action, with the shelf picture on the left.
class ShelfItemTileWidget extends StatefulWidget {
  final String storeId;
  final String itemId;
  final String? fallbackName;
  final ShelfModel? shelf;
  final List<String> details;
  final Widget? trailing;

  const ShelfItemTileWidget({
    super.key,
    required this.storeId,
    required this.itemId,
    this.fallbackName,
    this.shelf,
    this.details = const [],
    this.trailing,
  });

  @override
  State<ShelfItemTileWidget> createState() => _ShelfItemTileWidgetState();
}

class _ShelfItemTileWidgetState extends State<ShelfItemTileWidget> {
  bool _adding = false;

  Future<void> _add(CartController cart, ShelfModel shelf) async {
    setState(() => _adding = true);
    final ok = await cart.addToCart(
      widget.storeId,
      shelf.toItem(widget.itemId, fallbackName: widget.fallbackName),
    );
    if (!mounted) return;
    setState(() => _adding = false);
    if (ok) showCustomSnackBar('item_added'.tr, isError: false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final shelf = widget.shelf;
    final name = shelf?.name ?? widget.fallbackName ?? '-';
    final small = robotoRegular.copyWith(
      fontSize: Dimensions.fontSizeSmall,
      color: scheme.onSurfaceVariant,
    );
    final String state;
    if (shelf == null || !shelf.onSale) {
      state = 'my_not_on_sale'.tr;
    } else if (shelf.soldOut) {
      state = 'item_sold_out'.tr;
    } else {
      state = '';
    }
    return Card(
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      child: InkWell(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        onTap: () => Get.toNamed(RouteHelper.getItemRoute(widget.itemId)),
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                child: SizedBox.square(
                  dimension: 64,
                  child: CustomImageWidget(
                    image: shelf?.mainImageUrl,
                    semanticLabel: name,
                  ),
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: robotoMedium,
                    ),
                    if (shelf?.onSale == true)
                      Text(
                        PriceConverterHelper.convertPrice(shelf!.salePrice),
                        style: robotoBold,
                      ),
                    if (state.isNotEmpty)
                      Text(state, style: TextStyle(color: scheme.error)),
                    for (final d in widget.details)
                      if (d.isNotEmpty) Text(d, style: small),
                  ],
                ),
              ),
              GetBuilder<CartController>(
                builder: (cart) => IconButton(
                  tooltip: cart.ordersBlocked
                      ? 'cart_orders_paused'.tr
                      : 'item_add_to_cart'.tr,
                  onPressed:
                      shelf != null &&
                          shelf.buyable &&
                          cart.isAvailable &&
                          !_adding
                      ? () => _add(cart, shelf)
                      : null,
                  icon: _adding
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_shopping_cart),
                ),
              ),
              ?widget.trailing,
            ],
          ),
        ),
      ),
    );
  }
}
