import 'dart:async';
import 'dart:convert';

import 'package:get/get.dart';
import 'package:homeplus_express/api/token_storage.dart';
import 'package:homeplus_express/common/models/api_result.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

/// Trades a refresh token for new tokens; null = refused.
typedef TokenRefresher = Future<Tokens?> Function(String refreshToken);

/// HTTP client for terp-be. Unwraps the `ApiMessage` envelope into [ApiResult], adds the locale / timezone / bearer
/// headers and refreshes the customer token once on 401. Never logs headers, tokens or bodies.
class ApiClient extends GetxService {
  final String baseUrl;
  final TokenStorage tokenStorage;
  final TokenRefresher refresher;
  final http.Client _http;
  final Duration timeout;

  String languageCode;
  String? timezone;

  /// Called once when the session is gone (refresh failed): the app shows login.
  void Function()? onSessionExpired;

  Future<bool>? _refreshing;

  ApiClient({
    required this.baseUrl,
    required this.tokenStorage,
    required this.refresher,
    http.Client? client,
    this.languageCode = 'ko',
    this.timezone,
    this.timeout = const Duration(seconds: 30),
  }) : _http = client ?? http.Client();

  Future<ApiResult<T>> getData<T>(
    String path, {
    Map<String, dynamic>? query,
    T Function(dynamic data)? parse,
    bool auth = true,
  }) => request('GET', path, query: query, parse: parse, auth: auth);

  Future<ApiResult<T>> postData<T>(
    String path,
    Object? body, {
    T Function(dynamic data)? parse,
  }) => request('POST', path, body: body, parse: parse);

  Future<ApiResult<T>> putData<T>(
    String path,
    Object? body, {
    T Function(dynamic data)? parse,
  }) => request('PUT', path, body: body, parse: parse);

  Future<ApiResult<T>> deleteData<T>(
    String path, {
    T Function(dynamic data)? parse,
  }) => request('DELETE', path, parse: parse);

  Future<ApiResult<T>> request<T>(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
    T Function(dynamic data)? parse,
    bool auth = true,
    bool retry = true,
  }) => _send(
    (token) {
      final req = http.Request(method, _uri(path, query))
        ..headers.addAll(_headers(token, hasBody: body != null));
      if (body != null) req.body = jsonEncode(body);
      return req;
    },
    parse: parse,
    auth: auth,
    retry: retry,
  );

  /// One file as `multipart/form-data` part [field] (POST), with the same headers and 401 refresh as [request]. The
  /// bytes are kept so the request can be rebuilt for the retry.
  Future<ApiResult<T>> postMultipart<T>(
    String path, {
    required String field,
    required List<int> bytes,
    required String fileName,
    String? contentType,
    T Function(dynamic data)? parse,
  }) => _send((token) {
    final req = http.MultipartRequest('POST', _uri(path, null))
      ..headers.addAll(_headers(token, hasBody: false))
      ..files.add(
        http.MultipartFile.fromBytes(
          field,
          bytes,
          filename: fileName,
          contentType: contentType == null
              ? null
              : MediaType.parse(contentType),
        ),
      );
    return req;
  }, parse: parse);

  Future<ApiResult<T>> _send<T>(
    http.BaseRequest Function(String? token) build, {
    T Function(dynamic data)? parse,
    bool auth = true,
    bool retry = true,
  }) async {
    final tokens = auth ? await tokenStorage.read() : null;
    final sentToken = tokens?.accessToken;

    final http.Response response;
    try {
      response = await http.Response.fromStream(
        await _http.send(build(sentToken)).timeout(timeout),
      ).timeout(timeout);
    } catch (_) {
      return ApiResult<T>.network();
    }

    if (response.statusCode == 401 && sentToken != null && retry) {
      if (await _refreshFor(sentToken)) {
        return _send(build, parse: parse, auth: auth, retry: false);
      }
    }
    return _unwrap<T>(response, parse);
  }

  Uri _uri(String path, Map<String, dynamic>? query) {
    final uri = Uri.parse(baseUrl + path);
    final params = <String, String>{
      ...uri.queryParameters,
      for (final e in (query ?? const {}).entries)
        if (e.value != null && e.value.toString().isNotEmpty)
          e.key: e.value.toString(),
    };
    return params.isEmpty ? uri : uri.replace(queryParameters: params);
  }

  Map<String, String> _headers(String? token, {required bool hasBody}) => {
    'Accept': 'application/json',
    'Accept-Language': languageCode,
    'X-Client-Timezone': ?timezone,
    if (hasBody) 'Content-Type': 'application/json; charset=utf-8',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  /// One refresh in flight for all concurrent 401s: refresh tokens rotate, so a second use would log the user out.
  Future<bool> _refreshFor(String expiredAccessToken) async {
    final current = await tokenStorage.read();
    // Someone already refreshed while this request was in flight: just retry with the new token.
    if (current != null && current.accessToken != expiredAccessToken) {
      return true;
    }
    return _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
  }

  Future<bool> _refresh() async {
    final current = await tokenStorage.read();
    final refreshToken = current?.refreshToken;
    Tokens? next;
    if (refreshToken != null) {
      try {
        next = await refresher(refreshToken);
      } catch (_) {
        next = null;
      }
    }
    if (next == null) {
      await tokenStorage.write(null);
      onSessionExpired?.call();
      return false;
    }
    await tokenStorage.write(next);
    return true;
  }

  ApiResult<T> _unwrap<T>(
    http.Response response,
    T Function(dynamic data)? parse,
  ) {
    dynamic json;
    if (response.bodyBytes.isNotEmpty) {
      try {
        json = jsonDecode(utf8.decode(response.bodyBytes));
      } catch (_) {
        json = null;
      }
    }
    final envelope = json is Map<String, dynamic> ? json : const {};
    final ok = response.statusCode >= 200 && response.statusCode < 300;
    final rawData = envelope['data'];
    final errors = envelope['errors'];
    return ApiResult<T>(
      statusCode: response.statusCode,
      result: ok && envelope['result'] != false,
      code: envelope['code']?.toString(),
      message: envelope['message']?.toString(),
      data: rawData == null
          ? null
          : (parse != null ? parse(rawData) : rawData as T?),
      errors: errors is List
          ? errors
                .whereType<Map<String, dynamic>>()
                .map(FieldError.fromJson)
                .toList()
          : const [],
    );
  }

  @override
  void onClose() {
    _http.close();
    super.onClose();
  }
}

/// Refresh against the customer realm's token endpoint (form-encoded, public client).
TokenRefresher keycloakRefresher({
  required http.Client client,
  required String tokenEndpoint,
  required String clientId,
}) {
  return (refreshToken) async {
    final response = await client
        .post(
          Uri.parse(tokenEndpoint),
          headers: {'Accept': 'application/json'},
          body: {
            'grant_type': 'refresh_token',
            'refresh_token': refreshToken,
            'client_id': clientId,
          },
        )
        .timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) return null;
    return Tokens.fromKeycloak(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  };
}
