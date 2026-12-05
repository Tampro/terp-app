import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_loader_widget.dart';
import 'package:homeplus_express/features/splash/controllers/splash_controller.dart';
import 'package:homeplus_express/util/app_constants.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Get.find<SplashController>().init();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            AppConstants.appName,
            style: robotoBold.copyWith(
              fontSize: Dimensions.fontSizeOverLarge,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeLarge),
          const CustomLoaderWidget(),
        ],
      ),
    ),
  );
}
