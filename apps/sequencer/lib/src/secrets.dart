import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';

/// Keeps small secrets, such as tokens, where the platform protects them.
abstract interface class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// The system's keyring on Linux, the Keystore on Android.
class PlatformSecretStore implements SecretStore {
  const PlatformSecretStore([this._storage = const FlutterSecureStorage()]);

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);

  @override
  Future<void> delete(String key) => _storage.delete(key: key);
}

class MemorySecretStore implements SecretStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);
}

/// Stores the Google tokens as one JSON value in a [SecretStore].
class SecretTokenStore implements TokenStore {
  const SecretTokenStore(this._secrets);

  static const key = 'google_tokens';

  final SecretStore _secrets;

  @override
  Future<TokenSet?> read() async {
    final raw = await _secrets.read(key);
    if (raw == null) return null;
    try {
      return TokenSet.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  @override
  Future<void> write(TokenSet tokens) =>
      _secrets.write(key, jsonEncode(tokens.toJson()));

  @override
  Future<void> clear() => _secrets.delete(key);
}
