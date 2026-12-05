import 'package:homeplus_express/common/widgets/custom_image_widget.dart';
import 'package:homeplus_express/features/home/domain/models/home_model.dart';
import 'package:homeplus_express/helper/price_converter_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// One home theme row: title + horizontal items (items only come with a selected store).
class ThemeSectionWidget extends StatelessWidget {
  final ThemeModel theme;
  const ThemeSectionWidget({super.key, required this.theme});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
          ),
          child: Text(
            theme.name ?? '',
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
          ),
        ),
        if (theme.items.isNotEmpty)
          SizedBox(
            height: 190,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              itemCount: theme.items.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: Dimensions.paddingSizeSmall),
              itemBuilder: (_, i) => _ItemCard(item: theme.items[i]),
            ),
          ),
      ],
    ),
  );
}

class _ItemCard extends StatelessWidget {
  final ItemModel item;
  const _ItemCard({required this.item});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 110,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          child: CustomImageWidget(
            image: item.mainImageUrl,
            height: 100,
            width: 110,
            semanticLabel: item.name,
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        Text(item.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
        if (item.salePrice != null)
          Text(
            PriceConverterHelper.convertPrice(item.salePrice),
            style: robotoBold,
          ),
      ],
    ),
  );
}
