# LuxeCart (integrated app)

```
flutter create . --platforms=android,ios
flutter pub get
flutter analyze
flutter test
flutter run
```

Add to `android/app/src/main/AndroidManifest.xml`, above `<application`:
`<uses-permission android:name="android.permission.INTERNET"/>`

All products come from the store API (`https://accessories-eshop.runasp.net`).
