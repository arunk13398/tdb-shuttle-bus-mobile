# Shuttle Bus (`tdb-shuttle-bus-mobile`)

Flutter pilgrim shuttle-bus seat booking app.

## Features
- **P1: Trip List & Booking Form** — Route selector (`NLK-PMB`, `PMB-NLK`, `ERM-PMB`), 7-day IST date selector, departure time and seat availability cards, validated booking bottom sheet, and loading/empty/error states with Retry.
- **P2: Deep Links & State Restoration** — Persists selected route and IST date in `SharedPreferences`, handles `tdbshuttle://trips?route=...&date=...` deep links, guards against stale out-of-order responses, validates invalid routes/past dates with fallback notices, and restores the previous selection on system back.

## Deep Link Testing

Incoming URLs use `tdbshuttle://trips`, where `trips` is the URI **host** (redirected internally by `go_router` to `/trips?route=...&date=...`).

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

### Edge Cases to Test
- Invalid route (falls back to default route with a notice banner):
  ```bash
  xcrun simctl openurl booted "tdbshuttle://trips?route=INVALID&date=2026-12-27"
  ```
- Past date (falls back to today in IST with a notice banner):
  ```bash
  xcrun simctl openurl booted "tdbshuttle://trips?route=PMB-NLK&date=2020-01-01"
  ```

## Running Tests
```bash
flutter analyze lib/core lib/api lib/src/feature/trips lib/src/routing test/api test/feature/trips
flutter test test/api test/feature/trips
```
