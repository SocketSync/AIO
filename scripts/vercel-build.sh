#!/usr/bin/env bash
set -euo pipefail

FLUTTER_DIR="${HOME}/flutter"
if [ ! -x "${FLUTTER_DIR}/bin/flutter" ]; then
  echo "[FinWise] Installing Flutter SDK (stable)..."
  git clone https://github.com/flutter/flutter.git --depth 1 -b stable "${FLUTTER_DIR}"
fi
git config --global --add safe.directory "${FLUTTER_DIR}" || true
export PATH="${FLUTTER_DIR}/bin:${PATH}"

RESOLVED_SUPABASE_URL="${SUPABASE_URL:-}"
RESOLVED_SUPABASE_ANON_KEY="${SUPABASE_ANON_KEY:-}"
if [ -z "${RESOLVED_SUPABASE_URL}" ] || [ -z "${RESOLVED_SUPABASE_ANON_KEY}" ]; then
  eval "$(node -e '
    const cfg = require("./api/config.js");
    let out = null;
    cfg(
      { method: "GET" },
      { status: () => ({ json: (b) => { out = b; } }), setHeader: () => {}, end: () => {} }
    );
    if (out && out.supabaseUrl) console.log("RESOLVED_SUPABASE_URL=" + JSON.stringify(out.supabaseUrl));
    if (out && out.supabaseAnonKey) console.log("RESOLVED_SUPABASE_ANON_KEY=" + JSON.stringify(out.supabaseAnonKey));
  ')"
fi

if [ -n "${RESOLVED_SUPABASE_URL}" ] && [ -n "${RESOLVED_SUPABASE_ANON_KEY}" ]; then
  echo "[FinWise] Public Supabase client config resolved for Flutter Web build."
else
  echo "[FinWise] WARNING: Supabase client config is empty at build time."
fi

flutter --version
flutter config --no-analytics --enable-web
flutter pub get
flutter build web --release --no-wasm-dry-run \
  --dart-define="SUPABASE_URL=${RESOLVED_SUPABASE_URL}" \
  --dart-define="SUPABASE_ANON_KEY=${RESOLVED_SUPABASE_ANON_KEY}"

# Preserve legacy HTML portal under /legacy without deleting repo files
mkdir -p build/web/legacy
cp -r public/* build/web/legacy/ 2>/dev/null || true
echo "[FinWise] Unified Flutter Web build complete (output: build/web)."
