#!/bin/bash
#
#  build-sileo-source.sh
#  SupaLookin
#
#  Created by Weirui Kong on 2026/12/29.
#
# Writes the Sileo source to build/sileo-source. It offers the SupaLookin Helper, and SupaLookin Loader or any other
# packages given as arguments. See spec/20261229-sileo-source.md and spec/20261229-supalookin-loader.md.
# It runs on Linux in the workflow, so it sticks to tools that both macOS and Ubuntu have.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/build/sileo-source"
HELPER="$ROOT/SupaLookin/Live/Resources/org.supacode.app.lookin.splkhid.deb"
URL="https://supacode-org.github.io/SupaLookin/"

DEBS=("$HELPER")
for deb in "$@"; do
    # An unmatched glob arrives as it was typed.
    if [[ -e "$deb" ]]; then
        DEBS+=("$(cd "$(dirname "$deb")" && pwd)/$(basename "$deb")")
    fi
done

field() { sed -n "s/^$1: //p" <<< "$CONTROL"; }
size() { wc -c < "$1" | tr -d ' '; }
sha256() { shasum -a 256 "$1" | cut -d ' ' -f 1; }

rm -rf "$OUT"
mkdir -p "$OUT/debs"
cd "$OUT"
cp "$ROOT/JailbreakHelper/CydiaIcon.png" .

for deb in "${DEBS[@]}"; do
    CONTROL="$(ar -p "$deb" control.tar.gz | tar -xzOf - ./control)"
    FILENAME="debs/$(field Package)_$(field Version)_$(field Architecture).deb"
    cp "$deb" "$FILENAME"
    cat >> Packages <<END
$CONTROL
Filename: ./$FILENAME
Size: $(size "$FILENAME")
SHA256: $(sha256 "$FILENAME")

END
done
gzip -9nk Packages

# Sileo rejects a Release without Architectures or Components, even for a flat repository.
cat > Release <<END
Origin: Supa Lookin
Label: Supa Lookin
Suite: stable
Version: 1.0
Codename: ios
Architectures: iphoneos-arm64
Components: main
Description: Inspect apps and operate jailbroken devices with Supa Lookin on your Mac.
Date: $(LC_ALL=C date -u '+%a, %d %b %Y %H:%M:%S UTC')
SHA256:
 $(sha256 Packages) $(size Packages) Packages
 $(sha256 Packages.gz) $(size Packages.gz) Packages.gz
END

cat > index.html <<END
<!DOCTYPE html>
<html lang="en">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light dark">
<title>Supa Lookin for Sileo</title>
<style>body { font: 17px/1.5 system-ui; max-width: 32em; margin: 3em auto; padding: 0 1em; overflow-wrap: anywhere }</style>
<img src="CydiaIcon.png" width="90" height="90" alt="">
<h1>Supa Lookin for Sileo</h1>
<p>For rootless jailbreaks on iOS 15 or later:</p>
<ul>
<li><b>SupaLookin Loader</b> makes the apps you pick in Settings inspectable in Supa Lookin.</li>
<li><b>SupaLookin Helper</b> lets Supa Lookin operate the device.</li>
</ul>
<p><a href="sileo://source/$URL">Add to Sileo</a>, or add this address by hand:</p>
<p><code>$URL</code></p>
<p><a href="https://github.com/supacode-org/SupaLookin">Supa Lookin on GitHub</a></p>
</html>
END

echo "$OUT"
