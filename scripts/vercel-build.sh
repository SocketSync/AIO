#!/usr/bin/env bash
set -euo pipefail

FLUTTER_DIR="${HOME}/flutter"
if [ ! -x "${FLUTTER_DIR}/bin/flutter" ]; then
  echo "[FinWise] Installing Flutter SDK (stable)..."
  git clone https://github.com/flutter/flutter.git --depth 1 -b stable "${FLUTTER_DIR}"
fi
git config --global --add safe.directory "${FLUTTER_DIR}" || true
export PATH="${FLUTTER_DIR}/bin:${PATH}"

flutter --version
flutter config --no-analytics --enable-web
flutter pub get
flutter build web --release --no-wasm-dry-run \
  --dart-define="SUPABASE_URL=${SUPABASE_URL:-}" \
  --dart-define="SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY:-}"

# Preserve legacy HTML portal under /legacy without deleting repo files
mkdir -p build/web/legacy
cp -r public/* build/web/legacy/ 2>/dev/null || true
echo "[FinWise] Unified Flutter Web build complete (output: build/web)."
