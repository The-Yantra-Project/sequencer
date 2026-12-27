import 'package:web/web.dart' as web;

import 'secrets.dart';

/// Keeps small values in the browser's own storage. A web page cannot keep a
/// secret from anyone who can open its developer tools, so this is a
/// convenience and not protection: the sign-in token lives only as long as
/// the tab, in session storage, and the rest in local storage.
class BrowserSecretStore implements SecretStore {
  const BrowserSecretStore();

  web.Storage _for(String key) => key == SecretTokenStore.key
      ? web.window.sessionStorage
      : web.window.localStorage;

  static String _name(String key) => 'sequencer.$key';

  @override
  Future<String?> read(String key) async => _for(key).getItem(_name(key));

  @override
  Future<void> write(String key, String value) async =>
      _for(key).setItem(_name(key), value);

  @override
  Future<void> delete(String key) async => _for(key).removeItem(_name(key));
}

SecretStore defaultSecretStore() => const BrowserSecretStore();
