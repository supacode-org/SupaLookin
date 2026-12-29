# SupaLookin Loader

## Summary

SupaLookin Loader loads SPLKServer into apps on a jailbroken device, so Supa Lookin can inspect them without a rebuild. The apps are picked in Settings.

It follows [LookinLoader2](https://github.com/masterKing/LookinLoader2) (BSD 3-Clause), which does this for LookinServer. The structure, dependencies, settings page and loading are LookinLoader2's; this document lists what differs and why.

It is a package of its own, next to the SupaLookin Helper (`20261118-protocol-v2-m12-jailbreak-input.md`). The Loader makes apps inspectable; the Helper lets the Mac operate the device. Neither needs the other.

## The package

| Field | Value |
|---|---|
| `Package` | `org.supacode.app.lookin.loader` |
| `Name` | SupaLookin Loader |
| `Version` | the release's version, the same as the SPLKServer inside |
| `Architecture` | `iphoneos-arm64` (rootless) |
| `Section` | Tweaks |
| `Depends` | `firmware (>= 15.0), mobilesubstrate (>= 0.9.5000), com.opa334.altlist, preferenceloader` |

As in LookinLoader2, ElleKit provides `mobilesubstrate` on rootless jailbreaks, AltList provides the app list, and PreferenceLoader adds the entry to Settings.

Under `/var/jb/Library/`:

| Path | Holds |
|---|---|
| `Frameworks/SPLKServer.framework` | the device slice of `SPLKServer.xcframework` |
| `MobileSubstrate/DynamicLibraries/SupaLookinLoader.dylib`, `.plist` | the tweak, filtered to `com.apple.UIKit` |
| `PreferenceBundles/SupaLookinLoader.bundle` | the settings page |
| `PreferenceLoader/Preferences/SupaLookinLoader.plist` | its entry in Settings |

The tweak and the settings page are built for arm64 and arm64e, as LookinLoader2's are, because Settings itself is an arm64e process. The framework is arm64.

## Settings

Settings › SupaLookin Loader has one item, "Enabled Applications". It opens AltList's `ATLApplicationListMultiSelectionController` with a search bar, and user and system apps in separate sections. Every app is off by default.

The choice is saved as `selectedApplications`, an array of bundle identifiers, in `org.supacode.app.lookin.loader.plist`. It takes effect the next time the app launches. The page ends with LookinLoader2's copyright notice and license.

## Loading

The tweak's constructor runs in each UIKit process:

1. It reads `selectedApplications`, and does nothing if the process's bundle identifier isn't in it.
2. It does nothing if the class `SPLKServerLoader` already exists: the app embeds SPLKServer itself, and a second copy would clash.
3. It opens `SPLKServer.framework/SPLKServer` with `dlopen`, and logs the reason if that fails.

SPLKServer starts itself when the app finishes launching, so nothing calls it.

**Shaking the device** shows a menu, as in LookinLoader2, holding Export and Cancel. Export posts `SPLK_Export`. The menu hangs on `UIWindow`, the end of the responder chain, so an app that handles shakes itself still gets them. The 2D and 3D items are left out, because SPLKServer only answers them with a notice that the feature was removed.

## Building

The source is in `JailbreakLoader/`, a Theos project laid out like LookinLoader2, with LookinLoader2's `LICENSE`. `Scripts/build-loader.sh` takes the framework from `Scripts/build-xcframework.sh` and builds the package with `THEOS_PACKAGE_SCHEME=rootless`. `Scripts/setup-theos.sh` installs Theos, the iOS 16.5 SDK and AltList at fixed revisions, the same way locally and in the workflow.

`release.yml` builds the package after the xcframework and attaches it to the GitHub release. It isn't committed, since it carries the framework and changes with every release.

`sileo-source.yml` also runs when a release finishes. It takes the Loader from the latest release and the Helper from the repository, and lists both.

## Limits

- **Rootless only**, as with the Helper.
- **arm64 apps only.** SPLKServer has no arm64e slice, so it can't load into arm64e processes, which Apple's own apps are. They are listed, as in LookinLoader2, but selecting one has no effect.
- **Five apps at a time**, the number of ports SPLKServer has on a device.
- Apps that detect jailbreaks or injected code may refuse to run.

## Verification

- **The package**: its files, dependencies and architecture are as above, and the binaries are signed.
- **The source**: it lists both packages, with sizes and hashes that match.
- **On a simulator**, with the tweak compiled for it and inserted into Contacts: nothing loads while Contacts isn't selected; SPLKServer listens once it is; an SPLKServer already there is left alone; a shake shows the menu.
- **On a rootless device**:
  - Sileo installs the Loader with its dependencies, and Settings shows its entry;
  - a selected App Store app shows up in Supa Lookin after a relaunch and can be inspected, and stops showing up once it's deselected;
  - an app that embeds SPLKServer still works when selected;
  - shaking a selected app offers Export.
