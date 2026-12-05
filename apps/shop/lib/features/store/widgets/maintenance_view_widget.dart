import 'package:get/get.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// Full-screen maintenance page (AP-07, FR-COM-005) shown by the dashboard while maintenance is active: the message,
/// the end time when known, a retry that reads the status again, and the notices (still public during maintenance).
class MaintenanceViewWidget extends StatelessWidget {
  const MaintenanceViewWidget({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<StoreController>(
    builder: (c) {
      final m = c.maintenance;
      final scheme = Theme.of(context).colorScheme;
      return SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.construction, size: 64, color: scheme.primary),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                Text(
                  'maint_title'.tr,
                  textAlign: TextAlign.center,
                  style: robotoBold.copyWith(
                    fontSize: Dimensions.fontSizeExtraLarge,
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Text(
                  m.message?.trim().isNotEmpty == true
                      ? m.message!
                      : 'maint_default_message'.tr,
                  textAlign: TextAlign.center,
                ),
                if (m.endsAt != null) ...[
                  const SizedBox(height: Dimensions.paddingSizeSmall),
                  Text(
                    'maint_until'.trParams({
                      'time': DateConverterHelper.dateTimeToDisplay(m.endsAt),
                    }),
                    textAlign: TextAlign.center,
                    style: robotoMedium.copyWith(color: scheme.primary),
                  ),
                ],
                const SizedBox(height: Dimensions.paddingSizeLarge),
                FilledButton.icon(
                  onPressed: c.isCheckingStatus ? null : c.refreshStatus,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(
                      Dimensions.touchTarget * 3,
                      Dimensions.touchTarget,
                    ),
                  ),
                  icon: c.isCheckingStatus
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                  label: Text('maint_retry'.tr),
                ),
                TextButton(
                  onPressed: () => Get.toNamed(RouteHelper.getNoticesRoute()),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(
                      Dimensions.touchTarget,
                      Dimensions.touchTarget,
                    ),
                  ),
                  child: Text('notice_title'.tr),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
