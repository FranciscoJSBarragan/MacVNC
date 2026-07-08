#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
command -v xcodegen >/dev/null || { echo "Instala XcodeGen: brew install xcodegen"; exit 1; }
xcodegen generate
xcodebuild \
  -scheme MacVNC \
  -destination 'platform=macOS' \
  -configuration Debug \
  build \
  CODE_SIGNING_ALLOWED=NO
PRODUCT="$HOME/Library/Developer/Xcode/DerivedData/MacVNC-"*/Build/Products/Debug/MacVNC.app
# shellcheck disable=SC2086
APP=$(ls -d $PRODUCT 2>/dev/null | head -1 || true)
echo "Build OK"
if [[ -n "${APP:-}" ]]; then
  echo "App: $APP"
  echo "Ejecutar: open \"$APP\""
fi
