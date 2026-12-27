import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:http/http.dart' as http;
import 'package:sequencer_integrations/sequencer_integrations.dart';
import 'package:web/web.dart' as web;

extension type _TokenResponse(JSObject _) implements JSObject {
  @JS('access_token')
  external String? get accessToken;
  @JS('expires_in')
  external JSAny? get expiresIn;
  external String? get scope;
  external String? get error;
  @JS('error_description')
  external String? get errorDescription;
}

extension type _ClientError(JSObject _) implements JSObject {
  external String? get type;
}

extension type _TokenClient(JSObject _) implements JSObject {
  external void requestAccessToken();
}

@JS('google.accounts.oauth2.initTokenClient')
external _TokenClient _initTokenClient(JSObject config);

@JS('google')
external JSObject? get _google;

Future<void>? _loading;

/// Loads Google's sign-in library once. A page that already has it, or a
/// test that stands in for it, is left alone.
Future<void> _loadLibrary() {
  if (_google != null) return Future.value();
  return _loading ??= () async {
    final done = Completer<void>();
    final script = web.HTMLScriptElement()
      ..src = 'https://accounts.google.com/gsi/client'
      ..async = true;
    script.onload = ((web.Event _) => done.complete()).toJS;
    script.onerror = ((web.Event _) => done.completeError(
      const OAuthException(
        'Could not load Google sign-in. Check your connection, and that nothing is blocking it.',
      ),
    )).toJS;
    web.document.head!.append(script);
    try {
      await done.future;
    } on Object {
      _loading = null;
      rethrow;
    }
    if (_google == null) {
      _loading = null;
      throw const OAuthException('Could not load Google sign-in.');
    }
  }();
}

/// Signs in with Google's token flow, which needs no client secret and so
/// suits a page that anyone can read. The token lasts about an hour and there
/// is no refresh token: after that the user signs in again.
Future<TokenSet> runSignIn(OAuthTokens tokens, {Future<void>? cancel}) async {
  await _loadLibrary();
  final answer = Completer<_TokenResponse>();
  final config = JSObject()
    ..['client_id'] = tokens.config.clientId.toJS
    ..['scope'] = tokens.config.scopes.join(' ').toJS
    ..['callback'] = ((_TokenResponse r) {
      if (!answer.isCompleted) answer.complete(r);
    }).toJS
    ..['error_callback'] = ((_ClientError e) {
      if (answer.isCompleted) return;
      answer.completeError(
        e.type == 'popup_closed'
            ? const SignedOut('Sign-in was closed before it finished.')
            : OAuthException(
                e.type == 'popup_failed_to_open'
                    ? 'The browser blocked the sign-in window. Allow pop-ups for this page and try again.'
                    : 'Google sign-in failed.',
              ),
      );
    }).toJS;
  _initTokenClient(config).requestAccessToken();
  if (cancel != null) {
    unawaited(
      cancel.then((_) {
        if (!answer.isCompleted) answer.completeError(const SignedOut());
      }),
    );
  }
  final r = await answer.future;
  final token = r.accessToken;
  if (r.error != null || token == null) {
    throw OAuthException(
      r.errorDescription ?? r.error ?? 'Google did not sign you in.',
    );
  }
  final seconds = switch (r.expiresIn?.dartify()) {
    final num n => n.toInt(),
    final String s => int.tryParse(s) ?? 3600,
    _ => 3600,
  };
  final set = TokenSet(
    accessToken: token,
    refreshToken: null,
    expiresAt: DateTime.now().toUtc().add(Duration(seconds: seconds)),
    scope: r.scope ?? '',
    email: await _email(token),
  );
  await tokens.store.write(set);
  return set;
}

Future<String?> _email(String token) async {
  try {
    final r = await http.get(
      Uri.parse('https://www.googleapis.com/oauth2/v3/userinfo'),
      headers: {'authorization': 'Bearer $token'},
    );
    if (r.statusCode != 200) return null;
    final match = RegExp(r'"email"\s*:\s*"([^"]+)"').firstMatch(r.body);
    return match?.group(1);
  } on Object {
    return null;
  }
}
