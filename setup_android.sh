#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
python3 tools/setup_platforms.py android
flutter pub get
flutter analyze
flutter test
