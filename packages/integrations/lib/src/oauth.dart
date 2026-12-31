/// OAuth 2.0 for a Google account: tokens, refresh, and an authorised client.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

/// What the app asks Google for.
///
/// [clientSecret] is the one Google gives a Desktop app client. Google does
/// not treat it as a secret, but it should still be kept out of source control.
class OAuthConfig {
  const OAuthConfig({
    required this.clientId,
    this.clientSecret,
    this.scopes = defaultScopes,
    this.authEndpoint = 'https://accounts.google.com/o/oauth2/v2/auth',
    this.tokenEndpoint = 'https://oauth2.googleapis.com/token',
    this.revokeEndpoint = 'https://oauth2.googleapis.com/revoke',
  });

  /// Read and write events, list calendars, and know which account this is.
  static const List<String> defaultScopes = [
    'openid',
    'email',
    'https://www.googleapis.com/auth/calendar.events',
    'https://www.googleapis.com/auth/calendar.calendarlist.readonly',
  ];

  final String clientId;
  final String? clientSecret;
  final List<String> scopes;
  final String authEndpoint;
  final String tokenEndpoint;
  final String revokeEndpoint;
}

/// The tokens for a signed-in account.
class TokenSet {
  const TokenSet({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    this.scope = '',
    this.email,
  });

  factory TokenSet.fromJson(Map<String, dynamic> j) => TokenSet(
    accessToken: j['access_token'] as String,
    refreshToken: j['refresh_token'] as String?,
    expiresAt: DateTime.parse(j['expires_at'] as String).toUtc(),
    scope: (j['scope'] as String?) ?? '',
    email: j['email'] as String?,
  );

  final String accessToken;

  /// Needed to get new access tokens. Google sends it only the first time.
  final String? refreshToken;
  final DateTime expiresAt;
  final String scope;
  final String? email;

  Map<String, dynamic> toJson() => {
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'expires_at': expiresAt.toUtc().toIso8601String(),
    'scope': scope,
    'email': email,
  };

  bool expiresWithin(DateTime now, Duration margin) =>
      !expiresAt.isAfter(now.add(margin));
}

/// Where tokens are kept between runs.
abstract interface class TokenStore {
  Future<TokenSet?> read();
  Future<void> write(TokenSet tokens);
  Future<void> clear();
}

class MemoryTokenStore implements TokenStore {
  TokenSet? _tokens;

  @override
  Future<TokenSet?> read() async => _tokens;

  @override
  Future<void> write(TokenSet tokens) async => _tokens = tokens;

  @override
  Future<void> clear() async => _tokens = null;
}

/// There is no usable sign-in. The user has to sign in again.
class SignedOut implements Exception {
  const SignedOut([this.reason = 'Not signed in']);

  final String reason;

  @override
  String toString() => reason;
}

/// Google refused a request, or sent something unexpected.
class OAuthException implements Exception {
  const OAuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

String _b64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

/// A random PKCE verifier and its challenge. The challenge goes to Google
/// first; the verifier proves later that the same app is asking for tokens.
({String verifier, String challenge}) newPkce(Random random) {
  final verifier = _b64(List.generate(48, (_) => random.nextInt(256)));
  return (
    verifier: verifier,
    challenge: _b64(sha256.convert(utf8.encode(verifier)).bytes),
  );
}

/// A random value that ties a sign-in response to the request that began it.
String newState(Random random) =>
    _b64(List.generate(24, (_) => random.nextInt(256)));

/// The address the user is sent to in order to approve access.
Uri authorizationUrl(
  OAuthConfig c, {
  required String redirectUri,
  required String challenge,
  required String state,
}) => Uri.parse(c.authEndpoint).replace(
  queryParameters: {
    'client_id': c.clientId,
    'redirect_uri': redirectUri,
    'response_type': 'code',
    'scope': c.scopes.join(' '),
    'code_challenge': challenge,
    'code_challenge_method': 'S256',
    'state': state,
    'access_type': 'offline',
    'prompt': 'consent',
  },
);

/// Gets, refreshes and revokes tokens.
class OAuthTokens {
  OAuthTokens(this.config, this.store, this._http, {DateTime Function()? clock})
    : _now = clock ?? (() => DateTime.now().toUtc());

  final OAuthConfig config;
  final TokenStore store;
  final http.Client _http;
  final DateTime Function() _now;
  Future<TokenSet>? _refreshing;

  static String? _emailOf(String? idToken) {
    if (idToken == null) return null;
    final parts = idToken.split('.');
    if (parts.length < 2) return null;
    try {
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      ) as Map<String, dynamic>;
      return payload['email'] as String?;
    } on FormatException {
      return null;
    }
  }

  Future<Map<String, dynamic>> _post(Map<String, String> form) async {
    final r = await _http.post(
      Uri.parse(config.tokenEndpoint),
      body: {
        'client_id': config.clientId,
        'client_secret': ?config.clientSecret,
        ...form,
      },
    );
    Map<String, dynamic> body;
    try {
      body = jsonDecode(r.body) as Map<String, dynamic>;
    } on FormatException {
      throw OAuthException(
        'Google sent an unreadable answer (${r.statusCode})',
      );
    }
    if (r.statusCode == 200) return body;
    final error = body['error'] as String? ?? 'error';
    if (error == 'invalid_grant') {
      throw const SignedOut(
        'Google no longer accepts this sign-in. Sign in again.',
      );
    }
    throw OAuthException('${body['error_description'] ?? error}');
  }

  TokenSet _fromResponse(Map<String, dynamic> j, {TokenSet? previous}) =>
      TokenSet(
        accessToken: j['access_token'] as String,
        refreshToken: (j['refresh_token'] as String?) ?? previous?.refreshToken,
        expiresAt: _now().add(
          Duration(seconds: (j['expires_in'] as num?)?.toInt() ?? 3600),
        ),
        scope: (j['scope'] as String?) ?? previous?.scope ?? '',
        email: _emailOf(j['id_token'] as String?) ?? previous?.email,
      );

  /// Trades the code Google sent back for tokens, and keeps them.
  Future<TokenSet> exchange({
    required String code,
    required String verifier,
    required String redirectUri,
  }) async {
    final body = await _post({
      'grant_type': 'authorization_code',
      'code': code,
      'code_verifier': verifier,
      'redirect_uri': redirectUri,
    });
    final tokens = _fromResponse(body);
    if (tokens.refreshToken == null) {
      throw const OAuthException(
        'Google did not allow the app to stay signed in. Try again and approve every request.',
      );
    }
    await store.write(tokens);
    return tokens;
  }

  /// A valid access token, refreshed first if it is about to expire.
  Future<String> accessToken({bool force = false}) async {
    final current = await store.read();
    if (current == null) throw const SignedOut();
    if (!force && !current.expiresWithin(_now(), const Duration(seconds: 60))) {
      return current.accessToken;
    }
    return (await _refresh(current)).accessToken;
  }

  Future<TokenSet> _refresh(TokenSet current) {
    return _refreshing ??= () async {
      try {
        final refresh = current.refreshToken;
        if (refresh == null) throw const SignedOut();
        final body = await _post({
          'grant_type': 'refresh_token',
          'refresh_token': refresh,
        });
        final next = _fromResponse(body, previous: current);
        await store.write(next);
        return next;
      } on SignedOut {
        await store.clear();
        rethrow;
      } finally {
        _refreshing = null;
      }
    }();
  }

  /// The signed-in account's address, or null.
  Future<String?> email() async => (await store.read())?.email;

  /// A token that cannot be refreshed, as from a browser sign-in, stops
  /// counting as signed in once it has expired.
  Future<bool> get signedIn async {
    final t = await store.read();
    if (t == null) return false;
    return t.refreshToken != null || !t.expiresWithin(_now(), Duration.zero);
  }

  /// Tells Google to forget the sign-in, then forgets it here. Forgetting
  /// here happens even when Google cannot be reached.
  Future<void> signOut() async {
    final t = await store.read();
    await store.clear();
    final token = t?.refreshToken ?? t?.accessToken;
    if (token == null) return;
    try {
      await _http.post(
        Uri.parse(config.revokeEndpoint),
        body: {'token': token},
      );
    } on Object {
      // Offline: the local sign-in is gone either way.
    }
  }
}

/// An HTTP client that signs each request, and signs in again once if Google
/// says the token is no longer good.
class AuthorizedClient extends http.BaseClient {
  AuthorizedClient(this._tokens, [http.Client? inner])
    : _inner = inner ?? http.Client();

  final OAuthTokens _tokens;
  final http.Client _inner;

  http.BaseRequest _copy(http.BaseRequest r) {
    if (r is! http.Request) {
      throw StateError('Only simple requests can be sent again');
    }
    return http.Request(r.method, r.url)
      ..headers.addAll(r.headers)
      ..bodyBytes = r.bodyBytes
      ..followRedirects = r.followRedirects;
  }

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final retry = request is http.Request ? _copy(request) : null;
    request.headers['authorization'] = 'Bearer ${await _tokens.accessToken()}';
    final response = await _inner.send(request);
    if (response.statusCode != 401 || retry == null) return response;
    await response.stream.drain<void>();
    retry.headers['authorization'] =
        'Bearer ${await _tokens.accessToken(force: true)}';
    return _inner.send(retry);
  }

  @override
  void close() => _inner.close();
}
