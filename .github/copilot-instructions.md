# KhojMarga — GitHub Copilot Project Instructions

## Project Overview
KhojMarga is a cross-platform Flutter trek-discovery app (Android, iOS, Web, Windows, Linux, macOS).
We are actively migrating from a legacy prototype (`StatefulWidget` + static mock data) to a clean, scalable **Riverpod + GoRouter + Firebase** architecture.

## Directory Map & Rules
- `lib/main.dart` — App entry point. Currently still wired to the legacy 4-tab shell (Discover, Saved, Plan, Profile).
- `lib/core/` — Shared constants, GoRouter config, themes, validators, error handling, and core widgets.
- `lib/features/` — **Target architecture.** Every feature must use `domain/`, `repository/`, `providers/`, and `presentation/`.
    - `lib/features/profile/` is our reference implementation (uses Firebase Auth, Firestore, and Storage).
- `lib/screens/`, `lib/models/`, `lib/data/mock_nepal.dart` — **LEGACY / READ-ONLY.** Do NOT add new features, models, or screens here. Only inspect them when migrating data or UI to `lib/features/`.
- `firestore.rules` & `storage.rules` — Enforce owner-only profile/avatar writes and public reads for published treks and trek images.
- `tools/seed/` — Node.js script for seeding sample trek data into Firestore.
- `test/` — Contains widget, profile, domain, repository-fake, and validator tests.

## Mandatory Coding Rules
1. **State Management:** Always use **Riverpod** (`AsyncNotifier` / `FutureProvider` / `StreamProvider`). Never introduce `setState` for business logic or data fetching.
2. **Navigation:** Always use **GoRouter** defined in `lib/core/`. Never use `Navigator.push` directly.
3. **Model Priority:** Always use `lib/features/profile/domain/user_profile.dart`. Never import the legacy `lib/models/user_profile.dart` in new code.
4. **Testing:** Whenever adding or updating a repository or provider, add or update corresponding fake-repository and unit tests in `test/`.
5. **Session Continuity:** Always read `.github/MEMORY.md` before starting major tasks, and update `.github/MEMORY.md` when milestones are completed.
