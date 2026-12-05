import 'package:get/get.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/app_version/domain/models/app_version_model.dart';
import 'package:homeplus_express/features/app_version/domain/services/app_version_service_interface.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// AP-06 version check at start, and the version shown in the account footer.
class AppVersionController extends GetxController {
  final AppVersionServiceInterface appVersionService;
  AppVersionController({required this.appVersionService});

  /// The running version, for the account footer.
  String? currentVersion;

  /// The policy of the last check that asks for an update (REQUIRED or OPTIONAL).
  AppVersionModel? policy;

  Future<AppVersionModel?> check() async {
    currentVersion = await appVersionService.getCurrentVersion();
    policy = await appVersionService.check();
    update();
    return policy;
  }

  Future<void> loadCurrentVersion() async {
    if (currentVersion != null) return;
    currentVersion = await appVersionService.getCurrentVersion();
    update();
  }

  /// The skippable update dialog, once per latestVersion.
  Future<void> offerOptional(AppVersionModel p) async {
    if (p.update != AppUpdate.optional || !appVersionService.shouldOffer(p)) {
      return;
    }
    final update = await Get.dialog<bool>(
      AlertDialog(
        title: Text('ver_optional_title'.tr),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ver_optional_message'.trParams({
                  'version': p.latestVersion ?? '',
                }),
              ),
              if ((p.releaseNotes ?? '').isNotEmpty) ...[
                const SizedBox(height: Dimensions.paddingSizeSmall),
                Text(p.releaseNotes!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('ver_later'.tr),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text('ver_update'.tr),
          ),
        ],
      ),
    );
    if (update == true) {
      await openStore(p);
    } else {
      await appVersionService.dismiss(p);
    }
  }

  /// Opens the store page of [p]; a snackbar when there is none or it cannot be opened.
  Future<void> openStore(AppVersionModel? p) async {
    final uri = Uri.tryParse(p?.storeUrl ?? '');
    var opened = false;
    if (uri != null && uri.scheme == 'https') {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        opened = false;
      }
    }
    if (!opened) showCustomSnackBar('ver_store_unavailable'.tr);
  }
}
