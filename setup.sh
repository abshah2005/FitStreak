#!/usr/bin/env bash
# One-time setup on macOS / Linux / Git Bash. Run from the project folder:
#   bash setup.sh
set -euo pipefail

echo "==> Generating the Android project (your lib/ and test/ are kept as-is)"
flutter create . --platforms=android --org com.shamaim --project-name storefront

echo "==> Installing packages"
flutter pub get

echo "==> Applying Android security settings"
dart run tool/patch_android.dart

echo "==> Static analysis"
flutter analyze || true

echo "==> Tests"
flutter test

echo
echo "Done. Plug in a device or start an emulator, then run:  flutter run"
