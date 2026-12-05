import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/auth/domain/models/auth_state.dart';
import 'package:homeplus_express/features/auth/domain/models/member_model.dart';

abstract class AuthServiceInterface {
  /// Session at start: guest when there is no token or it no longer works.
  Future<AuthState> restore();

  /// Null when the user cancelled the login page.
  Future<AuthState?> login();
  Future<ApiResult<MemberModel>> join({required bool marketingAgreed});
  Future<void> logout();
  Future<ApiResult<MemberModel>> verifyAge();
  Future<String?> displayName();
}
