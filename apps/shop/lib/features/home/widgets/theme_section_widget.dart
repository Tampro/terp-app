import 'package:get/get.dart';
import 'package:homeplus_express/features/home/domain/models/home_model.dart';
import 'package:homeplus_express/features/item/widgets/item_card_widget.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// One home theme row: title + "see all" (collection) + horizontal items. Items only come with a selected store, so a
/// theme without items is not shown.
class ThemeSectionWidget extends StatelessWidget {
  final ThemeModel theme;
  const ThemeSectionWidget({super.key, required this.theme});

  @override
  Widget build(BuildContext context) {
    if (theme.items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: Dimensions.paddingSizeDefault),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    theme.name ?? '',
                    style: robotoBold.copyWith(
                      fontSize: Dimensions.fontSizeLarge,
                    ),
                  ),
                ),
                if (theme.id != null)
                  TextButton(
                    onPressed: () => Get.toNamed(
                      RouteHelper.getCollectionRoute(
                        theme.id!,
                        name: theme.name,
                      ),
                    ),
                    child: Text('see_all'.tr),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 230,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeDefault,
              ),
              itemCount: theme.items.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: Dimensions.paddingSizeSmall),
              itemBuilder: (_, i) =>
                  ItemCardWidget(item: theme.items[i], width: 120),
            ),
          ),
        ],
      ),
    );
  }
}
