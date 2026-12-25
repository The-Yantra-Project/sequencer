import 'package:sequencer_integrations/desktop_sign_in.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';
import 'package:url_launcher/url_launcher.dart';

/// Signs in by sending the user to Google in their browser.
Future<TokenSet> runSignIn(OAuthTokens tokens, {Future<void>? cancel}) =>
    DesktopSignIn(tokens).signIn(
      openBrowser: (url) =>
          launchUrl(url, mode: LaunchMode.externalApplication),
      cancel: cancel,
    );
