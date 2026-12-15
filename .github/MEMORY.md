# KhojMarga — Project Memory & Current Situation

## Last Updated
- 2026-12-15 — Android Firebase initialization and Riverpod Firestore wiring verified.

## Current Architecture State
- **Active App Flow:** `lib/main.dart` is still running the legacy 4-tab `StatefulWidget` shell backed by `lib/data/mock_nepal.dart`.
- **Built & Ready (Not Yet Wired to `main.dart`):**
    - `lib/core/` (router, themes, constants, validators, error handling).
    - `lib/features/profile/` (complete feature module with Firebase Auth, Firestore, and Storage).
    - `firestore.rules` and `storage.rules`.
    - `tools/seed/` Node.js Firestore seeder.
    - Existing unit, widget, validator, and repository-fake tests in `test/`.
- **Verified Structure Details:**
    - The profile feature currently uses `lib/features/profile/data/` rather than the target `repository/` directory described by the project conventions.
    - The profile implementation includes Riverpod providers and a repository abstraction, but legacy `Navigator.push` calls remain in profile and edit-profile presentation code.
    - `lib/core/router/app_router.dart` exists and uses GoRouter, but is not the active router because `lib/main.dart` uses `MaterialApp`.
    - `lib/main.dart` initializes Firebase before `ProviderScope`; Android Google Services Gradle plugin and local `android/app/google-services.json` configure project `marga-khoj` for package `com.example.khojmarga`.
    - Firestore is exposed through `lib/core/firebase/firebase_providers.dart` and injected into trek, saved-trek, and profile repositories. The active legacy shell still displays mock trek data; Firestore repository fallbacks can mask read failures.
    - Trek discovery, search, saved treks, details, and trip plans remain StatefulWidget/mock-data implementations under `lib/screens/`, `lib/models/`, and `lib/data/`.
    - No project-local `firebase.json` or `.firebaserc` configuration was found for emulator or deployment setup.
- **Pending Migration:**
    - Trek discovery, search, saved treks, and trek details still rely on `mock_nepal.dart` and `lib/screens/`.
    - Duplicate `UserProfile` models exist (`lib/models/user_profile.dart` vs `lib/features/profile/domain/user_profile.dart`).

## Ordered Roadmap (Next Tasks)
- [ ] **Step 1:** Verify `tools/seed/` and seed initial Nepal trek data into Firestore.
- [x] **Step 2a:** Initialize Firebase before `ProviderScope` and inject Firestore through Riverpod.
- [ ] **Step 2b:** Connect `lib/core/` GoRouter and route trek UI through Firestore providers.
- [ ] **Step 3:** Create `lib/features/treks/` (`domain/`, `repository/`, `providers/`, `presentation/`) mirroring `lib/features/profile/`.
- [ ] **Step 4:** Connect Discover, Search, Trek Details, and Saved tabs to Firestore via `lib/features/treks/`.
- [ ] **Step 5:** Delete legacy `lib/models/`, `lib/screens/`, and `lib/data/mock_nepal.dart` once all routes are migrated and `flutter test` passes.

## Session Log (What Was Done & What Remains)
- **Completed:** Repository structure audited; `.github/` instruction files normalized into the required hidden directory; `lib/` and `test/` scanned against the live memory.
- **Verified Next Candidate:** Step 1 remains blocked as the first practical step unless Firebase project/emulator configuration is supplied; Step 2 can proceed as the next code migration once Firebase initialization configuration is available.
- **Sprint 3 tracking:** Inspected existing backend/state-management structure and dependencies. No location tracking, route history, GPX, pace/ETA, or off-route implementation exists. Added the initial backend domain contract at `lib/features/tracking/domain/track_point.dart`; tracking services/repositories and platform location integration remain unimplemented.
- **Sprint 3 Batch 1:** Added pure-Dart tracking metrics and incremental/list calculation with elevation deadband, Naismith-style pace/ETA prediction, polyline off-route detection, and tracking input/session validators under `lib/features/tracking/domain/`. No UI, Firestore implementation, or existing tests were changed. `flutter analyze` passed.
- **Sprint 3 Batch 2:** Added immutable `TrackSession` map serialization, a pure-Dart GPX 1.1 serializer/parser, a tracking repository contract, and an in-memory implementation under `lib/features/tracking/`. No UI, Firestore implementation, or existing tests were changed. `flutter analyze` passed.
- **Sprint 3 Batch 3:** Added Geolocator 14, Android location/foreground-service permissions, a permission-validated location stream service with pause/resume/stop, and Riverpod tracking providers/notifier that calculate metrics, ETA, off-route status, and save completed sessions through the repository contract. The provider defaults to in-memory storage for Database-team replacement. `flutter analyze` passed. Geolocator's Android foreground notification improves background priority but does not guarantee continued location updates after the app/activity is killed; the plugin documents that limitation.
- **Firebase Android connection:** Initialized Firebase before `ProviderScope`; added a shared Riverpod Firestore provider and injected it into trek, saved-trek, and profile repositories. Verified Google Services Gradle output targets `marga-khoj` / `com.example.khojmarga`; `flutter analyze`, `flutter test`, and `flutter build apk --debug` pass. No Android device/emulator is attached, so runtime Firestore reads remain to be verified. The active legacy trek shell still uses mock data, and `firebase_options.dart` currently contains placeholders and is not used.
