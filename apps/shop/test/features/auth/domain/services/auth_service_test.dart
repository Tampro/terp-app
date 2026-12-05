import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:homeplus_express/api/token_storage.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/auth/domain/models/auth_state.dart';
import 'package:homeplus_express/features/auth/domain/models/member_model.dart';
import 'package:homeplus_express/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:homeplus_express/features/auth/domain/services/auth_service.dart';

class _FakeRepo implements AuthRepositoryInterface {
  Tokens? tokens;
  ApiResult<MemberModel> member;
  JoinBody? joined;
  _FakeRepo({required this.member});

  @override
  Future<Tokens?> authorize() async =>
      const Tokens(accessToken: 'a', refreshToken: 'r');
  @override
  Future<void> endSession(String idToken) async {}
  @override
  Future<Tokens?> getTokens() async => tokens;
  @override
  Future<void> saveTokens(Tokens? t) async => tokens = t;
  @override
  Future<ApiResult<MemberModel>> getMember() async => member;
  @override
  Future<ApiResult<MemberModel>> join(JoinBody body) async {
    joined = body;
    return const ApiResult(statusCode: 200, data: MemberModel());
  }

  @override
  Future<ApiResult<MemberModel>> verifyAge() async =>
      const ApiResult(statusCode: 200, data: MemberModel(ageVerified: true));
}

void main() {
  test('404 MEM_004 after login means the customer must join', () async {
    final repo = _FakeRepo(
      member: const ApiResult(statusCode: 404, result: false, code: 'MEM_004'),
    );
    final state = await AuthService(authRepository: repo).login();
    expect(state?.status, AuthStatus.needsJoin);
    expect(repo.tokens?.accessToken, 'a');
  });

  test('restore without tokens is a guest', () async {
    final repo = _FakeRepo(member: const ApiResult(statusCode: 200));
    expect(
      (await AuthService(authRepository: repo).restore()).status,
      AuthStatus.guest,
    );
  });

  test('join sends terms, privacy and the 2026-11 versions', () async {
    final repo = _FakeRepo(member: const ApiResult(statusCode: 200));
    await AuthService(authRepository: repo).join(marketingAgreed: true);
    expect(repo.joined?.toJson(), {
      'termsAgreed': true,
      'privacyAgreed': true,
      'marketingAgreed': true,
      'termsVersion': '2026-11',
      'privacyVersion': '2026-11',
    });
  });

  test('display name comes from the ID token', () {
    String part(Map<String, dynamic> m) =>
        base64Url.encode(utf8.encode(jsonEncode(m))).replaceAll('=', '');
    final token = '${part({'alg': 'none'})}.${part({'name': '김민수'})}.sig';
    expect(AuthService.nameFromIdToken(token), '김민수');
    expect(AuthService.nameFromIdToken('garbage'), isNull);
  });
}
