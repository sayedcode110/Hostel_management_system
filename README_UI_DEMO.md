# Hostel Management System — UI Demo

This package currently contains the four role-based UI panels using local demo data:
- Super Admin
- Owner
- Hostel Admin
- User / Resident

## Run
1. Extract the ZIP.
2. Open the `hostels_management_system` folder in VS Code / Android Studio.
3. Run `flutter pub get`.
4. Run `flutter run -d chrome` for web, or select an Android device.

## Important
- This is a UI-only build. Forms, attendance toggles, notifications and actions are local demonstrations.
- No Firebase initialization, authentication, Firestore writes, payments, uploads or real notifications are performed.
- The existing Firebase configuration files are retained, but backend integration is intentionally not connected in this UI phase.
- The theme uses Poppins as the requested font family name. To display the actual Poppins font, add the font files as assets and register them in `pubspec.yaml`.
