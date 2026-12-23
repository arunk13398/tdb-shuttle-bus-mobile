# TDB Pilgrim Shuttle Booking (`tdb-shuttle-bus-mobile`)

Flutter pilgrim shuttle-bus seat booking app built with Clean Architecture + BLoC (`flutter_bloc`), `go_router`, `dartz`, `shared_preferences`, `flutter_localizations`, `intl`, and `shimmer`.

## Features & Branches

| Problem | Branch | Summary |
| :--- | :--- | :--- |
| **Mock API** | `feature/p1-trip-list` | Typed in-memory `ShuttleApi` / `MockShuttleApi` in `lib/api/` with 200–1500 ms delay, configurable `failureRate` (default `0.2`), `postSaveFailureRate`, injected `Random`/clock/delays, 3 routes (`NLK-PMB`, `PMB-NLK`, `ERM-PMB`) × 7 IST days, full & departed trips seeded relative to clock. |
| **P1: Trip List & Booking Form** | `feature/p1-trip-list` | Route & 7-day IST date selector, color-coded seat availability (`blue` > 50%, `amber` 11–50%, `red` ≤ 10% / full / departed), validated booking form (`CustomTextFormField`), shimmer loaders, empty/error states with Retry. |
| **P2: Deep Links & State Restoration** | `feature/p2-deep-links` | `SharedPreferences` route/date persistence, `tdbshuttle://trips?route=...&date=...` deep links via `ShuttleRouteInformationParser`, invalid route / past date fallback notice, system back restores previous selection, request-sequence guard drops stale responses. |
| **P3: Safe Submit** | `feature/p3-safe-submit` | Synchronous in-flight guard + disabled button, client `requestId` idempotency key reused on retry, `MockShuttleApi` caches `requestId → Booking` and simulates lost post-save responses (`postSaveFailureRate`), form preserves typed values on failure, edit-after-failure checks existing booking before rotating `requestId`. |
| **P4: My Bookings & Cancellation** | `feature/p4-my-bookings` | Phone number lookup via `BookingsRepo` / `IBookings`, confirmation dialog, optimistic immediate `Cancelled` update with rollback & error banner on failure, server reconciliation after lost cancel response, departed bookings block cancellation with visible reason, strict UTC → IST (`+05:30`) formatting with no `toLocal()`. |
| **P5: Accessibility & Malayalam** | `feature/p5-a11y-malayalam` | `flutter_localizations` + `app_en.arb` / `app_ml.arb` + `intl` localized IST dates/times, persistent `LocaleBloc` (`en` / `ml` toggle in AppBar), ≥ 48 dp touch targets, semantic labels on controls & fields, `liveRegion` + `SemanticsService.sendAnnouncement`, post-booking focus moved to success banner, scrollable/wrapping layouts tested at `TextScaler.linear(2.5)`. |

### Repository Layer (`CleanArchitectureBloc` pattern)
- `lib/src/feature/trips/repo/trips_repo.dart` & `i_trips.dart` (`TripsRepo` / `ITrips` returning `Future<Either<ApiFailure, T>>`)
- `lib/src/feature/bookings/repo/bookings_repo.dart` & `i_bookings.dart` (`BookingsRepo` / `IBookings` returning `Future<Either<ApiFailure, T>>`)

## Running the App
```bash
flutter pub get
flutter gen-l10n
flutter run
```
> Note: `MainBlocProvider` initializes `MockShuttleApi(failureRate: 0)` for smooth manual runs. Tests inject deterministic clocks, delays, and failure rates (including `failureRate: 1` and `postSaveFailureRate: 1`).

## Key Assumptions
- **Name**: 2+ characters after trimming.
- **Phone**: 10-digit Indian mobile starting with `6–9`.
- **Seats**: `1` up to `remainingSeats` (the optional 6-seat cap was intentionally removed so pilgrims/groups can book any available count up to the remaining capacity).
- **Date window**: Today to today + 6 in IST (`UTC+05:30`).
- **Time zone**: All timestamps are stored in UTC and converted strictly via `lib/core/ist.dart` (never `toLocal()`).
- **Deep link**: Overrides the saved selection; invalid routes or past dates show a notice banner and fall back to valid defaults.
- **Idempotency**: `createBooking` stores `requestId → Booking` in memory; repeating the same `requestId` returns the original booking without deducting seats again.

## Deep Link Testing

Incoming URLs use `tdbshuttle://trips`, where `trips` is the URI **host** (redirected internally via `ShuttleRouteInformationParser` to `/trips?route=...&date=...`).

### Android (`adb`)
```bash
adb shell am start -a android.intent.action.VIEW \
  -d "'tdbshuttle://trips?route=NLK-PMB&date=2026-12-27'"
```
The inner single quotes prevent the Android device shell from splitting the URL at `&`.

### iOS Simulator (`xcrun simctl`)
```bash
xcrun simctl openurl booted "tdbshuttle://trips?route=NLK-PMB&date=2026-12-27"
```

### Edge Cases
```bash
# Invalid route (falls back to default route with notice banner)
xcrun simctl openurl booted "tdbshuttle://trips?route=INVALID&date=2026-12-27"

# Past date (falls back to today IST with notice banner)
xcrun simctl openurl booted "tdbshuttle://trips?route=PMB-NLK&date=2020-01-01"
```

## Accessibility Walkthrough (TalkBack / VoiceOver)
1. Launch app → Splash announces app title and subtitle, then opens Trips.
2. Header actions (`48×48 dp`, tooltips + semantic labels): Switch language (`മ`/`EN`), Copy link, My Bookings, Pick date.
3. Select a route chip and IST date chip (`48 dp` minimum height, selected state announced).
4. Trip cards announce departure time in IST, availability status, and whether bookable / full / departed.
5. Tap a bookable trip → Booking sheet opens; **Full Name**, **Mobile Number**, **Decrease seats**, **Increase seats**, and **Confirm Booking** all expose semantic labels and live seat count updates.
6. Confirm booking → Success banner appears as a `liveRegion`, automatically receives focus, and announces the booking ID and seat count.

## Running Verification
```bash
# All tests (57 tests across API, P1, P2, P3, P4, P5, Splash, and DI)
flutter test

# Analyzer on active project code
flutter analyze lib/api lib/core lib/main.dart lib/main_bloc_provider.dart lib/src/app.dart lib/src/core/localization lib/src/feature lib/src/routing lib/src/theme/theme.dart lib/src/widgets/shimmer/shuttle_shimmers.dart test
```

## Pull Requests
- P1: `https://github.com/arunk13398/tdb-shuttle-bus-mobile/pull/<p1>` *(link PR after opening)*
- P2: `https://github.com/arunk13398/tdb-shuttle-bus-mobile/pull/<p2>` *(link PR after opening)*
- P3: `https://github.com/arunk13398/tdb-shuttle-bus-mobile/pull/<p3>` *(link PR after opening)*
- P4: `https://github.com/arunk13398/tdb-shuttle-bus-mobile/pull/<p4>` *(link PR after opening)*
- P5: `https://github.com/arunk13398/tdb-shuttle-bus-mobile/pull/<p5>` *(link PR after opening)*
