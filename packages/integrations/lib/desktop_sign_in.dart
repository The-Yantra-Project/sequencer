/// Signing in from a desktop or phone app: the browser returns to this device.
///
/// This library uses `dart:io`, so it is separate from the rest and is not
/// part of a browser build.
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'src/oauth.dart';

/// Opens an address for the user. Returns false when it could not.
typedef BrowserOpener = Future<bool> Function(Uri url);

const String _page =
    '<!doctype html><meta charset="utf-8"><title>Sequencer</title>'
    '<body style="font-family:sans-serif;max-width:32em;margin:4em auto"><h1>%TITLE%</h1><p>%BODY%</p>';

/// Signs in with the loopback flow Google allows for installed apps.
///
/// A small server listens on this device only, on a port the system picks.
/// The user approves access in their browser, which then goes to that address
/// with a one-time code. PKCE and a random `state` tie the response to this
/// request, so another program on the machine cannot use the code.
class DesktopSignIn {
  DesktopSignIn(
    this.tokens, {
    Random? random,
    this.timeout = const Duration(minutes: 5),
  }) : _random = random ?? Random.secure();

  final OAuthTokens tokens;
  final Duration timeout;
  final Random _random;

  /// Signs in. Completes the [cancel] future to stop waiting.
  Future<TokenSet> signIn({
    required BrowserOpener openBrowser,
    Future<void>? cancel,
  }) async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    try {
      final redirect = 'http://127.0.0.1:${server.port}/';
      final pkce = newPkce(_random);
      final state = newState(_random);
      final url = authorizationUrl(
        tokens.config,
        redirectUri: redirect,
        challenge: pkce.challenge,
        state: state,
      );

      final answer = Completer<Uri>();
      final listener = server.listen((request) async {
        if (request.uri.path != '/' ||
            !request.uri.queryParameters.containsKey('state') &&
                !request.uri.queryParameters.containsKey('error')) {
          request.response
            ..statusCode = HttpStatus.notFound
            ..close();
          return;
        }
        final failed = request.uri.queryParameters.containsKey('error');
        request.response
          ..headers.contentType = ContentType.html
          ..write(
            _page
                .replaceAll(
                  '%TITLE%',
                  failed ? 'Not signed in' : 'You are signed in',
                )
                .replaceAll(
                  '%BODY%',
                  failed
                      ? 'Access was not given. You can close this tab and try again in the app.'
                      : 'You can close this tab and go back to the app.',
                ),
          );
        await request.response.close();
        if (!answer.isCompleted) answer.complete(request.uri);
      });

      if (!await openBrowser(url)) {
        await listener.cancel();
        throw OAuthException(
          'Could not open your browser. Open this address yourself: $url',
        );
      }

      final Uri result;
      try {
        result = await Future.any([
          answer.future,
          Future<Uri>.delayed(
            timeout,
            () =>
                throw const OAuthException('Sign-in took too long. Try again.'),
          ),
          if (cancel != null)
            cancel.then<Uri>(
              (_) => throw const SignedOut('Sign-in was cancelled'),
            ),
        ]);
      } finally {
        await listener.cancel();
      }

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
      if (code == null) {
        throw const OAuthException('Google did not send a code.');
      }
      return await tokens.exchange(
        code: code,
        verifier: pkce.verifier,
        redirectUri: redirect,
      );
    } finally {
      await server.close(force: true);
    }
  }
}
