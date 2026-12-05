import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/features/auth/controllers/auth_controller.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// Where an expired session lands. Login itself is the Keycloak page in the browser.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: GetBuilder<AuthController>(
          builder: (auth) => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'app_title'.tr,
                textAlign: TextAlign.center,
                style: robotoBold.copyWith(
                  fontSize: Dimensions.fontSizeOverLarge,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Text('account_guest'.tr, textAlign: TextAlign.center),
              const SizedBox(height: Dimensions.paddingSizeLarge),
              CustomButtonWidget(
                buttonText: 'account_login'.tr,
                isLoading: auth.isLoading,
                onPressed: () async {
                  await auth.login();
                  if (auth.isMember) {
                    Get.offAllNamed(RouteHelper.getDashboardRoute());
                  }
                },
              ),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              CustomButtonWidget(
                buttonText: 'join_later'.tr,
                outlined: true,
                onPressed: () =>
                    Get.offAllNamed(RouteHelper.getDashboardRoute()),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
