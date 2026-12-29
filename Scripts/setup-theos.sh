#!/bin/zsh
#
#  setup-theos.sh
#  SupaLookin
#
#  Created by Weirui Kong on 2026/12/29.
#
# Installs what JailbreakLoader builds with, at fixed revisions: Theos (in $THEOS, ~/theos by default), an iOS SDK with
# private frameworks, and AltList. Needs ldid (brew install ldid). See spec/20261229-supalookin-loader.md.

set -euo pipefail

export THEOS="${THEOS:-$HOME/theos}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

checkout() {
    git init -q "$2"
    git -C "$2" remote add origin "https://github.com/$1.git" 2> /dev/null || true
    git -C "$2" fetch -q --depth 1 --filter=blob:none origin "$3"
}

if [[ ! -e "$THEOS/makefiles/common.mk" ]]; then
    checkout theos/theos "$THEOS" b2f08eedd885cc733dfd26efa1bc8995bcc4bafc
    git -C "$THEOS" checkout -q FETCH_HEAD
    git -C "$THEOS" submodule update -q --init --recursive --depth 1
fi

if [[ ! -e "$THEOS/sdks/iPhoneOS16.5.sdk" ]]; then
    checkout theos/sdks "$WORK/sdks" 87295f1333980f7d0d6f69a0c6ba57fa11fe5c6d
    git -C "$WORK/sdks" sparse-checkout set iPhoneOS16.5.sdk
    git -C "$WORK/sdks" checkout -q FETCH_HEAD
    mkdir -p "$THEOS/sdks"
    mv "$WORK/sdks/iPhoneOS16.5.sdk" "$THEOS/sdks/"
fi

if [[ ! -e "$THEOS/lib/iphone/rootless/AltList.framework" ]]; then
    checkout opa334/AltList "$WORK/AltList" 9db09f92eff0404ae7fa9c2fe6c25ba13d5e02d7
    git -C "$WORK/AltList" checkout -q FETCH_HEAD
    make -C "$WORK/AltList" FINALPACKAGE=1 THEOS_PACKAGE_SCHEME=rootless
    mkdir -p "$THEOS/lib/iphone/rootless"
    cp -R "$WORK/AltList/.theos/obj/AltList.framework" "$THEOS/lib/iphone/rootless/"
fi
