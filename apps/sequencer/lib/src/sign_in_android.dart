import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';
import 'package:url_launcher/url_launcher.dart';

const _channel = MethodChannel('sequencer/oauth');

/// The address Google sends the browser back to. Android clients register the
/// app's package name as the scheme and take no client secret.
const androidRedirect =
    'io.github.the_yantra_project.sequencer:/oauth2redirect';

/// Signs in through the browser and returns to the app by its own URL scheme.
///
/// Args:
///   tokens: Where the tokens are kept and which client asks for them.
///   cancel: Completing it stops waiting.
///
/// Returns:
///   The tokens Google issued.
Future<TokenSet> runAndroidSignIn(
  OAuthTokens tokens, {
  Future<void>? cancel,
  Duration timeout = const Duration(minutes: 5),
}) async {
  final random = Random.secure();
  final pkce = newPkce(random);
  final state = newState(random);
  final url = authorizationUrl(
    tokens.config,
    redirectUri: androidRedirect,
    challenge: pkce.challenge,
    state: state,
  );

  final answer = Completer<Uri>();
  _channel.setMethodCallHandler((call) async {
    if (call.method == 'redirect' && !answer.isCompleted) {
      answer.complete(Uri.parse(call.arguments as String));
    }
  });

  try {
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw const OAuthException('Could not open your browser.');
    }
    final result = await Future.any([
      answer.future,
      Future<Uri>.delayed(
        timeout,
        () => throw const OAuthException('Sign-in took too long. Try again.'),
      ),
      if (cancel != null)
        cancel.then<Uri>((_) => throw const SignedOut('Sign-in was cancelled')),
    ]);
    final q = result.queryParameters;
    if (q['error'] != null) {
      throw OAuthException(
        q['error'] == 'access_denied'
            ? 'Access was not given.'
            : 'Google said: ${q['error']}',
      );
    }
    if (q['state'] != state) {
      throw const OAuthException(
        'The sign-in answer did not match the request, so it was ignored.',
      );
    }
    final code = q['code'];
    if (code == null) throw const OAuthException('Google did not send a code.');
    return await tokens.exchange(
      code: code,
      verifier: pkce.verifier,
      redirectUri: androidRedirect,
    );
  } finally {
    _channel.setMethodCallHandler(null);
  }
}
