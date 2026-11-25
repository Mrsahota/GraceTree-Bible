# Publishing Grace Tree Bible — Play Store & App Store

## Before you start

```bash
flutter pub get
flutter test                       # all tests must pass
flutter build appbundle --release  # Android (Play Store)
flutter build apk --release        # Android (direct share / testing)
```

App identity: name **Grace Tree Bible**, Android `applicationId` / iOS bundle id
**`com.gracetree.bible`**, version `1.0.0+1` (pubspec.yaml).

---

## Google Play Store (Android)

1. Create a **Google Play Console** account (one-time $25) → Create app → "Grace Tree Bible".
2. **Signing**: generate an upload keystore and put it in `android/key.properties`
   (already wired in `android/app/build.gradle.kts`; the file is git-ignored):
   ```bash
   keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   # android/key.properties:
   # storePassword=... keyPassword=... keyAlias=upload storeFile=/home/.../upload-keystore.jks
   ```
   Play uses **App Signing by Google Play**: upload the signed `.aab`, Google re-signs with the app signing key.
3. Build & upload:
   ```bash
   flutter build appbundle --release
   # upload build/app/outputs/bundle/release/app-release.aab in Play Console → Release → Production
   ```
4. Store listing: use `docs/STORE_LISTING.md` (title, short/full description — also Hindi & Punjabi versions), upload the tree icon (`assets/images/app_icon.png`) as the 512×512 icon, and 2–7 phone screenshots (home tree page, books grid, reader with a verse sheet open, audio screen, themes) + a 1024×500 feature graphic.
5. App content form: category **Books & Reference**, target audience everyone, **ads: No**, **in-app purchases: No**.
6. **Data safety**: declare **"No data collected"** — the app is fully offline, stores settings only on-device (SharedPreferences), no network calls, no analytics, no ads. Use `docs/PRIVACY_POLICY.md` as the privacy policy URL (host it on GitHub Pages or your site).
7. Content rating questionnaire → everyone / utility app. No sensitive content.
8. **Target API level**: Flutter already sets the current required targetSdk — accept in Play Console.
9. Release to **Production** (or staged rollout 5% → 100%).

---

## Apple App Store (iOS)

1. **Apple Developer Program** ($99/yr) → App Store Connect → My Apps → + → iOS, bundle id `com.gracetree.bible`, SKU `gracetree-bible`.
2. On a Mac with Xcode:
   ```bash
   flutter build ios --release --no-codesign   # or open ios/Runner.xcworkspace in Xcode
   ```
   In Xcode: select Runner → Signing & Capabilities → team = your Apple Developer team, **Automatically manage signing** on; set Bundle Identifier `com.gracetree.bible`. Then **Product → Archive** → Distribute App → App Store Connect → upload.
   (`flutter build ios --release` does codesigning itself if your certificates are installed.)
3. App Store Connect: upload build, set version 1.0.0, build number 1, pick the build, fill in listing from `docs/STORE_LISTING.md`, upload the icon (Xcode uses `ios/Runner/Assets.xcassets/AppIcon.appiconset`, already filled) and screenshots (iPhone 6.7" + 6.5" required).
4. **App Privacy**: answer **"No"** to data collection (offline app, on-device settings only) — or link `docs/PRIVACY_POLICY.md`.
5. **Export compliance**: the app uses no encryption beyond platform-standard HTTPS (none at runtime) — answer "No" to uses encryption / it does not use proprietary encryption. flutter_tts uses no encryption.
6. Submit for review. Typical review 24–48 h.

---

## Version bumps

Edit `pubspec.yaml` → `version: 1.0.1+2` (name+build). Then rebuild bundles. Play requires an increasing `versionCode`; App Store requires an increasing `CFBundleVersion`.

## Roll-out tip

Serve the Word safely: start with **staged rollout** on Play (5%) and a phased release on App Store, watch crash-free sessions, then go 100%.
