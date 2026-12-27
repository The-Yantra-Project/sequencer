import 'package:sequencer/src/calendar_connection.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';

import 'fake_calendar.dart';

/// A calendar account that needs no network: signing in always works unless
/// told otherwise, and the calendar behind it is in memory.
class FakeConnection implements CalendarConnection {
  FakeConnection({
    this.signedIn = false,
    this.hasClient = true,
    FakeCalendar? calendar,
  }) : calendar = calendar ?? FakeCalendar();

  bool signedIn;
  bool hasClient;
  final FakeCalendar calendar;
  String email = 'me@example.com';
  Object? signInError;
  Object? gatewayError;
  String? savedId;
  String? savedSecret;
  int signIns = 0;
  int signOuts = 0;

  /// When set, signing in waits for it, or for the cancel future.
  Future<void>? signInGate;

  @override
  Future<AccountState> state() async => AccountState(
    hasClient: hasClient,
    signedIn: signedIn,
    email: signedIn ? email : null,
  );

  @override
  Future<void> saveClient(String clientId, String clientSecret) async {
    savedId = clientId.trim();
    savedSecret = clientSecret.trim();
    hasClient = true;
  }

  @override
  Future<void> signIn({Future<void>? cancel}) async {
    signIns++;
    if (signInGate != null) {
      await Future.any([
        signInGate!,
        if (cancel != null)
          cancel.then<void>(
            (_) => throw const SignedOut('Sign-in was cancelled'),
          ),
      ]);
    }
    if (signInError != null) throw signInError!;
    signedIn = true;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    signedIn = false;
  }

  @override
  Future<CalendarGateway> gateway() async {
    if (gatewayError != null) throw gatewayError!;
    if (!signedIn) throw const SignedOut();
    return calendar;
  }
}
