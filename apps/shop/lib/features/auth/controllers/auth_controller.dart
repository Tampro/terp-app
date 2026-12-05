import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/auth/domain/models/auth_state.dart';
import 'package:homeplus_express/features/auth/domain/services/auth_service_interface.dart';
import 'package:homeplus_express/helper/route_helper.dart';
import 'package:homeplus_express/util/material.dart';

class AuthController extends GetxController {
  final AuthServiceInterface authService;
  AuthController({required this.authService});

  AuthState state = const AuthState.guest();
  bool isLoading = false;

  bool get isLoggedIn => state.status != AuthStatus.guest;
  bool get isMember => state.status == AuthStatus.member;

  Future<void> restore() async {
    state = await authService.restore();
    update();
  }

  Future<void> login() async {
    if (isLoading) return;
    _setLoading(true);
    try {
      final next = await authService.login();
      if (next == null) return; // cancelled
      state = next;
      if (next.status == AuthStatus.needsJoin) {
        Get.toNamed(RouteHelper.getJoinRoute());
      }
    } catch (_) {
      showCustomSnackBar('auth_login_failed'.tr);
    } finally {
      _setLoading(false);
    }
  }

  /// Returns true when the customer is now a member.
  Future<bool> join({required bool marketingAgreed}) async {
    _setLoading(true);
    final result = await authService.join(marketingAgreed: marketingAgreed);
    if (result.isSuccess) {
      state = AuthState(
        AuthStatus.member,
        member: result.data,
        displayName: state.displayName,
      );
    } else {
      ApiChecker.checkApi(result);
    }
    _setLoading(false);
    return result.isSuccess;
  }

  bool get isAgeVerified => state.member?.ageVerified == true;

  /// Guest → login; logged in but not a member → join screen. Returns true when already a member.
  bool requireMember() {
    if (isMember) return true;
    if (isLoggedIn) {
      Get.toNamed(RouteHelper.getJoinRoute());
    } else {
      login();
    }
    return false;
  }

  /// 19+ (FR-COM-003, same as the old app): asks, then calls the interim stub endpoint. Returns true when verified.
  /// [force]: the backend refused (ORD_029) although the cached member says verified.
  Future<bool> askAgeVerification({String? message, bool force = false}) async {
    if (isAgeVerified && !force) return true;
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('age_title'.tr),
        content: Text(message ?? 'item_19_required'.tr),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('common_cancel'.tr),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text('age_verify'.tr),
          ),
        ],
      ),
    );
    if (ok != true) return false;
    final result = await authService.verifyAge();
    if (!result.isSuccess) {
      ApiChecker.checkApi(result);
      return false;
    }
    state = AuthState(
      AuthStatus.member,
      member: result.data,
      displayName: state.displayName,
    );
    update();
    return true;
  }

  Future<void> logout() async {
    await authService.logout();
    state = const AuthState.guest();
    update();
  }

  /// The API client could not refresh the token: tokens are already cleared.
  void onSessionExpired() {
    state = const AuthState.guest();
    update();
  }

  void _setLoading(bool value) {
    isLoading = value;
    update();
  }
}
