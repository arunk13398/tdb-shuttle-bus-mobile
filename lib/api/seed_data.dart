import '../core/ist.dart';
import 'models.dart';

/// Standard capacity for every seeded shuttle trip.
const int seedTripCapacity = 40;

/// Number of IST calendar days seeded starting from today.
const int seedDaysCount = 7;

/// Fixed seeded shuttle routes.
const List<ShuttleRoute> seedRoutes = [
  ShuttleRoute(id: 'NLK-PMB', origin: 'Nilakkal', destination: 'Pamba'),
  ShuttleRoute(id: 'PMB-NLK', origin: 'Pamba', destination: 'Nilakkal'),
  ShuttleRoute(id: 'ERM-PMB', origin: 'Erumeli', destination: 'Pamba'),
];

class _TripSlot {
  const _TripSlot({
    required this.hour,
    required this.minute,
    required this.remainingSeats,
  });

  final int hour;
  final int minute;
  final int remainingSeats;

  String get code =>
      '${hour.toString().padLeft(2, '0')}${minute.toString().padLeft(2, '0')}';
}

/// Daily IST departure slots for every route.
///
/// The `00:00` IST slot guarantees today always has a departed trip even when
/// the app starts just after midnight IST, while keeping trip IDs stable for
/// the same route, IST date, and slot.
const List<_TripSlot> _dailySlots = [
  _TripSlot(hour: 0, minute: 0, remainingSeats: 18),
  _TripSlot(hour: 6, minute: 0, remainingSeats: 25),
  _TripSlot(hour: 9, minute: 0, remainingSeats: 0),
  _TripSlot(hour: 12, minute: 0, remainingSeats: 10),
  _TripSlot(hour: 15, minute: 0, remainingSeats: 40),
  _TripSlot(hour: 18, minute: 0, remainingSeats: 32),
  _TripSlot(hour: 21, minute: 0, remainingSeats: 10),
];

/// Builds a deterministic trip ID for a given [routeId], IST calendar
/// [istDate], and slot `HHmm` code.
String buildTripId(String routeId, DateTime istDate, String slotCode) {
  return '${routeId}_${formatIstDateKey(istDate)}_$slotCode';
}

/// Generates [seedDaysCount] IST days of trips for every route in [seedRoutes]
/// starting from the IST calendar date of [nowUtc].
List<Trip> generateSeedTrips(DateTime nowUtc) {
  final todayIst = istCalendarDate(nowUtc);
  final trips = <Trip>[];

  for (var dayOffset = 0; dayOffset < seedDaysCount; dayOffset++) {
    final dateIst = DateTime.utc(
      todayIst.year,
      todayIst.month,
      todayIst.day + dayOffset,
    );

    for (final route in seedRoutes) {
      for (final slot in _dailySlots) {
        final departureUtc = istToUtc(
          DateTime.utc(
            dateIst.year,
            dateIst.month,
            dateIst.day,
            slot.hour,
            slot.minute,
          ),
        );

        trips.add(
          Trip(
            id: buildTripId(route.id, dateIst, slot.code),
            routeId: route.id,
            departureUtc: departureUtc,
            capacity: seedTripCapacity,
            remainingSeats: slot.remainingSeats,
          ),
        );
      }
    }
  }

  return trips;
}
