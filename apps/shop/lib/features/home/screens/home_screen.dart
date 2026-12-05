import 'package:get/get.dart';
import 'package:homeplus_express/features/inbox/widgets/inbox_bell_widget.dart';
import 'package:homeplus_express/common/widgets/custom_shimmer_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/home/controllers/home_controller.dart';
import 'package:homeplus_express/features/home/widgets/banner_carousel_widget.dart';
import 'package:homeplus_express/features/home/widgets/theme_section_widget.dart';
import 'package:homeplus_express/features/item/controllers/item_controller.dart';
import 'package:homeplus_express/features/notice/widgets/home_notices_widget.dart';
import 'package:homeplus_express/features/store/widgets/store_bar_widget.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

/// C-05 home: store bar (with announced maintenance / store pause), storefront menu (C-22 sub-pages), pinned notices,
/// banners and theme rows of the selected store.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text('app_title'.tr),
      actions: const [InboxBellWidget()],
    ),
    body: GetBuilder<HomeController>(
      builder: (controller) {
        final home = controller.home;
        final List<Widget> content;
        if (home == null && controller.isLoading) {
          content = const [
            SizedBox(
              height: 600,
              child: CustomShimmerListWidget(count: 4, itemHeight: 120),
            ),
          ];
        } else if (home == null) {
          content = [
            SizedBox(
              height: 400,
              child: StateMessageWidget(
                icon: Icons.cloud_off_outlined,
                message: controller.error?.isNetworkError == true
                    ? 'common_offline'.tr
                    : (controller.error?.message ?? 'common_error'.tr),
                onRetry: controller.getHome,
              ),
            ),
          ];
        } else if (home.isEmpty) {
          content = [
            SizedBox(
              height: 300,
              child: StateMessageWidget(message: 'home_empty'.tr),
            ),
          ];
        } else {
          content = [
            if (home.banners.isNotEmpty)
              BannerCarouselWidget(banners: home.banners),
            for (final theme in home.themes) ThemeSectionWidget(theme: theme),
          ];
        }
        return RefreshIndicator(
          onRefresh: () async {
            Get.find<ItemController>().getMenuCategories();
            await controller.getHome();
          },
          child: ListView(
            padding: const EdgeInsets.only(
              bottom: Dimensions.paddingSizeDefault,
            ),
            children: [
              const StoreBarWidget(),
              const _MenuRow(),
              if (home != null) HomeNoticesWidget(notices: home.notices),
              ...content,
            ],
          ),
        );
      },
    ),
  );
}

/// MENU shop categories (Best, new items…) → collection screen.
class _MenuRow extends StatelessWidget {
  const _MenuRow();

  @override
  Widget build(BuildContext context) => GetBuilder<ItemController>(
    builder: (c) {
      final menu = c.menuCategories.where((m) => m.id != null).toList();
      if (menu.isEmpty) {
        return const SizedBox(height: Dimensions.paddingSizeSmall);
      }
      return SizedBox(
        height: 56,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeExtraSmall,
          ),
          itemCount: menu.length,
          separatorBuilder: (_, _) =>
              const SizedBox(width: Dimensions.paddingSizeSmall),
          itemBuilder: (_, i) => ActionChip(
            label: Text(menu[i].name ?? ''),
            onPressed: () => Get.toNamed(
              RouteHelper.getCollectionRoute(menu[i].id!, name: menu[i].name),
            ),
          ),
        ),
      );
    },
  );
}
