# Shreeya Timilsina – Sprint 1 to 4 implementation notes

Branch: `shreeya` (based on `f153513`). Nothing here was committed or pushed.

## How verification was done (read this first)

The environment used to produce this work had **no Flutter SDK and no access to
pub.dev**, so `flutter pub get`, `flutter analyze`, `flutter test` and a device
run were **not** possible. What was done instead:

- **Parse check** of every new/changed Dart file with Dart 3.14 (`dart format`).
  This proves syntax only, not types or widget behaviour.
- **Pure-Dart logic tests were executed** on the Dart VM through a throw-away
  stand-in for `package:flutter_test` (not part of the repo). These are the
  `62 passed, 0 failed` figure below.
- **Everything that needs Flutter, Riverpod, Firebase or a device was NOT run.**
  Run `flutter pub get && flutter analyze && flutter test` before merging.

Sources used: the four sprint backlog PDFs (the spreadsheet link and the Figma
site both block automated access). Design reference = existing Flutter theme
(`lib/theme/app_theme.dart`, `lib/core/theme/app_colors.dart`).

## Assigned stories (from the sprint PDFs)

| Sprint | Story | Shreeya's part |
|---|---|---|
| 1 | US 1.1 Email/password registration, login, reset | Frontend, Validation |
| 1 | US 1.2 Google Sign-In | Frontend |
| 1 | US 1.3 Role selection at signup + session persistence | Frontend |
| 1 | US 1.4 Profile management | Frontend, Validation |
| 1 | US 1.5 Emergency contacts + info card (offline) | Frontend |
| 2 | US 2.1 Trek search + filters | Backend |
| 2 | US 2.2 Trek detail page | Database, Testing |
| 2 | US 2.3 Save / bookmark treks | Frontend, Testing |
| 2 | US 2.5 Day-by-day itinerary builder | Validation |
| 3 | US 3.1 Real-time GPS recording | Frontend, Validation |
| 3 | US 3.2 Background tracking | Frontend |
| 3 | US 3.3 Track history (GPX/route history) | Frontend |
| 3 | US 3.4 Pace / ETA predictor | Frontend, Validation |
| 3 | US 3.5 Off-route alert | Frontend |
| 4 | US 4.1 Offline map region download | Database |
| 4 | US 4.2 Offline map rendering | Testing |
| 4 | US 4.3 Key POIs on offline map | Backend |
| 4 | US 4.4 Live weather + 3-day forecast | Frontend, Validation |
| 4 | US 4.5 Weather trail-risk alert | Backend |

## What was added in this pass

### Sprint 3 – tracking UI (US 3.1 – 3.5)
The tracking backend (GPS stream, metrics, ETA, off-route, GPX, history repo,
`trackingNotifierProvider`) was already on the branch but had **no screens**.
Added, reusing those providers unchanged:

- `tracking/presentation/screens/tracking_screen.dart` – start / pause / resume /
  finish, live distance, elevation gain/loss, elapsed & moving time, speed,
  pace, ETA, off-route banner + haptic, permission/GPS error handling with
  shortcuts to system settings, background-tracking explanation.
- `.../track_history_screen.dart` – history list with loading, empty, error,
  pull-to-refresh and confirmed delete.
- `.../track_session_detail_screen.dart` – summary, route preview, copy GPX.
- `.../providers/tracking_ui_providers.dart` – turns Sprint 4 trail geometry
  into the polyline/elevation the ETA + off-route logic needs; history provider.
- `.../tracking_formatters.dart` – pure formatting/conversion helpers.
- `.../widgets/tracking_widgets.dart`, `tracker_entry_card.dart`.
- `main.dart` (+19/-4): Plan tab shows the tracker entry card; `AppShell`
  watches `trackingNotifierProvider` so an active recording is not disposed
  when the tracker screen closes (that provider is `autoDispose`).

### Sprint 1 – US 1.5 emergency info (did not exist)
`lib/features/emergency/` – model, validators, on-device JSON store
(`LocalEmergencyInfoRepository`, atomic write), Riverpod notifier, view screen
and edit screen. Entry: Profile > Account > "Emergency info & contacts".
Offline by design: it reads a local file, no network.

### Sprint 1 – US 1.3 role selection (did not exist)
`UserRole` (Trekker/Guide), `RoleSelector` form field, wired into the existing
`RegisterScreen`; `AuthService.registerWithEmail` gained an optional
`role` parameter (default `trekker`, so existing callers are unaffected) and
`AuthService.currentRole`. No existing auth behaviour was changed.

### Sprint 2 – US 2.3
Already committed on the branch as `5c1772c`. Not touched in this pass.

## Track-history persistence (US 3.3)

`LocalTrackingRepository` (`tracking/data/local_tracking_repository.dart`)
implements the existing `TrackingRepository` interface, one JSON file per
session under `<documents>/khojmarga_tracks/`, so recorded treks now **survive
an app restart**. Atomic write (temp file + rename), damaged files are skipped
instead of hiding the whole history, and session ids are restricted to
`[A-Za-z0-9_-]` so an id can never address a file outside that folder.
The only change to existing code is in `tracking_providers.dart`:
`trackingRepositoryProvider` now returns `LocalTrackingRepository`
(import + one line). `InMemoryTrackingRepository` is untouched and still
available.

## Tests

### A. Executed: 62 passed, 0 failed
Run on the Dart VM through a stand-in for `package:flutter_test` (these files
use no Flutter widgets, only `dart:io` and pure Dart).

| File | Result |
|---|---|
| `test/features/tracking/tracking_formatters_test.dart` | 13 passed |
| `test/features/tracking/local_tracking_repository_test.dart` (real files on disk) | 15 passed |
| `test/features/emergency/emergency_test.dart` (real files on disk) | 18 passed |
| `test/features/authentication/user_role_test.dart` | 5 passed |
| `test/features/sprint4_offline_safety/trail_risk_engine_test.dart` (existing) | 6 passed |
| `test/features/sprint4_offline_safety/offline_safety_validators_test.dart` (existing) | 5 passed |

Running them caught one real bug (999.6 m shown as "1000 m"), now fixed.

### B. Written but NOT executed: 58 widget tests
These need the Flutter SDK; **none has been run.** Their status is
"written, parse-checked, finder strings cross-checked against the source".

| File | Tests | Covers |
|---|---|---|
| `test/features/tracking/presentation/tracking_screen_test.dart` | 15 | US 3.1 idle/start/permission & GPS-off errors/live metrics/GPS error banner; US 3.2 background-tracking notice, pause/resume; US 3.4 ETA with and without a trek, trek with no route data; US 3.5 off-route banner appears once with one haptic and clears when back on trail; finish: cancel, save + open summary, nothing-to-save |
| `test/features/tracking/presentation/track_history_screens_test.dart` | 16 | US 3.3 loading/empty/error+retry, newest-first list and per-user filtering, delete (cancel / confirm / failure), open summary; session summary metrics, route preview, copy GPX (generated and stored); Plan-tab `TrackerEntryCard` idle/open/live/paused |
| `test/features/emergency/presentation/emergency_screens_test.dart` | 17 | US 1.5 empty/filled card, offline notice, "None recorded"/"Not set", copy number, storage error + retry; edit form pre-fill, per-field validation, duplicate numbers, 5-contact cap, remove contact, successful save + close, save failure keeps form and input |
| `test/features/authentication/role_selector_test.dart` | 10 | US 1.3 selector content, validation until chosen, select/change/initial/disabled; signup form shows picker, blocks submit without a role, registering as Guide sets `AuthService.currentRole` |
| `test/helpers/tracking_test_helpers.dart` | (support) | fake GPS service, controllable repository, platform-channel recorder, tall-screen helper |

Expected numbers in the tracking tests (222 m, +20 m, 2:00, 6.7 km/h, 9:00 /km,
off-trail ~982 m vs the 50 m limit) were computed by running the real domain
code on the Dart VM, not estimated.

### C. Not executed (need Flutter / Firebase)
Existing: `saved_treks_test`, `trek_filter_test`, `trek_model_test`,
`widget_test`, `profile_screen_test`, `offline_safety_dashboard_test`,
`validators_test`, `user_profile_test`.

## Needs verifying in a real Flutter environment

1. **Run `flutter pub get && flutter analyze && flutter test` first.** The 58
   widget tests have never executed; expect to fix some first-run details
   (timing of `pump`, finders). Please report failures rather than editing the
   expectations blindly: the numeric ones are derived from the real code.
2. Type-level correctness of all new screens/widgets is unverified (only
   syntax was checked). Likely places for a compile issue: family
   `overrideWith` in tests, `FakeLocationTrackingService` subclassing, and
   `DropdownButtonFormField(value:)`, which newer Flutter marks deprecated
   (warning only).
3. **Not covered by any test:** screen-reader semantics of `RoleSelector`
   (a test using `SemanticsFlag` was dropped because that API is being
   deprecated), real GPS fixes, the Android foreground-service notification,
   permission dialogs, and iOS background modes.
4. **`path_provider` on a device:** `LocalTrackingRepository` and the emergency
   store use `getApplicationDocumentsDirectory`; verified only against temp
   directories here.
5. **Performance:** history reads and parses every session file (including all
   GPS points) each time it loads, and JSON encoding runs on the UI isolate.
   Fine for tens of treks; consider an index file or `compute()` if history
   grows large.
6. **Privacy:** emergency info (medical details, phone numbers) and GPS
   routes are stored as plain JSON in app storage. Android's sandbox protects
   them from other apps, but they may be included in device backups; decide
   whether to exclude them (`android:allowBackup` / data-extraction rules) or
   encrypt them.
7. **Guest data:** until real auth exists everything is stored under the key
   `guest`. When real sign-in arrives these records will not move to the new
   user id automatically.

## Limitations and setup still required

- **Firebase is not configured** (no `firebase_options.dart` /
  `google-services.json`; `Firebase.initializeApp()` is still a TODO) and
  sign-in is simulated, so there is no real user id. Per-user data uses the
  guest key until real auth exists.
- **Track history is stored on the device only** (not synced to Firebase). It
  survives restarts but not an uninstall, and is not shared across devices.
  Cloud sync is the Sprint 3 backend/database stories (Baibhav / Bibhushan).
- **Role is held in memory** (`AuthService.currentRole`); storing it on the
  account and restoring the session are backend/database stories.
- **GPS cannot be tested without a device.** Permissions are already declared in
  `AndroidManifest.xml`; background behaviour relies on geolocator's
  foreground-service notification already configured in
  `LocationTrackingService`. iOS background modes are not configured.
- **GPX export is "copy to clipboard"**; no share plugin was added.
- Sprint 4 (teammate code) is partly simulated: the Mapbox download is a
  simulation (no Mapbox SDK in `pubspec.yaml`), and trails/POIs come from
  hard-coded defaults cached locally. Weather calls OpenWeatherMap only when
  `--dart-define=OPENWEATHER_API_KEY=...` is supplied, otherwise it returns
  sample data.
- No dependencies were added.
