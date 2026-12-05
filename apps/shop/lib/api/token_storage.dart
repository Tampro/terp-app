import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Customer realm tokens (Keycloak).
class Tokens {
  final String accessToken;
  final String? refreshToken;
  final String? idToken;

  const Tokens({required this.accessToken, this.refreshToken, this.idToken});

  factory Tokens.fromJson(Map<String, dynamic> json) => Tokens(
    accessToken: json['accessToken'] as String,
    refreshToken: json['refreshToken'] as String?,
    idToken: json['idToken'] as String?,
  );

  /// Keycloak token endpoint answer (snake_case).
  static Tokens? fromKeycloak(Map<String, dynamic> json) {
    final access = json['access_token'];
    if (access is! String || access.isEmpty) return null;
    return Tokens(
      accessToken: access,
      refreshToken: json['refresh_token'] as String?,
      idToken: json['id_token'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'idToken': idToken,
  };
}

/// Where tokens live: secure storage in the app, memory in tests.
abstract class TokenStorage {
  Future<Tokens?> read();
  Future<void> write(Tokens? tokens);
}

class MemoryTokenStorage implements TokenStorage {
  Tokens? _tokens;
  MemoryTokenStorage([this._tokens]);

  @override
  Future<Tokens?> read() async => _tokens;

  @override
  Future<void> write(Tokens? tokens) async => _tokens = tokens;
}

/// Keychain / Keystore backed storage with an in-memory cache.
class SecureTokenStorage implements TokenStorage {
  final FlutterSecureStorage _storage;
  final String key;
  Tokens? _cache;
  bool _loaded = false;

  SecureTokenStorage(this._storage, {required this.key});

  @override
  Future<Tokens?> read() async {
    if (_loaded) return _cache;
    try {
      final raw = await _storage.read(key: key);
      _cache = raw == null
          ? null
          : Tokens.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      // Unreadable (e.g. keystore reset after reinstall): treat as logged out.
      _cache = null;
    }
    _loaded = true;
    return _cache;
  }

  @override
  Future<void> write(Tokens? tokens) async {
    _cache = tokens;
    _loaded = true;
    if (tokens == null) {
      await _storage.delete(key: key);
    } else {
      await _storage.write(key: key, value: jsonEncode(tokens.toJson()));
    }
  }
}
