# Sequencer

A personal planner. You write tasks as todo.txt lines with a duration, and it places them on your Google Calendar around the events already there. It respects your time rules, plans travel between places, splits long tasks over days, reshuffles by priority, and shows every change for approval first. A small model on the device learns which times you prefer.

The design is in [docs/architecture.md](docs/architecture.md).

## Layout

| Path | What it is |
|---|---|
| `packages/core` | Pure Dart: todo.txt parser, slots, solver, scorer, travel, settings |
| `packages/data` | SQLite storage with drift |
| `packages/app` | Planning, preview, learning and feedback use cases |
| `packages/integrations` | Google Calendar sync |
| `apps/sequencer` | The Flutter app |
| `tools/train` | Python tool that trains the scorer's starting weights |

## Run the tests

```
cd packages/core && dart test
cd packages/data && dart test
cd packages/app && dart test
cd packages/integrations && dart test
cd apps/sequencer && flutter test
cd tools/train && uv run pytest
```

## Run the app

```
cd apps/sequencer
flutter run -d linux
```

The database is created in the app's data folder on first start. On Linux that is
`$XDG_DATA_HOME/dev.sequencer.sequencer/sequencer.sqlite`, normally
`~/.local/share/dev.sequencer.sequencer/`. The folder name comes from the app id
in `linux/CMakeLists.txt`.

To check the real app on a desktop, with its real database file and the system
keyring, point `XDG_DATA_HOME` at a scratch folder so that your own data is not
touched, and run the integration test:

```
cd apps/sequencer
XDG_DATA_HOME=$(mktemp -d) flutter test integration_test/linux_test.dart -d linux
```

It adds a task, plans it, applies the plan, saves and removes a dummy Maps key in
the keyring, then restarts and checks everything is still there. It refuses to run
without `XDG_DATA_HOME`.

## Connect Google Calendar

The app uses your own Google client, so nothing about your calendar passes through anyone else. Once:

1. In [Google Cloud Console](https://console.cloud.google.com/), create a project and turn on the Google Calendar API.
2. Configure the OAuth consent screen (External, in testing) and add your Google account as a test user.
3. Under APIs and services, Credentials, create an OAuth client ID of the type Desktop app.
4. In the app, open Settings, paste the client ID and secret under Google Calendar, and choose Save and sign in.

Google's rule at the time of writing is that while the consent screen is in testing mode the sign-in expires after seven days, so you sign in again weekly. Moving it to In production avoids that. It then shows an unverified-app warning that you can click through for your own account. Check Google's current documentation, since these rules change.

The client ID and secret and the sign-in tokens are kept in the system keyring, not in the project. To build with them baked in instead, use `--dart-define=GOOGLE_CLIENT_ID=... --dart-define=GOOGLE_CLIENT_SECRET=...`.

## Run in a browser

```
cd apps/sequencer
flutter run -d chrome --web-port 5000
```

Data is kept in the browser's own storage, in this browser only. A release build keeps working with no network, once it has been opened online: build it with `flutter build web --release --no-web-resources-cdn --web-content-hash`, which bundles the engine and fonts, and serve `index.html`, `flutter_bootstrap.js` and `offline_sw.js` with `Cache-Control: no-cache`. To sign in to Google here, create the OAuth client as a **Web application**, add `http://localhost:5000` as an authorised JavaScript origin, and paste only the client ID. Browser sign-in lasts about an hour, then you sign in again. `web/sqlite3.wasm` must match the `sqlite3` package version, and `web/drift_worker.js` is built with `dart compile js -O4 web/drift_worker.dart -o web/drift_worker.js` after upgrading drift.

## Travel times

Under Settings, Places and travel, give each place an address. OpenStreetMap is the default. The app looks the addresses up and times trips between them for driving, walking and cycling. Public transport is not available from OpenStreetMap, so those trips stay estimates. Only the addresses of your places are sent.

For public transport, choose Google Maps and paste your own API key. In a Google Cloud project turn on the Geocoding API and the Routes API, and create a key for them. The key is kept in the system keyring, not in the settings. Google bills by use under your own plan, and nothing is sent to it until you choose it. Tasks that say `by:drive`, `by:walk` or `by:bike` use the matching times, and so does anything without one when that is your usual way of travelling.

## Check the offline behaviour

`apps/sequencer/test/offline_test.dart` runs the app's real network code with the network cut off, and refuses to run if the network is reachable:

```
cd apps/sequencer
OFFLINE_TEST=1 unshare -rn sh -c 'ip link set lo up && flutter test test/offline_test.dart'
```

It is skipped in a normal `flutter test`.

## Rebuild generated code

After changing a table in `packages/data/lib/src/tables.dart`:

```
cd packages/data
dart run build_runner build
dart run drift_dev schema dump lib/src/database.dart drift_schemas/
```

## Retrain the scorer's starting weights

```
cd tools/train
uv run sequencer-train
cp artifacts/weights.json ../../apps/sequencer/assets/weights.json
uv run sequencer-fixtures --out ../../packages/core/test/fixtures
```

The Dart port has a parity test against the exported weights, so run the core tests after.

## Contributing and releases

See [CONTRIBUTING.md](CONTRIBUTING.md) for the checks, git hooks and how to cut a release.
