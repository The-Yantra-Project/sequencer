#!/usr/bin/env bash
# Runs the repo's checks. Pre-commit, pre-push and CI all call this, so they cannot drift apart.
# Usage: scripts/check.sh [get|format|analyze|test-dart|test-app|test-py|test|all]
set -euo pipefail
cd "$(dirname "$0")/.."

DART_PKGS=(packages/core packages/data packages/integrations packages/app)
APP=apps/sequencer
TRAIN=tools/train

each_dart() { for d in "${DART_PKGS[@]}"; do (cd "$d" && "$@"); done; }

get() { each_dart dart pub get; (cd "$APP" && flutter pub get); }
# Generated *.g.dart files are left to their generators.
format() { git ls-files -z '*.dart' ':!:*.g.dart' | xargs -0 dart format --output=none --set-exit-if-changed; }
analyze() {
  each_dart dart analyze --fatal-infos
  (cd "$APP" && flutter analyze)
  uv run --project "$TRAIN" ruff check "$TRAIN"
}
test-dart() { each_dart dart test; }
test-app() { (cd "$APP" && flutter test); }
test-py() { uv run --project "$TRAIN" pytest -q "$TRAIN"; }

case "${1:-all}" in
  get) get ;;
  format) format ;;
  analyze) analyze ;;
  test-dart) test-dart ;;
  test-app) test-app ;;
  test-py) test-py ;;
  test) test-dart; test-app; test-py ;;
  all) format; analyze; test-dart; test-app; test-py ;;
  *) echo "unknown step: $1" >&2; exit 2 ;;
esac
