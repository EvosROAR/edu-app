# edu_app

Cross-platform learning app (Flutter + Firebase) for programming courses with bilingual UI (ID/EN), progress sync, streaks, leaderboard, and an in-app admin CMS.

**Firebase project:** `edu-app-ec176`  
**Firestore region:** `asia-southeast1`

## Features

- Email/password auth with bilingual login flow
- Learning tracks → courses → lessons (Markdown) → exercises (MCQ, true/false, fill-in)
- Sequential course unlock; completed courses stay unlocked
- Progress synced via Firestore (`progress/{uid}/courseProgress/{courseId}`)
- Daily streaks + public leaderboard
- Profile achievements, language toggle, onboarding replay
- Admin content management (tracks, courses, lessons, exercises) for `admins/{uid}` accounts

## Screenshots

| Login | Home | Courses | Profile |
|-------|------|---------|---------|
| ![Login](docs/screenshots/login.png) | ![Home](docs/screenshots/home.png) | ![Courses](docs/screenshots/courses.png) | ![Profile stats & achievements](docs/screenshots/profile-stats.png) |

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.3+
- [Node.js](https://nodejs.org/) 18+ (for seed scripts)
- Firebase CLI: `npm install -g firebase-tools`
- Access to the `edu-app-ec176` Firebase project (or your own fork with updated `firebase_options.dart`)

## Quick start (app)

```bash
# Install dependencies
flutter pub get

# Run on Chrome (or any connected device)
flutter run -d chrome
```

Firebase is already configured in `lib/firebase_options.dart` for this project. If you use your own Firebase project, regenerate options:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

## Firebase setup

### 1. Log in and select project

```bash
firebase login
firebase use edu-app-ec176
```

### 2. Deploy Firestore rules and indexes

```bash
firebase deploy --only firestore
```

This deploys:

- `firestore.rules` — security rules (admin gate, published content, field whitelists)
- `firestore.indexes.json` — composite indexes for course queries

### 3. Promote an admin

Admin access is **not** grantable from the client. In [Firebase Console](https://console.firebase.google.com/) → Firestore:

1. Open collection `admins`
2. **Add document** with **Document ID** = the user's Firebase Auth `uid`
3. Add any field, e.g. `{ "role": "admin" }`

The admin gear icon appears on the home track screen for that account only.

### 4. Seed content (optional)

Seed scripts use the Firebase Admin SDK. Place your service account JSON at:

```
tools/serviceAccountKey.json
```

(Download from Firebase Console → Project settings → Service accounts → Generate new private key. **Do not commit this file.**)

```bash
cd tools
npm install
node seed_tracks.mjs              # Web, Mobile, Backend tracks + sample courses
node seed_learning_paths.mjs      # Fuller learning paths per track
```

Other scripts: `seed_firestore.mjs`, `seed_course_coding_dasar.mjs`, `seed_web_and_mobile_content.mjs`.

## Project structure

```
lib/
  main.dart              # App entry, Provider tree
  screens/               # UI by feature (auth, courses, admin, profile, …)
  services/              # Firebase reads/writes, business logic
  models/                # Firestore document mapping
  l10n/                  # Bilingual UI strings (AppLocalizations)
  theme/                 # AppTheme (dark “code editor” look)
  utils/                 # Pure helpers (unlock, streak, validators)
tools/                   # Node.js Firestore seed & migration scripts
firestore.rules          # Security rules
firestore.indexes.json   # Composite indexes
```

## Tests

```bash
flutter test
```

CI runs `flutter analyze` and `flutter test` on every push/PR (see `.github/workflows/ci.yml`).

Unit tests cover unlock logic, streak dates, validators, progress math, exercise grading, plus widget tests for `AuthGate` and `StreamErrorView`.

## Package ID

- **Android:** `com.eduapp.learning`
- **iOS / macOS:** `com.eduapp.learning`

If you build for Android or iOS with a **new** Firebase project, register these bundle IDs in Firebase Console and run `flutterfire configure`, or download updated `google-services.json` / `GoogleService-Info.plist`.

Web (`flutter run -d chrome`) is unaffected and uses the existing web app config.

## Offline behaviour

Firestore persistence is enabled. Cached content can be read offline; **progress and streak writes require connectivity**. The app shows an offline banner and a clear snackbar when a save fails while offline.

## Cross-platform / website sync

The app and a website can share the same Firestore project. Progress documents use merge writes so partial updates from either client do not overwrite each other. See `lib/services/progress_service.dart` and `tools/website_integration_reference.js`.

## License

Private project — not published to pub.dev (`publish_to: 'none'`).
