import 'dart:convert';

import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/auth/domain/models/auth_state.dart';
import 'package:homeplus_express/features/auth/domain/models/member_model.dart';
import 'package:homeplus_express/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:homeplus_express/features/auth/domain/services/auth_service_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class AuthService implements AuthServiceInterface {
  final AuthRepositoryInterface authRepository;
  AuthService({required this.authRepository});

  /// GET me → 404 (MEM_004) means "logged in, not a member of this shop yet".
  static bool isNotMember(ApiResult<dynamic> result) =>
      result.statusCode == 404 || result.code == 'MEM_004';

  @override
  Future<AuthState> restore() async {
    final tokens = await authRepository.getTokens();
    if (tokens == null) return const AuthState.guest();
    final state = await _membership();
    if (state == null) {
      // Token refused or backend down: browse as a guest; tokens stay unless refresh failed.
      return const AuthState.guest();
    }
    return state;
  }

  @override
  Future<AuthState?> login() async {
    final tokens = await authRepository.authorize();
    if (tokens == null) return null;
    await authRepository.saveTokens(tokens);
    return await _membership() ?? const AuthState.guest();
  }

  Future<AuthState?> _membership() async {
    final result = await authRepository.getMember();
    final name = await displayName();
    if (result.isSuccess) {
      return AuthState(
        AuthStatus.member,
        member: result.data,
        displayName: name,
      );
    }
    if (isNotMember(result)) {
      return AuthState(AuthStatus.needsJoin, displayName: name);
    }
    return null;
  }

  @override
  Future<ApiResult<MemberModel>> join({required bool marketingAgreed}) =>
      authRepository.join(
        JoinBody(
          marketingAgreed: marketingAgreed,
          termsVersion: AppConstants.termsVersion,
          privacyVersion: AppConstants.privacyVersion,
        ),
      );

  @override
  Future<ApiResult<MemberModel>> verifyAge() => authRepository.verifyAge();

  @override
  Future<void> logout() async {
    final idToken = (await authRepository.getTokens())?.idToken;
    await authRepository.saveTokens(null);
    if (idToken != null) {
      try {
        await authRepository.endSession(idToken);
      } catch (_) {
        // Local logout already done; the Keycloak session simply expires.
      }
    }
  }

  @override
  Future<String?> displayName() async =>
      nameFromIdToken((await authRepository.getTokens())?.idToken);

  /// Reads `name` / `preferred_username` / `email` from the ID token payload (no signature check: display only).
  static String? nameFromIdToken(String? idToken) {
    final parts = idToken?.split('.');
    if (parts == null || parts.length != 3) return null;
    try {
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      ) as Map<String, dynamic>;
      for (final key in const ['name', 'preferred_username', 'email']) {
        final value = payload[key];
        if (value is String && value.isNotEmpty) return value;
      }
    } catch (_) {}
    return null;
  }
}
