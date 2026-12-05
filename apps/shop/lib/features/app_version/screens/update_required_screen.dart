import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_button_widget.dart';
import 'package:homeplus_express/features/app_version/controllers/app_version_controller.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// AP-06 forced update: this build is below minSupportedVersion. There is no way past this screen.
class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    child: Scaffold(
      body: SafeArea(
        child: GetBuilder<AppVersionController>(
          builder: (c) {
            final p = c.policy;
            final notes = p?.releaseNotes ?? '';
            return Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: Dimensions.paddingSizeLarge),
                          Icon(
                            Icons.system_update,
                            size: 64,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: Dimensions.paddingSizeLarge),
                          Text(
                            'ver_required_title'.tr,
                            style: robotoBold.copyWith(
                              fontSize: Dimensions.fontSizeExtraLarge,
                            ),
                          ),
                          const SizedBox(height: Dimensions.paddingSizeSmall),
                          Text(
                            'ver_required_message'.trParams({
                              'current': c.currentVersion ?? '',
                              'version': p?.latestVersion ?? '',
                            }),
                          ),
                          if (notes.isNotEmpty) ...[
                            const SizedBox(
                              height: Dimensions.paddingSizeDefault,
                            ),
                            Text('ver_release_notes'.tr, style: robotoMedium),
                            const SizedBox(
                              height: Dimensions.paddingSizeExtraSmall,
                            ),
                            Text(notes),
                          ],
                        ],
                      ),
                    ),
                  ),
                  CustomButtonWidget(
                    buttonText: 'ver_update'.tr,
                    icon: Icons.open_in_new,
                    onPressed: () => c.openStore(p),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}
