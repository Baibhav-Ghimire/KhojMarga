# KhojMarga — Project Memory & Current Situation

## Last Updated
- 2026-12-03 — Repository structure and instruction files verified.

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
    - Firebase initialization is not yet present in `lib/main.dart`; Firebase dependencies are installed and security rules exist.
    - Trek discovery, search, saved treks, details, and trip plans remain StatefulWidget/mock-data implementations under `lib/screens/`, `lib/models/`, and `lib/data/`.
    - No project-local `firebase.json` or `.firebaserc` configuration was found for emulator or deployment setup.
- **Pending Migration:**
    - Trek discovery, search, saved treks, and trek details still rely on `mock_nepal.dart` and `lib/screens/`.
    - Duplicate `UserProfile` models exist (`lib/models/user_profile.dart` vs `lib/features/profile/domain/user_profile.dart`).

## Ordered Roadmap (Next Tasks)
- [ ] **Step 1:** Verify `tools/seed/` and seed initial Nepal trek data into Firestore.
- [ ] **Step 2:** Refactor `lib/main.dart` to initialize Firebase, wrap root in `ProviderScope`, and connect `lib/core/` GoRouter.
- [ ] **Step 3:** Create `lib/features/treks/` (`domain/`, `repository/`, `providers/`, `presentation/`) mirroring `lib/features/profile/`.
- [ ] **Step 4:** Connect Discover, Search, Trek Details, and Saved tabs to Firestore via `lib/features/treks/`.
- [ ] **Step 5:** Delete legacy `lib/models/`, `lib/screens/`, and `lib/data/mock_nepal.dart` once all routes are migrated and `flutter test` passes.

## Session Log (What Was Done & What Remains)
- **Completed:** Repository structure audited; `.github/` instruction files normalized into the required hidden directory; `lib/` and `test/` scanned against the live memory.
- **Verified Next Candidate:** Step 1 remains blocked as the first practical step unless Firebase project/emulator configuration is supplied; Step 2 can proceed as the next code migration once Firebase initialization configuration is available.
