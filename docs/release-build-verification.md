# FinWise Flutter Release Build Verification (`AIO-259`)

**Date:** 2026-12-30  
**Base Commit:** `8310764` (`origin/main`)  
**Branch:** `test/AIO-259-verify-flutter-release`

---

## 1. Repository Confirmation
This repository **contains both** a Flutter mobile application (`pubspec.yaml` v`1.0.0+1`, `lib/`, `android/`, `ios/`, `web/`, `test/*_test.dart`) and the Vercel Web Portal (`*.html`, `public/`, `api/*.js`).

---

## 2. Release-Blocking Issue Found & Fixed
| Finding | Impact in Release APK | Fix Implemented |
| :--- | :--- | :--- |
| `android/app/src/main/AndroidManifest.xml` omitted `<uses-permission android:name="android.permission.INTERNET"/>` | Debug builds inherit `INTERNET` from `src/debug/AndroidManifest.xml`, so **release APK builds** would fail all Supabase Cloud, OAuth, and Gemini API requests | Added `<uses-permission android:name="android.permission.INTERNET"/>` to `android/app/src/main/AndroidManifest.xml` |
| `android:label="finwise_app"` in `AndroidManifest.xml` | Launcher displayed raw package name instead of brand name | Updated `android:label="FinWise"` |

> **Signing Note (`android/app/build.gradle.kts`):** `buildTypes.release` currently uses `signingConfig = signingConfigs.getByName("debug")` for internal/beta APK builds. Before Google Play Store submission, configure `android/key.properties` with a production upload keystore.

---

## 3. Actual Command Execution Outputs (Unedited)

### A. Automated Flutter Release Manifest & Config Preflight (`scripts/verify-flutter-release.ps1`)
```text
> powershell -ExecutionPolicy Bypass -File scripts/verify-flutter-release.ps1

[PASS] Flutter Project Present — pubspec.yaml and lib/main.dart found
[PASS] Release Version Format — pubspec.yaml declares semantic version + build number (1.0.0+1)
[PASS] Bundled Logo Assets Exist — Declared Flutter assets present on disk
[PASS] Android Release INTERNET Permission — Release AndroidManifest.xml includes INTERNET permission
[PASS] Android Display Label — Android launcher label set to FinWise
[PASS] OAuth Deep-Link Scheme — Supabase OAuth and reset-password intent filters configured
[PASS] Android Application ID & Java 17 — build.gradle.kts targets com.finwise.finwise_app on Java 17
[PASS] Web Entry Present — web/index.html present for Flutter web target

FLUTTER_RELEASE_PREFLIGHT: PASSED=8 FAILED=0 TOTAL=8
```

### B. Direct Flutter SDK Release Build Attempt (`flutter build apk --release --no-pub`)
```text
Dart SDK version: 3.14.0 (stable) (Wed Nov 4 16:28:39 2026 -0800) on "windows_x64"

> flutter build apk --release --no-pub
Flutter failed to open a file at "C:\Users\sheng\OneDrive\Documents\Github\flutter\bin\cache\lockfile".
The flutter tool cannot access the file or directory.
Please ensure that the SDK and/or project is installed in a location that has read/write permissions for the current user.
```

### C. Local Environment Status & Action Needed for Full Binary Compilation
- **Observed Blocker (Local Workstation Only):** The local Flutter SDK is stored inside a OneDrive-managed path (`C:\Users\sheng\OneDrive\Documents\Github\flutter`), which prevents the Flutter CLI from opening `bin\cache\lockfile`. Additionally, `node`/`npm` is not installed on this Windows host.
- **How to Complete Full Release Binary Compilation:**
  1. Move the Flutter SDK out of OneDrive to a local non-synced directory (e.g., `C:\src\flutter`) and update `PATH`, **or** run in GitHub Actions Ubuntu CI:
     ```bash
     flutter pub get
     flutter analyze
     flutter test
     flutter build apk --release
     ```
  2. For the Vercel Web Portal, Vercel automatically builds and deploys root/public assets + `api/*.js` functions on Node `22.x` (`npm run check:api && npm run check:parity`).
