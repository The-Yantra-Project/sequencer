import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sequencer_integrations/desktop_sign_in.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';
import 'package:test/test.dart';

String _jwt(Map<String, Object?> payload) =>
    '${base64Url.encode(utf8.encode('{"alg":"none"}'))}.${base64Url.encode(utf8.encode(jsonEncode(payload)))}.sig';

void main() {
  const config = OAuthConfig(clientId: 'cid', clientSecret: 'secret');
  var now = DateTime.utc(2026, 12, 21, 9);
  late MemoryTokenStore store;
  late List<http.Request> calls;
  late http.Response Function(http.Request r) tokenAnswer;

  OAuthTokens make() {
    final client = MockClient((r) async {
      calls.add(r);
      return tokenAnswer(r);
    });
    return OAuthTokens(config, store, client, clock: () => now);
  }

  http.Response ok(Map<String, Object?> body) =>
      http.Response(jsonEncode(body), 200);

  setUp(() {
    now = DateTime.utc(2026, 12, 21, 9);
    store = MemoryTokenStore();
    calls = [];
    tokenAnswer = (r) => ok({
      'access_token': 'at1',
      'refresh_token': 'rt1',
      'expires_in': 3600,
      'scope': 'a b',
      'id_token': _jwt({'email': 'me@example.com'}),
    });
  });

  group('PKCE and the request address', () {
    test('the challenge is the unpadded SHA-256 of the verifier', () {
      final p = newPkce(Random(1));
      expect(p.verifier.length, greaterThanOrEqualTo(43));
      expect(
        p.challenge,
        base64Url
            .encode(sha256.convert(utf8.encode(p.verifier)).bytes)
            .replaceAll('=', ''),
      );
      expect(p.challenge.contains('='), isFalse);
      expect(newPkce(Random(2)).verifier, isNot(p.verifier));
      expect(newState(Random(1)), isNot(newState(Random(2))));
    });

    test('the address carries everything Google needs', () {
      final u = authorizationUrl(
        config,
        redirectUri: 'http://127.0.0.1:5000/',
        challenge: 'ch',
        state: 'st',
      );
      final q = u.queryParameters;
      expect(u.host, 'accounts.google.com');
      expect(
        (
          q['client_id'],
          q['response_type'],
          q['code_challenge'],
          q['code_challenge_method'],
          q['state'],
        ),
        ('cid', 'code', 'ch', 'S256', 'st'),
      );
      expect(q['redirect_uri'], 'http://127.0.0.1:5000/');
      expect(q['scope'], contains('calendar.events'));
      expect(q['scope']!.split(' '), contains('email'));
      expect((q['access_type'], q['prompt']), ('offline', 'consent'));
    });
  });

  group('tokens', () {
    test(
      'exchanging a code stores the tokens and the account address',
      () async {
        final t = await make().exchange(
          code: 'abc',
          verifier: 'ver',
          redirectUri: 'http://127.0.0.1:1/',
        );
        expect(
          (t.accessToken, t.refreshToken, t.email),
          ('at1', 'rt1', 'me@example.com'),
        );
        expect(t.expiresAt, now.add(const Duration(hours: 1)));
        expect((await store.read())!.refreshToken, 'rt1');
        final form = calls.single.bodyFields;
        expect(form['grant_type'], 'authorization_code');
        expect(
          (
            form['code'],
            form['code_verifier'],
            form['client_id'],
            form['client_secret'],
          ),
          ('abc', 'ver', 'cid', 'secret'),
        );
        expect(form['redirect_uri'], 'http://127.0.0.1:1/');
      },
    );

    test(
      'a response without a refresh token is refused and nothing is stored',
      () async {
        tokenAnswer = (r) => ok({'access_token': 'at1', 'expires_in': 3600});
        await expectLater(
          make().exchange(code: 'c', verifier: 'v', redirectUri: 'r'),
          throwsA(isA<OAuthException>()),
        );
        expect(await store.read(), isNull);
      },
    );

    test('an unreadable or failing answer is explained', () async {
      tokenAnswer = (r) => http.Response('<html>oops</html>', 502);
      await expectLater(
        make().exchange(code: 'c', verifier: 'v', redirectUri: 'r'),
        throwsA(
          isA<OAuthException>().having(
            (e) => e.message,
            'message',
            contains('502'),
          ),
        ),
      );
      tokenAnswer = (r) => http.Response(
        jsonEncode({
          'error': 'invalid_client',
          'error_description': 'The OAuth client was not found.',
        }),
        401,
      );
      await expectLater(
        make().exchange(code: 'c', verifier: 'v', redirectUri: 'r'),
        throwsA(
          isA<OAuthException>().having(
            (e) => e.message,
            'message',
            contains('not found'),
          ),
        ),
      );
    });

    test('a fresh token is used as it is', () async {
      await store.write(
        TokenSet(
          accessToken: 'fresh',
          refreshToken: 'rt',
          expiresAt: now.add(const Duration(minutes: 30)),
        ),
      );
      expect(await make().accessToken(), 'fresh');
      expect(calls, isEmpty);
    });

    test('a token about to expire is refreshed, keeping the old refresh token and address', () async {
      await store.write(
        TokenSet(
          accessToken: 'old',
          refreshToken: 'rt-old',
          expiresAt: now.add(const Duration(seconds: 30)),
          email: 'me@example.com',
          scope: 's',
        ),
      );
      tokenAnswer = (r) => ok({'access_token': 'new', 'expires_in': 3600});
      expect(await make().accessToken(), 'new');
      final t = (await store.read())!;
      expect(
        (t.refreshToken, t.email, t.scope),
        ('rt-old', 'me@example.com', 's'),
      );
      expect(calls.single.bodyFields['grant_type'], 'refresh_token');
      expect(calls.single.bodyFields['refresh_token'], 'rt-old');
    });

    test('several callers at once cause one refresh', () async {
      await store.write(
        TokenSet(
          accessToken: 'old',
          refreshToken: 'rt',
          expiresAt: now.subtract(const Duration(minutes: 1)),
        ),
      );
      tokenAnswer = (r) => ok({'access_token': 'new', 'expires_in': 3600});
      final tokens = make();
      final all = await Future.wait([
        tokens.accessToken(),
        tokens.accessToken(),
        tokens.accessToken(),
      ]);
      expect(all, ['new', 'new', 'new']);
      expect(calls, hasLength(1));
    });

    test('a sign-in Google no longer accepts is forgotten', () async {
      await store.write(
        TokenSet(
          accessToken: 'old',
          refreshToken: 'rt',
          expiresAt: now.subtract(const Duration(minutes: 1)),
        ),
      );
      tokenAnswer = (r) =>
          http.Response(jsonEncode({'error': 'invalid_grant'}), 400);
      await expectLater(make().accessToken(), throwsA(isA<SignedOut>()));
      expect(await store.read(), isNull);
      await expectLater(
        make().accessToken(),
        throwsA(isA<SignedOut>()),
        reason: 'nothing stored',
      );
    });

    test(
      'signing out revokes the sign-in and forgets it, even when offline',
      () async {
        await store.write(
          TokenSet(
            accessToken: 'at',
            refreshToken: 'rt',
            expiresAt: now.add(const Duration(hours: 1)),
          ),
        );
        final tokens = make();
        await tokens.signOut();
        expect(calls.single.url.toString(), config.revokeEndpoint);
        expect(calls.single.bodyFields['token'], 'rt');
        expect(await store.read(), isNull);

        await store.write(
          TokenSet(
            accessToken: 'at',
            refreshToken: 'rt',
            expiresAt: now.add(const Duration(hours: 1)),
          ),
        );
        final offline = OAuthTokens(
          config,
          store,
          MockClient((r) async => throw const SocketException('offline')),
          clock: () => now,
        );
        await offline.signOut();
        expect(await store.read(), isNull);
      },
    );

    test('token sets survive being stored as JSON', () {
      final t = TokenSet(
        accessToken: 'a',
        refreshToken: 'r',
        expiresAt: now,
        scope: 's',
        email: 'e@x',
      );
      final back = TokenSet.fromJson(
        jsonDecode(jsonEncode(t.toJson())) as Map<String, dynamic>,
      );
      expect(
        (back.accessToken, back.refreshToken, back.scope, back.email),
        ('a', 'r', 's', 'e@x'),
      );
      expect(back.expiresAt, now);
    });
  });

  group('a token with no refresh token, as from a browser', () {
    TokenSet shortLived() => TokenSet(
      accessToken: 'at',
      refreshToken: null,
      expiresAt: now.add(const Duration(hours: 1)),
      email: 'me@example.com',
    );

    test('counts as signed in until it expires, then not', () async {
      await store.write(shortLived());
      final t = make();
      expect(await t.signedIn, isTrue);
      expect(await t.accessToken(), 'at');
      now = now.add(const Duration(minutes: 59, seconds: 30));
      expect(await t.signedIn, isTrue);
      now = now.add(const Duration(minutes: 1));
      expect(await t.signedIn, isFalse);
    });

    test(
      'asks to sign in again, and forgets the old token, once it has expired',
      () async {
        await store.write(shortLived());
        final t = make();
        now = now.add(const Duration(hours: 2));
        await expectLater(t.accessToken(), throwsA(isA<SignedOut>()));
        expect(await store.read(), isNull);
        expect(
          calls,
          isEmpty,
          reason: 'there is nothing to refresh with, so Google is not asked',
        );
      },
    );

    test(
      'a token with a refresh token stays signed in after it expires',
      () async {
        await store.write(
          TokenSet(
            accessToken: 'at',
            refreshToken: 'rt',
            expiresAt: now.add(const Duration(hours: 1)),
          ),
        );
        now = now.add(const Duration(hours: 5));
        expect(await make().signedIn, isTrue);
      },
    );
  });

  group('the signed client', () {
    late List<http.BaseRequest> sent;
    late http.StreamedResponse Function(http.BaseRequest r) service;

    AuthorizedClient client() {
      final inner = _Inner((r) async {
        sent.add(r);
        return service(r);
      });
      return AuthorizedClient(make(), inner);
    }

    http.StreamedResponse reply(int status) =>
        http.StreamedResponse(Stream.value(utf8.encode('x')), status);

    setUp(() async {
      sent = [];
      service = (r) => reply(200);
      await store.write(
        TokenSet(
          accessToken: 'at1',
          refreshToken: 'rt',
          expiresAt: now.add(const Duration(hours: 1)),
        ),
      );
    });

    test('each request carries the token', () async {
      await client().get(Uri.parse('https://x.test/a'));
      expect(sent.single.headers['authorization'], 'Bearer at1');
    });

    test(
      'a refused token is renewed and the request sent again, with its body',
      () async {
        var n = 0;
        service = (r) => reply(n++ == 0 ? 401 : 200);
        tokenAnswer = (r) => ok({'access_token': 'at2', 'expires_in': 3600});
        final r = await client().post(
          Uri.parse('https://x.test/b'),
          body: 'payload',
          headers: {'x-test': '1'},
        );
        expect(r.statusCode, 200);
        expect(sent.map((s) => s.headers['authorization']), [
          'Bearer at1',
          'Bearer at2',
        ]);
        expect(sent.map((s) => s.headers['x-test']), ['1', '1']);
        expect(((sent.last) as http.Request).body, 'payload');
      },
    );

    test('it gives up after one retry', () async {
      service = (r) => reply(401);
      tokenAnswer = (r) => ok({'access_token': 'at2', 'expires_in': 3600});
      final r = await client().get(Uri.parse('https://x.test/c'));
      expect(r.statusCode, 401);
      expect(sent, hasLength(2));
    });

    test('when sign-in is gone the caller is told to sign in again', () async {
      service = (r) => reply(401);
      tokenAnswer = (r) =>
          http.Response(jsonEncode({'error': 'invalid_grant'}), 400);
      await expectLater(
        client().get(Uri.parse('https://x.test/d')),
        throwsA(isA<SignedOut>()),
      );
    });
  });

  group('signing in from the desktop', () {
    late TokenSet? signedIn;

    /// A browser that does what the user's would: goes to the redirect address
    /// with whatever [respond] says.
    BrowserOpener browser(
      Map<String, String> Function(Uri url) respond, {
      bool opens = true,
    }) => (url) async {
      if (!opens) return false;
      unawaited(
        Future<void>(() async {
          final q = respond(url);
          final target = Uri.parse(url.queryParameters['redirect_uri']!)
              .replace(queryParameters: q);
          final c = HttpClient();
          try {
            final req = await c.getUrl(target);
            await (await req.close()).drain<void>();
          } finally {
            c.close(force: true);
          }
        }),
      );
      return true;
    };

    DesktopSignIn flow({Duration timeout = const Duration(seconds: 5)}) {
      final tokens = OAuthTokens(
        config,
        store,
        MockClient((r) async {
          calls.add(r);
          return tokenAnswer(r);
        }),
        clock: () => now,
      );
      return DesktopSignIn(tokens, random: Random(7), timeout: timeout);
    }

    setUp(() => signedIn = null);

    test(
      'the whole round trip, with the verifier proving the request',
      () async {
        Uri? asked;
        signedIn = await flow().signIn(
          openBrowser: browser((url) {
            asked = url;
            return {'code': 'the-code', 'state': url.queryParameters['state']!};
          }),
        );
        expect(signedIn!.email, 'me@example.com');
        expect((await store.read())!.refreshToken, 'rt1');
        final form = calls.single.bodyFields;
        expect(form['code'], 'the-code');
        expect(form['redirect_uri'], asked!.queryParameters['redirect_uri']);
        expect(Uri.parse(form['redirect_uri']!).host, '127.0.0.1');
        final challenge = base64Url
            .encode(sha256.convert(utf8.encode(form['code_verifier']!)).bytes)
            .replaceAll('=', '');
        expect(challenge, asked!.queryParameters['code_challenge']);
      },
    );

    test(
      'an answer with the wrong state is ignored and no tokens are asked for',
      () async {
        await expectLater(
          flow().signIn(
            openBrowser: browser(
              (url) => {'code': 'evil', 'state': 'not-ours'},
            ),
          ),
          throwsA(
            isA<OAuthException>().having(
              (e) => e.message,
              'message',
              contains('did not match'),
            ),
          ),
        );
        expect(calls, isEmpty);
        expect(await store.read(), isNull);
      },
    );

    test('refusing access is reported plainly', () async {
      await expectLater(
        flow().signIn(
          openBrowser: browser(
            (url) => {
              'error': 'access_denied',
              'state': url.queryParameters['state']!,
            },
          ),
        ),
        throwsA(
          isA<OAuthException>().having(
            (e) => e.message,
            'message',
            'Access was not given.',
          ),
        ),
      );
      expect(calls, isEmpty);
    });

    test(
      'a browser that cannot be opened gives the address to open by hand',
      () async {
        await expectLater(
          flow().signIn(openBrowser: browser((url) => {}, opens: false)),
          throwsA(
            isA<OAuthException>().having(
              (e) => e.message,
              'message',
              contains('accounts.google.com'),
            ),
          ),
        );
      },
    );

    test(
      'waiting stops after the timeout, and when the user cancels',
      () async {
        await expectLater(
          flow(timeout: const Duration(milliseconds: 150))
              .signIn(openBrowser: (_) async => true),
          throwsA(
            isA<OAuthException>().having(
              (e) => e.message,
              'message',
              contains('too long'),
            ),
          ),
        );
        final cancel = Completer<void>();
        final pending = flow().signIn(
          openBrowser: (_) async => true,
          cancel: cancel.future,
        );
        await Future<void>.delayed(const Duration(milliseconds: 50));
        cancel.complete();
        await expectLater(pending, throwsA(isA<SignedOut>()));
      },
    );

    test('stray requests to the port do not end the sign-in', () async {
      signedIn = await flow().signIn(
        openBrowser: (url) async {
          unawaited(
            Future<void>(() async {
              final base = Uri.parse(url.queryParameters['redirect_uri']!);
              final c = HttpClient();
              for (final path in ['/favicon.ico', '/', '/other']) {
                final req = await c.getUrl(base.replace(path: path));
                await (await req.close()).drain<void>();
              }
              final req = await c.getUrl(
                base.replace(
                  queryParameters: {
                    'code': 'real',
                    'state': url.queryParameters['state']!,
                  },
                ),
              );
              await (await req.close()).drain<void>();
              c.close(force: true);
            }),
          );
          return true;
        },
      );
      expect(signedIn, isNotNull);
      expect(calls.single.bodyFields['code'], 'real');
    });

    test('the port is closed afterwards', () async {
      Uri? redirect;
      await flow().signIn(
        openBrowser: browser((url) {
          redirect = Uri.parse(url.queryParameters['redirect_uri']!);
          return {'code': 'c', 'state': url.queryParameters['state']!};
        }),
      );
      final c = HttpClient();
      await expectLater(
        c.getUrl(redirect!).then((r) => r.close()),
        throwsA(isA<SocketException>()),
      );
      c.close(force: true);
    });
  });
}

/// A client that hands every request to a function.
class _Inner extends http.BaseClient {
  _Inner(this.handler);

  final Future<http.StreamedResponse> Function(http.BaseRequest r) handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      handler(request);
}
