import 'package:get/get.dart';
import 'package:homeplus_express/features/store/controllers/store_controller.dart';
import 'package:homeplus_express/features/store/domain/models/shop_status_model.dart';
import 'package:homeplus_express/helper/date_converter_helper.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:homeplus_express/util/styles.dart';

/// Announced maintenance and the selected store's pause, from [StoreController] (status / home).
class StoreStatusBannerWidget extends StatelessWidget {
  const StoreStatusBannerWidget({super.key});

  @override
  Widget build(BuildContext context) => GetBuilder<StoreController>(
    builder: (c) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (c.maintenanceAnnounced)
          _Banner(
            icon: Icons.schedule,
            title: 'maint_scheduled'.trParams({
              'time': DateConverterHelper.dateTimeToDisplay(
                c.maintenance.startsAt,
              ),
            }),
            message: c.maintenance.message,
            error: false,
          ),
        if (c.pause != null) PauseBannerWidget(pause: c.pause!),
      ],
    ),
  );
}

/// "The store paused new orders": reason label, the store's message and the resume time.
class PauseBannerWidget extends StatelessWidget {
  final PauseModel pause;
  const PauseBannerWidget({super.key, required this.pause});

  @override
  Widget build(BuildContext context) {
    final reason = PauseReason.labelKey(pause.reason);
    return _Banner(
      icon: Icons.pause_circle_outline,
      title: reason == null
          ? 'store_paused'.tr
          : '${'store_paused'.tr} · ${reason.tr}',
      message: pause.message,
      footer: pause.resumeAt == null
          ? 'store_paused_until_resumed'.tr
          : 'store_paused_resume_at'.trParams({
              'time': DateConverterHelper.dateTimeToDisplay(pause.resumeAt),
            }),
      error: true,
    );
  }
}

/// Maintenance under way, shown in the cart (CartDto.maintenance).
class MaintenanceBannerWidget extends StatelessWidget {
  final String? message;
  const MaintenanceBannerWidget({super.key, this.message});

  @override
  Widget build(BuildContext context) => _Banner(
    icon: Icons.construction,
    title: 'maint_title'.tr,
    message: message,
    error: true,
  );
}

class _Banner extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String? footer;
  final bool error;

  const _Banner({
    required this.icon,
    required this.title,
    this.message,
    this.footer,
    required this.error,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = error ? scheme.onErrorContainer : scheme.onSecondaryContainer;
    return Material(
      color: error ? scheme.errorContainer : scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeDefault,
          vertical: Dimensions.paddingSizeSmall,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: fg),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: robotoMedium.copyWith(color: fg)),
                  if (message?.trim().isNotEmpty == true)
                    Text(message!, style: TextStyle(color: fg)),
                  if (footer != null)
                    Text(
                      footer!,
                      style: robotoRegular.copyWith(
                        color: fg,
                        fontSize: Dimensions.fontSizeSmall,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
