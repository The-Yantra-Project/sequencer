import 'package:http/http.dart' as http;
import 'package:sequencer_integrations/sequencer_integrations.dart';

import 'secrets.dart';
import 'sign_in_flow.dart';

/// What the app knows about the link to Google.
class AccountState {
  const AccountState({
    required this.hasClient,
    required this.signedIn,
    this.email,
  });

  /// A client id has been entered, so signing in is possible.
  final bool hasClient;
  final bool signedIn;
  final String? email;
}

/// The link between the app and a calendar account.
abstract interface class CalendarConnection {
  Future<AccountState> state();

  /// Saves the OAuth client the user made in Google Cloud.
  Future<void> saveClient(String clientId, String clientSecret);

  /// Signs in through the browser. Completing [cancel] stops waiting.
  Future<void> signIn({Future<void>? cancel});

  Future<void> signOut();

  /// Reaches the signed-in account's calendars. Throws [SignedOut] when
  /// there is no sign-in to use.
  Future<CalendarGateway> gateway();
}

/// Google Calendar, signed in with the user's own OAuth client.
class GoogleConnection implements CalendarConnection {
  GoogleConnection(
    this._secrets, {
    http.Client? client,
    Future<TokenSet> Function(OAuthTokens, {Future<void>? cancel})?
    signInRunner,
  }) : _http = client ?? http.Client(),
       _runSignIn = signInRunner ?? runSignIn;

  static const _idKey = 'google_client_id';
  static const _secretKey = 'google_client_secret';

  /// Optional build-time values, for people who build the app themselves:
  /// `--dart-define=GOOGLE_CLIENT_ID=...`.
  static const _buildId = String.fromEnvironment('GOOGLE_CLIENT_ID');
  static const _buildSecret = String.fromEnvironment('GOOGLE_CLIENT_SECRET');

  final SecretStore _secrets;
  final http.Client _http;
  final Future<TokenSet> Function(OAuthTokens, {Future<void>? cancel})
  _runSignIn;

  Future<OAuthConfig?> _config() async {
    final id =
        (await _secrets.read(_idKey)) ?? (_buildId.isEmpty ? null : _buildId);
    if (id == null || id.isEmpty) return null;
    final secret =
        (await _secrets.read(_secretKey)) ??
        (_buildSecret.isEmpty ? null : _buildSecret);
    return OAuthConfig(
      clientId: id,
      clientSecret: secret == null || secret.isEmpty ? null : secret,
    );
  }

  Future<OAuthTokens?> _tokens() async {
    final c = await _config();
    return c == null ? null : OAuthTokens(c, SecretTokenStore(_secrets), _http);
  }

  @override
  Future<AccountState> state() async {
    final t = await _tokens();
    if (t == null) return const AccountState(hasClient: false, signedIn: false);
    return AccountState(
      hasClient: true,
      signedIn: await t.signedIn,
      email: await t.email(),
    );
  }

  @override
  Future<void> saveClient(String clientId, String clientSecret) async {
    await _secrets.write(_idKey, clientId.trim());
    final secret = clientSecret.trim();
    if (secret.isEmpty) {
      await _secrets.delete(_secretKey);
    } else {
      await _secrets.write(_secretKey, secret);
    }
  }

  @override
  Future<void> signIn({Future<void>? cancel}) async {
    final t = await _tokens();
    if (t == null) {
      throw const OAuthException('Enter your Google client ID first.');
    }
    await _runSignIn(t, cancel: cancel);
  }

  @override
  Future<void> signOut() async => (await _tokens())?.signOut();

  @override
  Future<CalendarGateway> gateway() async {
    final t = await _tokens();
    if (t == null || !await t.signedIn) throw const SignedOut();
    return GoogleCalendarGateway(AuthorizedClient(t, _http));
  }
}
