import 'package:sequencer_integrations/sequencer_integrations.dart';

/// Where signing in is not available yet: in a browser.
Future<TokenSet> runSignIn(
  OAuthTokens tokens, {
  Future<void>? cancel,
}) async => throw const OAuthException(
  'Signing in from a browser is not set up yet. Use the Linux or Android app.',
);
