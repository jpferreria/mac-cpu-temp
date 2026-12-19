#!/usr/bin/env bash
set -euo pipefail

APP_NAME="cpu-temp"
BUILD_DIR="build"
APP_BUNDLE="${BUILD_DIR}/${APP_NAME}.app"
STAGING_DIR="${BUILD_DIR}/dmg-staging"

VERSION="${1:-$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" Info.plist)}"
DMG_NAME="${APP_NAME}-v${VERSION}.dmg"
DMG_PATH="${BUILD_DIR}/${DMG_NAME}"

if [[ ! -d "${APP_BUNDLE}" ]]; then
    echo "==> ${APP_BUNDLE} not found, running ./build.sh..."
    ./build.sh
fi

cleanup() {
    rm -rf "${STAGING_DIR}"
}
trap cleanup EXIT

echo "==> Packaging ${DMG_NAME}..."
rm -rf "${STAGING_DIR}" "${DMG_PATH}"
mkdir -p "${STAGING_DIR}"

cp -R "${APP_BUNDLE}" "${STAGING_DIR}/${APP_NAME}.app"
ln -s /Applications "${STAGING_DIR}/Applications"

hdiutil create \
    -volname "${APP_NAME} ${VERSION}" \
    -srcfolder "${STAGING_DIR}" \
    -ov \
    -format UDZO \
    -imagekey zlib-level=9 \
    "${DMG_PATH}"

echo "==> Verifying ${DMG_PATH}..."
hdiutil verify "${DMG_PATH}"

SIZE="$(ls -lh "${DMG_PATH}" | awk '{print $5}')"
SHA256="$(shasum -a 256 "${DMG_PATH}" | awk '{print $1}')"

echo "==> Created ${DMG_PATH} (${SIZE})"
echo "    SHA-256: ${SHA256}"
