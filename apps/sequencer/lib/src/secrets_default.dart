export 'secrets_native.dart'
    if (dart.library.js_interop) 'secrets_web.dart'
    show defaultSecretStore;
