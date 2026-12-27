# Auth module

## Run
1. `flutter create . --platforms=android,ios`  (adds platform folders, keeps these files)
2. In `android/app/src/main/AndroidManifest.xml`, add above `<application`:
   `<uses-permission android:name="android.permission.INTERNET"/>`
   and add `android:allowBackup="false"` inside the `<application` tag.
3. `flutter pub get`
4. `flutter analyze` then `flutter test`
5. `flutter run` (use an Android or iOS device or emulator)

## Test checklist
- Fresh install: onboarding appears. Reopen: it does not.
- Register, enter the emailed code, log in.
- Close and reopen: still logged in.
- Log out, reopen: Login appears.
- Wrong password and airplane mode: a message appears.
- After the access token expires, reopen: still logged in.

## Plug in the real Home screen
Change `Routes.home` in `lib/main.dart`.
