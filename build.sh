#!/usr/bin/env bash
set -euo pipefail

ANDROID_SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/opt/android-sdk}}"
BUILD_TOOLS="$(ls -d "$ANDROID_SDK"/build-tools/* | sort -V | tail -n 1)"
PLATFORM_JAR="$(ls -d "$ANDROID_SDK"/platforms/android-*/android.jar | sort -V | tail -n 1)"

echo "Using build-tools: $BUILD_TOOLS"
echo "Using platform jar: $PLATFORM_JAR"

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$ROOT_DIR/build"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR/res_compiled" "$BUILD_DIR/gen" "$BUILD_DIR/classes" "$BUILD_DIR/dex"

# 1. Compile all Android resources
"$BUILD_TOOLS/aapt2" compile --dir "$ROOT_DIR/res" -o "$BUILD_DIR/res_compiled/resources.zip"

# 2. Link resources + manifest into base APK and emit R.java
"$BUILD_TOOLS/aapt2" link \
  -o "$BUILD_DIR/unsigned.apk" \
  -I "$PLATFORM_JAR" \
  --manifest "$ROOT_DIR/AndroidManifest.xml" \
  --java "$BUILD_DIR/gen" \
  --auto-add-overlay \
  "$BUILD_DIR/res_compiled/resources.zip"

# 3. Compile Java source + generated R.java
javac --release 11 \
  -classpath "$PLATFORM_JAR" \
  -d "$BUILD_DIR/classes" \
  "$BUILD_DIR/gen/com/buckme/venmolauncher/R.java" \
  "$ROOT_DIR/src/com/buckme/venmolauncher/LaunchVenmoActivity.java"

# 4. Convert .class files to DEX
"$BUILD_TOOLS/d8" \
  --min-api 24 \
  --lib "$PLATFORM_JAR" \
  --output "$BUILD_DIR/dex" \
  $(find "$BUILD_DIR/classes" -name "*.class")

# 5. Pack classes.dex into APK
(cd "$BUILD_DIR/dex" && zip -q "$BUILD_DIR/unsigned.apk" classes.dex)

# 6. Align APK for Android R+ memory mapping
"$BUILD_TOOLS/zipalign" -p -f 4 "$BUILD_DIR/unsigned.apk" "$BUILD_DIR/aligned.apk"

# 7. Generate signing keystore if not present
KEYSTORE="$ROOT_DIR/buckme-release.keystore"
if [ ! -f "$KEYSTORE" ]; then
  keytool -genkeypair -v \
    -keystore "$KEYSTORE" \
    -alias buckme \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass buckme2026 -keypass buckme2026 \
    -dname "CN=BuckMe Launcher, OU=Leonida, O=BuckMe, L=Vice City, ST=FL, C=US" \
    >/dev/null 2>&1
fi

# 8. Sign APK (v1 + v2 + v3 schemes)
"$BUILD_TOOLS/apksigner" sign \
  --ks "$KEYSTORE" \
  --ks-key-alias buckme \
  --ks-pass pass:buckme2026 \
  --key-pass pass:buckme2026 \
  --out "$ROOT_DIR/BuckMe.apk" \
  "$BUILD_DIR/aligned.apk"

# 9. Verify signature & manifest metadata
"$BUILD_TOOLS/apksigner" verify --verbose "$ROOT_DIR/BuckMe.apk"
"$BUILD_TOOLS/aapt2" dump badging "$ROOT_DIR/BuckMe.apk" | grep -E "^(package:|minSdkVersion:|targetSdkVersion:|application-label:|launchable-activity:|uses-permission:)"
ls -lh "$ROOT_DIR/BuckMe.apk"
