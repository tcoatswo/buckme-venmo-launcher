<p align="center">
  <img src="assets/buckme-icon.png" alt="BuckMe App Icon" width="128" style="border-radius: 28px;" />
</p>

<h1 align="center">BuckMe — GTA VI Venmo Launcher for Android</h1>

<p align="center">
  A lightweight, zero-permission Android launcher shortcut that puts GTA VI's <strong>BuckMe</strong> icon on your Home Screen and launches <strong>Venmo</strong> instantly — full native size, no shortcut arrow badge.
</p>

---

## Why?

If you try to swap Venmo's icon on Android using a shortcut app:
- **Pinned shortcuts** show an ugly shortcut arrow badge in the corner.
- **1×1 widgets** remove the badge, but render smaller than real app icons.

**BuckMe** is a tiny (~278 KB) native Android launcher app that gives you:
- **Full-size adaptive app icon** (supports circular, squircle, rounded-square, and Android 13+ Material You themed icons)
- **Labeled `BuckMe`** with **zero shortcut badge**
- **Instant launch**: opens Venmo (`com.venmo`) transparently with no UI flash and automatically excludes itself from Recent Apps
- **Zero permissions requested** — 100% open source and inspectable in [`LaunchVenmoActivity.java`](src/com/buckme/venmolauncher/LaunchVenmoActivity.java)

---

## Download & Install

1. Go to the **[Latest Release](../../releases/latest)** and download **`BuckMe.apk`** on your Android phone (Android 7.0+).
2. Tap **`BuckMe.apk`** to install (enable *Install unknown apps* if prompted; if Play Protect shows an unrecognized developer notice for a self-signed APK, tap **More details → Install anyway**).
3. Drag **BuckMe** from your app drawer onto your Home Screen.

> Prefer not to install an APK? You can also grab `buckme-icon.png` from the release assets and apply it manually via **Samsung Good Lock → Theme Park**, **Shortcut Maker**, or a custom launcher (**Nova / Lawnchair / Niagara**).

---

## How It Works

The entire app is a single transparent Android `Activity` ([`LaunchVenmoActivity.java`](src/com/buckme/venmolauncher/LaunchVenmoActivity.java)):

1. Calls `PackageManager.getLaunchIntentForPackage("com.venmo")` (declared via `<queries>` in [`AndroidManifest.xml`](AndroidManifest.xml) for Android 11+ package visibility — no permissions required).
2. Falls back to the `venmo://` URI scheme if needed, or opens Venmo's Play Store page if Venmo isn't installed.
3. Immediately calls `finish()` with `excludeFromRecents="true"` so it never lingers in your app switcher.

---

## Build From Source

Requires JDK 11+ and Android SDK Build-Tools 35 (`aapt2`, `d8`, `zipalign`, `apksigner`) + `android-35` platform jar:

```bash
./build.sh
```

This compiles resources, builds `classes.dex`, aligns, signs, and verifies `BuckMe.apk`.

---

## Disclaimer

Fan-made utility inspired by the fictional *BuckMe* brand in *Grand Theft Auto VI*. Not affiliated with, endorsed by, or connected to Rockstar Games, Take-Two Interactive, Venmo, or PayPal.
