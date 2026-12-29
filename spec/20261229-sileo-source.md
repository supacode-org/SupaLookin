# A Sileo source for the SupaLookin Helper

## Summary

The SupaLookin Helper can be installed and updated from Sileo. This repository's GitHub Pages site is the source:

`https://supacode-org.github.io/SupaLookin/`

Installing it from Supa Lookin's "Operating Devices" sheet works as before (see `20261118-protocol-v2-m12-jailbreak-input.md`).

## The source

A flat APT repository of static files:

| File | Holds |
|---|---|
| `Release` | the source's name and description, its architecture (`iphoneos-arm64`, rootless), and the size and SHA-256 of both `Packages` files |
| `Packages`, `Packages.gz` | the package's own control fields, plus `Filename`, `Size` and `SHA256` |
| `debs/<package>_<version>_<architecture>.deb` | the package |
| `CydiaIcon.png` | the source's icon, from `Docs/Images/icon.png` |
| `index.html` | a page for browsers, with the address and an "Add to Sileo" link |

- **The package** is the copy in `SupaLookin/Live/Resources/`, the same file the app bundles. The control fields are read out of it, so the index always describes the file it points to.
- **Only the current version** is offered.
- **The source is unsigned.** Sileo on iOS accepts that. HTTPS protects the index, and the index's hashes protect the package.

## Building and deploying

`Scripts/build-sileo-source.sh` writes the source to `build/sileo-source/`. Nothing it generates is committed.

`.github/workflows/sileo-source.yml` runs the script and deploys the result to GitHub Pages. It runs on a push to `master` that changes the package, the icon, the script or the workflow, and by hand. The repository's Pages source has to be set to GitHub Actions.

Sileo offers an update only when the version rises, so a changed helper needs a higher `Version` in `JailbreakHelper/control`.

## Verification

- The sizes and hashes in `Release` and `Packages` match the files, and `Packages.gz` unpacks to `Packages`.
- The package in `debs/` is identical to the bundled one.
- After deploying, the source's files are served, and on a rootless jailbreak Sileo adds the source and installs the helper.

## Update: built on Linux

The workflow runs on `ubuntu-24.04`, since deploying a few static files shouldn't wait for a macOS runner. `Scripts/build-sileo-source.sh` is a bash script that uses only tools found on both macOS and Ubuntu.

Neither resizes images the same way, so the source's icon is committed at its final size, 180 × 180, as `JailbreakHelper/CydiaIcon.png`. A change to that file deploys the source, in place of `Docs/Images/icon.png`.

## Update: SupaLookin Loader (see `20261229-supalookin-loader.md`)

The source also offers SupaLookin Loader. Its package comes from the latest GitHub release, so the workflow also runs after each successful release. `Scripts/build-sileo-source.sh` takes such packages as arguments.
