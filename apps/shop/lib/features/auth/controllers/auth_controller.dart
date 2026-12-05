import 'package:get/get.dart';
import 'package:homeplus_express/api/api_checker.dart';
import 'package:homeplus_express/common/widgets/custom_snackbar_widget.dart';
import 'package:homeplus_express/features/auth/domain/models/auth_state.dart';
import 'package:homeplus_express/features/auth/domain/services/auth_service_interface.dart';
import 'package:homeplus_express/helper/route_helper.dart';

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
