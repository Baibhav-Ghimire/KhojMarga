# KhojMarga

KhojMarga is a cross-platform Flutter trek-discovery and trail-safety app for Android, iOS, Web, Windows, Linux, and macOS.

## Current State

- The active app shell is still the legacy five-tab `StatefulWidget` implementation in `lib/main.dart`.
- Available tabs are Discover, Offline Safety & Maps, Saved, Plan, and Profile.
- Trek discovery and saved/plan state currently use mock Nepal trek data and in-memory app state.
- Riverpod is used by ProviderScope and the implemented feature modules.
- GoRouter is implemented in `lib/core/router/app_router.dart`, but it is not yet the active navigator used by `lib/main.dart`.
- Firebase dependencies, security rules, and Firestore-backed providers exist, but Firebase has not been initialized in the active app entry point.

## Implemented Features

### Profile

- Firebase-backed profile repository, authentication state, profile photo service, and profile presentation.
- Profile domain model and repository/provider tests.
- Profile and edit-profile screens remain partly connected through direct `Navigator.push` calls.

### Tracking Backend

- `TrackPoint`, `TrackSession`, GPX serialization/parsing, distance/elevation metrics, Naismith pace and ETA prediction, and polyline off-route detection.
- Geolocator-based location tracking with fine/coarse location permissions and Android foreground-location permissions.
- Riverpod tracking notifier for start, pause, resume, stop, metrics, ETA, off-route status, and completed session saving.
- The default repository is in-memory; it is not yet persistent Firestore storage.
- The tracking screen is accessible from the Plan tab through TrackerEntryCard, which opens TrackingScreen. The complete tracking workflow still requires Flutter widget-test and real-device verification.

### Sprint 4 Offline Safety

- Offline regions, safety POIs, trail geometry, cached weather, live weather, and AI-style trail-risk evaluation.
- OpenWeatherMap integration reads `OPENWEATHER_API_KEY` through Dart compile-time environment configuration.
- Mapbox download configuration reads `MAPBOX_ACCESS_TOKEN` through Dart compile-time environment configuration.
- Region downloads are currently simulated progressive tile packages; Mapbox SDK offline storage is not yet fully integrated.
- Weather has local JSON caching and the dashboard falls back to cached data when the API is unavailable.
- The offline-safety dashboard is mounted in the active app shell.

## Project Structure

- `lib/main.dart` — active MaterialApp and five-tab legacy shell.
- `lib/core/` — constants, router, theme, validators, errors, and shared widgets.
- `lib/features/profile/` — profile domain, data/repository, Riverpod providers, and presentation.
- `lib/features/tracking/` — GPS/GPX/metrics/ETA/off-route backend and providers.
- `lib/features/sprint4_offline_safety/` — weather, offline map regions, POIs, cache, and trail-risk feature.
- `lib/screens/`, `lib/models/`, `lib/data/mock_nepal.dart` — legacy read-only UI and mock data being migrated.
- `firestore.rules` / `storage.rules` — Firestore and avatar/image access rules.
- `tools/seed/` — Node.js Firestore trek seeder.
- `test/` — unit, widget, profile, trek, validator, tracking-domain, and offline-safety tests.

## Setup

```powershell
flutter pub get
flutter run
```

The app can be run on a supported connected device or desktop/web target. Sprint 4 API configuration is optional for development because the code supplies development fallback values and cached/sample behavior, but production builds should provide real keys:

```powershell
flutter run --dart-define=OPENWEATHER_API_KEY=your_key --dart-define=MAPBOX_ACCESS_TOKEN=your_token
```

Android includes location and foreground-location permissions. iOS and macOS location usage descriptions must remain present and accurate in platform configuration.

## Verification

Verification is still pending on the integrated project. Run the following commands in a Flutter-enabled environment:

```powershell
flutter analyze
flutter test
```

## Remaining Work

1. Initialize Firebase and ProviderScope/GoRouter in `lib/main.dart`.
2. Replace the legacy tab shell and mock trek state with Firestore-backed trek features.
3. Implement persistent tracking-session storage and complete Flutter widget-test and real-device verification.
4. Replace simulated Mapbox region downloads with real Mapbox SDK offline-region management.
5. Replace demo API fallbacks with required production configuration and secret handling.
6. Replace remaining direct `Navigator.push` usage with GoRouter.
7. Remove legacy models, screens, and mock data after migration and test coverage are complete.
