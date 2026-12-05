import 'package:get/get.dart';
import 'package:homeplus_express/util/dimensions.dart';
import 'package:homeplus_express/util/material.dart';

void showCustomSnackBar(String? message, {bool isError = true}) {
  if (message == null || message.isEmpty) return;
  final scheme = Get.theme.colorScheme;
  Get.closeCurrentSnackbar();
  Get.showSnackbar(
    GetSnackBar(
      backgroundColor: isError ? scheme.error : scheme.inverseSurface,
      messageText: Text(
        message,
        style: TextStyle(
          color: isError ? scheme.onError : scheme.onInverseSurface,
        ),
      ),
      duration: const Duration(seconds: 3),
      snackStyle: SnackStyle.FLOATING,
      margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      borderRadius: Dimensions.radiusDefault,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
    ),
  );
}
