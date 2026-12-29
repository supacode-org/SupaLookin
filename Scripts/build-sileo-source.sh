#!/bin/bash
#
#  build-sileo-source.sh
#  SupaLookin
#
#  Created by Weirui Kong on 2026/12/29.
#
# Writes the Sileo source that offers the SupaLookin Helper to build/sileo-source. See spec/20261229-sileo-source.md.
# It runs on Linux in the workflow, so it sticks to tools that both macOS and Ubuntu have.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/build/sileo-source"
DEB="$ROOT/SupaLookin/Live/Resources/org.supacode.app.lookin.splkhid.deb"
URL="https://supacode-org.github.io/SupaLookin/"

CONTROL="$(ar -p "$DEB" control.tar.gz | tar -xzOf - ./control)"
field() { sed -n "s/^$1: //p" <<< "$CONTROL"; }
size() { wc -c < "$1" | tr -d ' '; }
sha256() { shasum -a 256 "$1" | cut -d ' ' -f 1; }

ARCHITECTURE="$(field Architecture)"
FILENAME="debs/$(field Package)_$(field Version)_$ARCHITECTURE.deb"

rm -rf "$OUT"
mkdir -p "$OUT/debs"
cd "$OUT"
cp "$DEB" "$FILENAME"
cp "$ROOT/JailbreakHelper/CydiaIcon.png" .

cat > Packages <<END
$CONTROL
Filename: ./$FILENAME
Size: $(size "$FILENAME")
SHA256: $(sha256 "$FILENAME")

END
gzip -9nk Packages

# Sileo rejects a Release without Architectures or Components, even for a flat repository.
cat > Release <<END
Origin: Supa Lookin
Label: Supa Lookin
Suite: stable
Version: 1.0
Codename: ios
Architectures: $ARCHITECTURE
Components: main
Description: The SupaLookin Helper, which lets Supa Lookin operate jailbroken devices.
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
<p>This source offers the SupaLookin Helper, which lets Supa Lookin operate jailbroken devices. It needs iOS 15 or later and a rootless jailbreak.</p>
<p><a href="sileo://source/$URL">Add to Sileo</a>, or add this address by hand:</p>
<p><code>$URL</code></p>
<p><a href="https://github.com/supacode-org/SupaLookin">Supa Lookin on GitHub</a></p>
</html>
END

echo "$OUT"
