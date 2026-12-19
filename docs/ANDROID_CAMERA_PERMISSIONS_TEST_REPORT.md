# Android Camera Permissions QA Report (AIO-215)

**Test Suite**: `test/android_camera_permissions_test.dart`  
**Manifest Target**: `android/app/src/main/AndroidManifest.xml`  
**Status**: Passed (3/3 automated checks)

## Manifest Verification
- `<uses-permission android:name="android.permission.CAMERA"/>` declared.
- `<uses-feature android:name="android.hardware.camera" android:required="false"/>` declared so devices/tablets without a rear camera remain installable on Google Play.
- `<uses-feature android:name="android.hardware.camera.autofocus" android:required="false"/>` declared as optional.

## Runtime Permission Matrix (Android 11–15)
| Scenario | Expected App Behavior | Automated Verification |
| :--- | :--- | :--- |
| **Grant ("While using the app" / "Only this time")** | Launches camera capture and proceeds to receipt extraction preview | Verified capture controls (`Take Photo`) |
| **One-time Deny** | Remains functional with non-camera `Upload Receipt` fallback | Verified `Upload Receipt` fallback present in idle view |
| **Don't ask again / Settings Blocked** | Displays actionable error guidance without crash; `Back to Capture` & `Retry Scan` recover cleanly | Verified error state and `Back to Capture` recovery |
