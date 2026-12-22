#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="$(sed -n 's/^version=v//p' "$ROOT/module/module.prop" | head -n1)"
BUILD="$ROOT/build"
DIST="$ROOT/dist"
ZIP="$DIST/FrameMend-v${VERSION}.zip"

find_sdk() {
  local candidates=()
  [ -n "${ANDROID_HOME:-}" ] && candidates+=("$ANDROID_HOME")
  [ -n "${ANDROID_SDK_ROOT:-}" ] && candidates+=("$ANDROID_SDK_ROOT")
  candidates+=("$HOME/Android/Sdk" "/opt/android-sdk" "/usr/lib/android-sdk")
  local d
  for d in "${candidates[@]}"; do
    [ -d "$d/platforms" ] && [ -d "$d/build-tools" ] && { echo "$d"; return 0; }
  done
  return 1
}

SDK="$(find_sdk)" || { echo "Android SDK not found. Set ANDROID_HOME." >&2; exit 1; }
BUILD_TOOLS="$(ls -d "$SDK"/build-tools/* 2>/dev/null | sort -V | tail -n1)"
PLATFORM_DIR="$(ls -d "$SDK"/platforms/android-* 2>/dev/null | sort -V | tail -n1)"
ANDROID_JAR="$PLATFORM_DIR/android.jar"

for tool in aapt2 apksigner zipalign; do
  [ -x "$BUILD_TOOLS/$tool" ] || { echo "Missing $tool in $BUILD_TOOLS" >&2; exit 1; }
done
for tool in keytool zip unzip; do
  command -v "$tool" >/dev/null 2>&1 || { echo "Missing $tool" >&2; exit 1; }
done
[ -f "$ANDROID_JAR" ] || { echo "Missing platform jar: $ANDROID_JAR" >&2; exit 1; }

rm -rf "$BUILD" "$ZIP"
mkdir -p "$BUILD" "$DIST"

"$BUILD_TOOLS/aapt2" compile --dir "$ROOT/overlay/res" -o "$BUILD/res.zip"
"$BUILD_TOOLS/aapt2" link \
  -o "$BUILD/unsigned.apk" \
  -I "$ANDROID_JAR" \
  --manifest "$ROOT/overlay/AndroidManifest.xml" \
  --auto-add-overlay "$BUILD/res.zip"

KEYSTORE="$BUILD/framemend.keystore"
if [ ! -f "$KEYSTORE" ]; then
  keytool -genkeypair \
    -keystore "$KEYSTORE" \
    -alias framemend \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass android -keypass android \
    -dname "CN=Syntax_Volt FrameMend" >/dev/null 2>&1
fi

"$BUILD_TOOLS/zipalign" -f -p 4 "$BUILD/unsigned.apk" "$BUILD/aligned.apk"
"$BUILD_TOOLS/apksigner" sign \
  --ks "$KEYSTORE" --ks-pass pass:android --key-pass pass:android \
  --min-sdk-version 30 \
  --v1-signing-enabled false --v2-signing-enabled true --v3-signing-enabled true \
  --out "$BUILD/framemend.apk" "$BUILD/aligned.apk"

STAGE="$BUILD/module"
mkdir -p "$STAGE/system/product/overlay"
cp "$ROOT/module/module.prop" "$ROOT/module/customize.sh" "$ROOT/module/uninstall.sh" "$STAGE/"
cp "$BUILD/framemend.apk" "$STAGE/system/product/overlay/framemend.apk"
chmod 755 "$STAGE/customize.sh" "$STAGE/uninstall.sh"

(cd "$STAGE" && zip -qr "$ZIP" .)

echo "Built: $ZIP"
