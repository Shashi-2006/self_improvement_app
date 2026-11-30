#!/bin/bash
# Build script for Cloudflare Pages Git integration.
# Cloudflare's build image has no Flutter SDK, so this downloads it,
# then builds the web app. Used as the Pages build command:
#   chmod +x build.sh && ./build.sh
# Build output directory: build/web
set -e
FLUTTER_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.35.4-stable.tar.xz"
echo "Downloading Flutter SDK 3.35.4..."
curl -O "$FLUTTER_URL"
echo "Extracting Flutter SDK..."
tar xf flutter_linux_3.35.4-stable.tar.xz
export PATH="$PWD/flutter/bin:$PATH"
flutter --version
flutter pub get
flutter build web --release
echo "Web build done: build/web"
