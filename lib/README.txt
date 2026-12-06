HOSTELPRO - FLUTTER LIB SOURCE

This is a UI-first Flutter implementation for a multi-hostel management ERP.

Included:
- Role preview login: Global Super Admin, Hostel Owner, Hostel Admin, Student/User
- Responsive sidebar dashboard shell
- Super admin hostel overview and hostel list
- Owner/admin workspace navigation
- Application table with demo approve/reject actions
- Room and bed availability cards
- Student hostel exploration and application form
- Demo flags/conduct review screen with due-process explanation
- Reusable theme, widgets, models, controller and demo data

REQUIREMENT:
Add GetX to pubspec.yaml if it is not already present:
  get: ^4.7.2

Then run:
  flutter pub get
  flutter run -d chrome

IMPORTANT:
This package contains UI and local demo state only. Login is not authenticated, data is not persisted,
and no Firebase/database/Cloud Functions are connected. The role dropdown is only for previewing
screens. Do not use demo flags as real allegations. Real flag records must be evidence-reviewed,
visible only to authorized parties, and include notification, correction and appeal workflows.

Copy this folder's contents into your Flutter project's lib/ directory.
