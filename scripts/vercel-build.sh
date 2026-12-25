#!/usr/bin/env bash
set -euo pipefail
INSTALL_DIR="$HOME/flutter"
if [ ! -x "$INSTALL_DIR/bin/flutter" ]; then git clone --depth 1 --branch stable https://github.com/flutter/flutter.git "$INSTALL_DIR"; fi
export PATH="$INSTALL_DIR/bin:$PATH"
flutter config --enable-web
flutter doctor -v
flutter pub get
flutter build web --release --dart-define=SUPABASE_URL="$SUPABASE_URL" --dart-define=SUPABASE_PUBLISHABLE_KEY="$SUPABASE_PUBLISHABLE_KEY"
