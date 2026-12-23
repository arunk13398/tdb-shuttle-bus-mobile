// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Shuttle Bus';

  @override
  String get appSubtitle => 'Pilgrim Express • IST Schedule';

  @override
  String get selectRoute => 'SELECT ROUTE';

  @override
  String get travelDateIst => 'TRAVEL DATE (IST)';

  @override
  String get today => 'Today';

  @override
  String get departures => 'DEPARTURES';

  @override
  String tripsSummary(int total, int available) {
    return '$total trips • $available available';
  }

  @override
  String get loadingTrips => 'Loading trips...';

  @override
  String get noTripsScheduled => 'No trips scheduled for this date.';

  @override
  String get somethingWentWrongTrips =>
      'Something went wrong while loading trips.';

  @override
  String get retry => 'Retry';

  @override
  String get book => 'Book';

  @override
  String get full => 'Full';

  @override
  String get departed => 'Departed';

  @override
  String seatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats left',
      one: '1 seat left',
    );
    return '$_temp0';
  }

  @override
  String seatsLeftAfterBooking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats left after booking',
      one: '1 seat left after booking',
      zero: '0 seats left after booking',
    );
    return '$_temp0';
  }

  @override
  String seatsAvailableOf(int remaining, int capacity) {
    return '$remaining of $capacity seats available';
  }

  @override
  String istDepartureBooked(int booked) {
    return 'IST Departure • $booked booked';
  }

  @override
  String get pickDate => 'Pick date';

  @override
  String get selectTravelDate => 'Select Travel Date (IST)';

  @override
  String get copyLink => 'Copy link';

  @override
  String linkCopied(String link) {
    return 'Link copied: $link';
  }

  @override
  String get myBookings => 'My Bookings';

  @override
  String get myBookingsSubtitle => 'Lookup & manage reservations • IST';

  @override
  String get previousSelection => 'Previous selection';

  @override
  String get dismissMessage => 'Dismiss message';

  @override
  String get switchLanguageLabel => 'Switch language to Malayalam';

  @override
  String get languageButtonText => 'മ';

  @override
  String get bookShuttleSeats => 'Book Shuttle Seats';

  @override
  String get enterPilgrimDetails => 'Enter pilgrim details to reserve seats';

  @override
  String get fullName => 'Full Name';

  @override
  String get fullNameHint => 'Enter pilgrim name';

  @override
  String get fullNameError => 'Enter at least 2 characters.';

  @override
  String get mobileNumber => 'Mobile Number';

  @override
  String get mobileNumberHint => '10-digit number starting with 6-9';

  @override
  String get mobileNumberError =>
      'Enter a valid 10-digit mobile number starting with 6-9.';

  @override
  String get seats => 'Seats';

  @override
  String maxSeatsForTrip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Max $count seats for this trip',
      one: 'Max 1 seat for this trip',
    );
    return '$_temp0';
  }

  @override
  String get decreaseSeats => 'Decrease seats';

  @override
  String get increaseSeats => 'Increase seats';

  @override
  String selectedSeatsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats selected',
      one: '1 seat selected',
    );
    return '$_temp0';
  }

  @override
  String confirmBooking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Confirm Booking ($count seats)',
      one: 'Confirm Booking (1 seat)',
    );
    return '$_temp0';
  }

  @override
  String bookingConfirmed(String id, int seats) {
    String _temp0 = intl.Intl.pluralLogic(
      seats,
      locale: localeName,
      other: 'Booking $id confirmed for $seats seats.',
      one: 'Booking $id confirmed for 1 seat.',
    );
    return '$_temp0';
  }

  @override
  String bookingFailedAnnouncement(String message) {
    return 'Booking failed: $message';
  }

  @override
  String get refreshTrips => 'Refresh trips';

  @override
  String get editedAfterFailureNote =>
      'Details updated — submitting will check if your previous attempt went through first.';

  @override
  String get find => 'Find';

  @override
  String get enterPhonePrompt => 'Enter your mobile number to view bookings.';

  @override
  String get loadingBookings => 'Loading bookings...';

  @override
  String get noBookingsFound => 'No bookings found for this phone number.';

  @override
  String get unableToLoadBookings => 'Unable to load bookings.';

  @override
  String get confirmed => 'Confirmed';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get cancelBooking => 'Cancel Booking';

  @override
  String get keepBooking => 'Keep Booking';

  @override
  String get cancelBookingTitle => 'Cancel Booking?';

  @override
  String cancelBookingConfirm(
    String id,
    String route,
    String date,
    String time,
    int seats,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      seats,
      locale: localeName,
      other:
          'Cancel booking $id for $route on $date at $time IST ($seats seats)?',
      one: 'Cancel booking $id for $route on $date at $time IST (1 seat)?',
    );
    return '$_temp0';
  }

  @override
  String get bookingHasBeenCancelled => 'This booking has been cancelled.';

  @override
  String get departedCancelReason =>
      'Trip has already departed and can no longer be cancelled.';

  @override
  String seatCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats',
      one: '1 seat',
    );
    return '$_temp0';
  }

  @override
  String get placeNilakkal => 'Nilakkal';

  @override
  String get placePamba => 'Pamba';

  @override
  String get placeErumeli => 'Erumeli';

  @override
  String get istSuffix => 'IST';

  @override
  String tripBookableSemantics(String time, int remaining, int capacity) {
    return '$time IST, $remaining of $capacity seats available, tap to book';
  }

  @override
  String tripFullSemantics(String time) {
    return '$time IST, full, cannot be booked';
  }

  @override
  String tripDepartedSemantics(String time) {
    return '$time IST, departed, cannot be booked';
  }

  @override
  String get splashSubtitle => 'Pilgrim Express • IST';
}
