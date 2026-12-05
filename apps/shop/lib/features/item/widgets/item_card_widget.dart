import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_image_widget.dart';
import 'package:homeplus_express/features/item/domain/models/item_model.dart';
import 'package:homeplus_express/features/mypage/widgets/wish_button_widget.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// One item in a grid / row: square image (signed URL, may be null), name, this store's price, 19+ / sold-out / limit.
class ItemCardWidget extends StatelessWidget {
  final ItemModel item;
  final double? width;
  const ItemCardWidget({super.key, required this.item, this.width});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final small = robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall);
    return SizedBox(
      width: width,
      child: Opacity(
        opacity: item.soldOut ? 0.55 : 1,
        child: InkWell(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          onTap: item.itemId == null
              ? null
              : () => Get.toNamed(RouteHelper.getItemRoute(item.itemId!)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(
                        Dimensions.radiusDefault,
                      ),
                      child: CustomImageWidget(
                        image: item.mainImageUrl,
                        semanticLabel: item.name,
                      ),
                    ),
                    if (item.is19Plus)
                      Positioned(
                        top: Dimensions.paddingSizeExtraSmall,
                        left: Dimensions.paddingSizeExtraSmall,
                        child: _Badge(
                          text: 'item_19_badge'.tr,
                          color: scheme.error,
                          onColor: scheme.onError,
                        ),
                      ),
                    if (item.itemId != null)
                      Positioned(
                        top: 0,
                        right: 0,
                        child: WishButtonWidget(
                          itemId: item.itemId!,
                          filled: true,
                        ),
                      ),
                    if (item.soldOut)
                      Positioned(
                        bottom: Dimensions.paddingSizeExtraSmall,
                        right: Dimensions.paddingSizeExtraSmall,
                        child: _Badge(
                          text: 'item_sold_out'.tr,
                          color: scheme.inverseSurface,
                          onColor: scheme.onInverseSurface,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              Text(
                item.name ?? '-',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: small.copyWith(fontSize: Dimensions.fontSizeDefault),
              ),
              Text(
                PriceConverterHelper.convertPrice(item.salePrice),
                style: robotoBold,
              ),
              if (!item.soldOut && item.purchaseLimitQty != null)
                Text(
                  'item_limit'.trParams({'n': '${item.purchaseLimitQty}'}),
                  style: small.copyWith(color: scheme.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  final Color onColor;
  const _Badge({
    required this.text,
    required this.color,
    required this.onColor,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: Dimensions.paddingSizeExtraSmall + 2,
      vertical: 2,
    ),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
    ),
    child: Text(
      text,
      style: robotoBold.copyWith(
        fontSize: Dimensions.fontSizeSmall - 1,
        color: onColor,
      ),
    ),
  );
}
