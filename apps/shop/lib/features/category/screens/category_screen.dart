import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_shimmer_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/category/controllers/category_controller.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/theme/brand_colors.dart';
import 'package:homeplus_express/util/material.dart';

/// Category list → items of the category at the selected store (C-07).
class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('tab_categories'.tr)),
    body: GetBuilder<CategoryController>(
      builder: (controller) {
        final categories = controller.categories;
        final Widget body;
        if (categories == null && controller.isLoading) {
          body = const CustomShimmerListWidget();
        } else if (categories == null) {
          body = StateMessageWidget(
            icon: Icons.cloud_off_outlined,
            message: controller.error?.isNetworkError == true
                ? 'common_offline'.tr
                : (controller.error?.message ?? 'common_error'.tr),
            onRetry: controller.getCategories,
          );
        } else if (categories.isEmpty) {
          body = StateMessageWidget(message: 'category_empty'.tr);
        } else {
          body = ListView.separated(
            itemCount: categories.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) => ListTile(
              leading: CircleAvatar(
                radius: 8,
                backgroundColor:
                    brandColor(categories[i].color) ??
                    Theme.of(context).colorScheme.primary,
              ),
              title: Text(categories[i].name ?? ''),
              trailing: const Icon(Icons.chevron_right),
              onTap: categories[i].id == null
                  ? null
                  : () => Get.toNamed(
                      RouteHelper.getCategoryItemsRoute(
                        categories[i].id!,
                        name: categories[i].name,
                      ),
                    ),
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: controller.getCategories,
          child: body,
        );
      },
    ),
  );
}
