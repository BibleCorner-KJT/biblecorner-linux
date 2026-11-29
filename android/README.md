# Bible Corner - KJT for Android

The Android app of Bible Corner - KJT, free and open source (GPL-2.0, like the Linux app in this repository).
The finished app: [Releases](https://github.com/BibleCorner-KJT/biblecorner-linux/releases) (tags `android-<version>`),
or [knowingjesus.today/apps](https://knowingjesus.today/apps/). Installed apps update themselves from `latest.json`
(branch `android-release`).

## What is here

- `native/src/` — the app's own code (Java): the Bible reader, search, study and Study Pads, the Church Fathers,
  audio, today, prayer, maps, games, settings, updates…
- `native/stubs/` — small stand-ins used only to compile `native/src` without the whole project.
- `project/` — the app as an apktool project: the manifest, resources, the small Java/smali shell, and `assets/`
  (the app's words in nine languages, Church Fathers sayings, topics, the offline web pages in `assets/www`).

Not here: `project/assets/pack/` (the offline Bibles and data, about 120 MB). It is the same offline pack as the
Linux app's (branch `pack` of this repository).

## Building

1. Compile `native/src` against the Android SDK (`android.jar`, API 34) and turn it into `classes2.dex` with `d8`.
2. Put the offline pack in `project/assets/pack/`.
3. `apktool b project -o app-unsigned.apk`, then add `classes2.dex` to the APK (`zip app-unsigned.apk classes2.dex`).
4. Sign it with **your own** key (`apksigner` or uber-apk-signer).

An APK you sign yourself installs beside, not over, the official one: only Knowing Jesus Today holds the key of the
official app, and it is never published.
