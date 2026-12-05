import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_shimmer_widget.dart';
import 'package:homeplus_express/common/widgets/state_message_widget.dart';
import 'package:homeplus_express/features/home/controllers/home_controller.dart';
import 'package:homeplus_express/features/home/widgets/banner_carousel_widget.dart';
import 'package:homeplus_express/features/home/widgets/theme_section_widget.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('app_title'.tr)),
    body: GetBuilder<HomeController>(
      builder: (controller) {
        final home = controller.home;
        final Widget body;
        if (home == null && controller.isLoading) {
          body = const CustomShimmerListWidget(count: 4, itemHeight: 120);
        } else if (home == null) {
          body = StateMessageWidget(
            icon: Icons.cloud_off_outlined,
            message: controller.error?.isNetworkError == true
                ? 'common_offline'.tr
                : (controller.error?.message ?? 'common_error'.tr),
            onRetry: controller.getHome,
          );
        } else if (home.isEmpty) {
          body = StateMessageWidget(message: 'home_empty'.tr);
        } else {
          body = ListView(
            padding: const EdgeInsets.symmetric(
              vertical: Dimensions.paddingSizeDefault,
            ),
            children: [
              if (home.banners.isNotEmpty)
                BannerCarouselWidget(banners: home.banners),
              for (final theme in home.themes) ThemeSectionWidget(theme: theme),
            ],
          );
        }
        return RefreshIndicator(onRefresh: controller.getHome, child: body);
      },
    ),
  );
}
