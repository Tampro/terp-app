import 'package:get/get.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/helper/route_helper.dart';

class ApiChecker {
  /// Shows the backend's localized message; 401 (session gone) goes to login.
  static void checkApi(ApiResult<dynamic> result) {
    if (result.statusCode == 401) {
      showCustomSnackBar('auth_session_expired'.tr);
      Get.offAllNamed(RouteHelper.getLoginRoute());
    } else if (result.isNetworkError) {
      showCustomSnackBar('common_offline'.tr);
    } else {
      showCustomSnackBar(result.message ?? 'common_error'.tr);
    }
  }
}
