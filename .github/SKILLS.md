# KhojMarga — Agent Engineering Skills & Patterns

## Skill 1: Creating a New Feature Module (`lib/features/<name>/`)
Mirror `lib/features/profile/` strictly using four layers:
1. `domain/` — Immutable Dart entity classes (`fromFirestore` / `toFirestore` or `fromJson` / `toJson`), equality overrides, and abstract repository interfaces.
2. `repository/` — Concrete Firebase (`cloud_firestore`, `firebase_auth`, `firebase_storage`) implementation of the domain repository interface. Wrap Firebase exceptions using `lib/core/` error handlers.
3. `providers/` — Riverpod providers exposing the repository and reactive state (`StreamProvider` for live Firestore collections, `AsyncNotifierProvider` for mutations like saving/bookmarking treks).
4. `presentation/` — Screens and feature-specific widgets consuming Riverpod providers via `ConsumerWidget` or `ConsumerStatefulWidget`. Always handle `.when(data: ..., loading: ..., error: ...)`.

## Skill 2: Migrating a Legacy Screen (`lib/screens/` -> `lib/features/`)
1. Read the target screen in `lib/screens/` and note all fields read from `lib/data/mock_nepal.dart`.
2. Ensure matching fields exist in the feature's `domain/` model and `firestore.rules`.
3. Recreate the UI inside `lib/features/<feature>/presentation/` using shared styling from `lib/theme/` and `lib/core/`.
4. Register the new route in `lib/core/` GoRouter.
5. Verify no references to `mock_nepal.dart` remain in the new screen.

## Skill 3: Writing Tests (`test/`)
1. Do not hit live Firebase in unit/widget tests.
2. Create a fake implementation of the domain repository interface (matching the pattern in `test/`).
3. Override the repository provider in `ProviderScope(overrides: [...])` when testing widgets or providers.
4. Run `flutter test` and `flutter analyze` to confirm zero warnings before finishing a task.

## Skill 4: Updating Project Memory
At the end of a coding session or after completing a roadmap checkbox:
1. Open `.github/MEMORY.md`.
2. Check off completed items in **Ordered Roadmap**.
3. Update **Session Log** with exact files modified, any blockers encountered, and the single next action to take.
