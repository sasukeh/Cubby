#!/bin/sh
#
# Re-sign a built Cubby.app for Developer ID distribution.
#
# Sparkle ships its helper binaries pre-signed ad-hoc, and Xcode does not re-sign
# code nested inside a framework. The notary service rejects all four of them for
# lacking a Developer ID signature and a secure timestamp, so they have to be
# signed explicitly, innermost first, before the outer bundles are re-sealed.
#
# Usage: scripts/sign-release.sh <path to Cubby.app> [signing identity]

set -e

APP="$1"
IDENTITY="${2:-Developer ID Application: 京平 森山 (R64SQWSBG9)}"

if [ -z "$APP" ] || [ ! -d "$APP" ]; then
    echo "usage: $0 <path to Cubby.app> [signing identity]" >&2
    exit 1
fi

sign() {
    codesign --force --sign "$IDENTITY" --timestamp --options=runtime "$@"
}

SPARKLE="$APP/Contents/Frameworks/Sparkle.framework/Versions/B"

# Autoupdate carries an entitlement from Sparkle that must survive re-signing.
ENTITLEMENTS=$(mktemp -t autoupdate-entitlements).plist
trap 'rm -f "$ENTITLEMENTS"' EXIT
if codesign -d --entitlements "$ENTITLEMENTS" --xml "$SPARKLE/Autoupdate" 2>/dev/null &&
   [ -s "$ENTITLEMENTS" ]; then
    AUTOUPDATE_ENTITLEMENTS="--entitlements $ENTITLEMENTS"
else
    AUTOUPDATE_ENTITLEMENTS=""
fi

echo "Signing Sparkle helpers…"
sign "$SPARKLE/XPCServices/Downloader.xpc"
sign "$SPARKLE/XPCServices/Installer.xpc"
# shellcheck disable=SC2086
sign $AUTOUPDATE_ENTITLEMENTS "$SPARKLE/Autoupdate"
sign "$SPARKLE/Updater.app"

echo "Re-sealing Sparkle.framework…"
sign "$SPARKLE"

echo "Re-sealing the app…"
sign "$APP/Contents/XPCServices/MenuBarItemService.xpc"
sign "$APP"

echo "Verifying…"
codesign --verify --deep --strict --verbose=1 "$APP"

if codesign -dvvv "$APP" 2>&1 | grep -q adhoc; then
    echo "error: the app is still ad-hoc signed" >&2
    exit 1
fi

for helper in \
    "$SPARKLE/XPCServices/Downloader.xpc" \
    "$SPARKLE/XPCServices/Installer.xpc" \
    "$SPARKLE/Autoupdate" \
    "$SPARKLE/Updater.app" \
    "$APP/Contents/XPCServices/MenuBarItemService.xpc"
do
    if codesign -dvvv "$helper" 2>&1 | grep -q adhoc; then
        echo "error: $helper is still ad-hoc signed" >&2
        exit 1
    fi
done

echo "OK — every nested binary carries a Developer ID signature."
