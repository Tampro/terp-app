import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:get/get.dart';
import 'package:homeplus_express/api/api_client.dart';
import 'package:homeplus_express/api/token_storage.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:homeplus_express/features/auth/domain/models/member_model.dart';
import 'package:homeplus_express/features/auth/domain/repositories/auth_repository_interface.dart';
import 'package:homeplus_express/util/app_constants.dart';

class AuthRepository implements AuthRepositoryInterface {
  final ApiClient apiClient;
  final FlutterAppAuth appAuth;
  AuthRepository({required this.apiClient, required this.appAuth});

  static const _serviceConfiguration = AuthorizationServiceConfiguration(
    authorizationEndpoint: AppConstants.authorizationEndpoint,
    tokenEndpoint: AppConstants.tokenEndpoint,
    endSessionEndpoint: AppConstants.endSessionEndpoint,
  );

  /// Local Keycloak runs on plain http (emulator 10.0.2.2).
  static final bool _insecure = AppConstants.keycloakUrl.startsWith('http:');

  @override
  Future<Tokens?> authorize() async {
    try {
      // AppAuth always sends a PKCE S256 challenge for the code flow.
      final response = await appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          AppConstants.clientId,
          AppConstants.redirectUri,
          serviceConfiguration: _serviceConfiguration,
          scopes: AppConstants.scopes,
          allowInsecureConnections: _insecure,
          // Show the Keycloak login page in the app's language.
          additionalParameters: {
            'ui_locales':
                Get.locale?.languageCode ?? AppConstants.defaultLanguage,
          },
        ),
      );
      final access = response.accessToken;
      if (access == null) return null;
      return Tokens(
        accessToken: access,
        refreshToken: response.refreshToken,
        idToken: response.idToken,
      );
    } on FlutterAppAuthUserCancelledException {
      return null;
    }
  }

  @override
  Future<void> endSession(String idToken) async {
    await appAuth.endSession(
      EndSessionRequest(
        idTokenHint: idToken,
        postLogoutRedirectUrl: AppConstants.redirectUri,
        serviceConfiguration: _serviceConfiguration,
        allowInsecureConnections: _insecure,
      ),
    );
  }

  @override
  Future<Tokens?> getTokens() => apiClient.tokenStorage.read();

  @override
  Future<void> saveTokens(Tokens? tokens) =>
      apiClient.tokenStorage.write(tokens);

  @override
  Future<ApiResult<MemberModel>> getMember() => apiClient.getData(
    AppConstants.member,
    parse: (d) => MemberModel.fromJson(d as Map<String, dynamic>),
  );

  /// member-service MemberController: `POST /v1/shop/{slug}/me` (join).
  @override
  Future<ApiResult<MemberModel>> join(JoinBody body) => apiClient.postData(
    AppConstants.member,
    body.toJson(),
    parse: (d) => MemberModel.fromJson(d as Map<String, dynamic>),
  );

  @override
  Future<ApiResult<MemberModel>> verifyAge() => apiClient.postData(
    AppConstants.ageVerification,
    null,
    parse: (d) => MemberModel.fromJson(d as Map<String, dynamic>),
  );
}
