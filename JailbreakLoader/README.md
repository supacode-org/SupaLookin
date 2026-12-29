# SupaLookin Loader

On a jailbroken device, SupaLookin Loader loads SPLKServer into the apps you pick, so Supa Lookin can inspect them without a rebuild. See `spec/20261229-supalookin-loader.md`.

It supports rootless jailbreaks such as Dopamine (iOS 15 or later). To operate the device as well, install the [SupaLookin Helper](../JailbreakHelper/README.md).

## Install

Add this source in Sileo and install SupaLookin Loader:

```
https://supacode-org.github.io/SupaLookin/
```

It needs AltList and PreferenceLoader. If Sileo can't find AltList, add its author's source, `https://opa334.github.io/`.

## Use

1. In Settings › SupaLookin Loader › Enabled Applications, turn on the apps to inspect.
2. Quit those apps and open them again.
3. Connect the device over USB, keep the app in the foreground, and open Supa Lookin on your Mac.

Shaking the device in one of those apps offers to export its hierarchy as a file.

- Apps that come with iOS are listed, but can't be inspected.
- Up to five apps can be inspected at a time.
- Apps that detect jailbreaks may refuse to run. Turn them off in Settings again.

## Build

```sh
brew install ldid
Scripts/setup-theos.sh
Scripts/build-xcframework.sh
Scripts/build-loader.sh
```

The package is written to `build/loader/`. Every release carries one, which the Sileo source offers.

## License

Based on [LookinLoader2](https://github.com/masterKing/LookinLoader2) by masterKing, under the BSD 3-Clause License ([LICENSE](LICENSE)).
