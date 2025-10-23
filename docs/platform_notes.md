# Platform notes for location permissions

Android
- After `flutter create .`, edit `android/app/src/main/AndroidManifest.xml`:
  - Add inside `<manifest>`: `<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />`
  - If targeting Android 12+, also consider `ACCESS_COARSE_LOCATION`.

iOS
- After `flutter create .`, edit `ios/Runner/Info.plist` and add keys:
  - `NSLocationWhenInUseUsageDescription` with a short message about why the app uses location.

Web
- Geolocator funciona si el sitio usa HTTPS o `localhost`.

