import 'package:homeplus_express/api/token_storage.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/auth/domain/models/member_model.dart';

abstract class AuthRepositoryInterface {
  /// Opens the realm login page (PKCE). Null when the user cancels.
  Future<Tokens?> authorize();
  Future<void> endSession(String idToken);

  Future<Tokens?> getTokens();
  Future<void> saveTokens(Tokens? tokens);

  Future<ApiResult<MemberModel>> getMember();
  Future<ApiResult<MemberModel>> join(JoinBody body);

  /// Interim 19+ stub (MEM_009 when switched off); the real identity check replaces it later.
  Future<ApiResult<MemberModel>> verifyAge();
}
