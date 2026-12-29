#!/bin/zsh
#
#  build-loader.sh
#  SupaLookin
#
#  Created by Weirui Kong on 2026/12/29.
#
# Builds SupaLookin Loader's rootless package from the framework that Scripts/build-xcframework.sh wrote, and prints its
# path. Scripts/setup-theos.sh installs what it needs. See spec/20261229-supalookin-loader.md.

set -euo pipefail

ROOT="${0:A:h:h}"
OUT="$ROOT/build/loader"
export THEOS="${THEOS:-$HOME/theos}"
export SPLKSERVER_FRAMEWORK="$ROOT/build/xcframework/SPLKServer.xcframework/ios-arm64/SPLKServer.framework"

[[ -d "$SPLKSERVER_FRAMEWORK" ]] || { print -u2 "Run Scripts/build-xcframework.sh first."; exit 1 }
VERSION="$(plutil -extract CFBundleShortVersionString raw "$SPLKSERVER_FRAMEWORK/Info.plist")"

cd "$ROOT/JailbreakLoader"
rm -rf .theos packages "$OUT"
make package FINALPACKAGE=1 PACKAGE_VERSION="$VERSION" >&2
mkdir -p "$OUT"
mv packages/*.deb "$OUT/"
print "$OUT"/*.deb
