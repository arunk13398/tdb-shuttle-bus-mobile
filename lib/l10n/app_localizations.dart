import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ml.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ml'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Shuttle Bus'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pilgrim Express • IST Schedule'**
  String get appSubtitle;

  /// No description provided for @selectRoute.
  ///
  /// In en, this message translates to:
  /// **'SELECT ROUTE'**
  String get selectRoute;

  /// No description provided for @travelDateIst.
  ///
  /// In en, this message translates to:
  /// **'TRAVEL DATE (IST)'**
  String get travelDateIst;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @departures.
  ///
  /// In en, this message translates to:
  /// **'DEPARTURES'**
  String get departures;

  /// No description provided for @tripsSummary.
  ///
  /// In en, this message translates to:
  /// **'{total} trips • {available} available'**
  String tripsSummary(int total, int available);

  /// No description provided for @loadingTrips.
  ///
  /// In en, this message translates to:
  /// **'Loading trips...'**
  String get loadingTrips;

  /// No description provided for @noTripsScheduled.
  ///
  /// In en, this message translates to:
  /// **'No trips scheduled for this date.'**
  String get noTripsScheduled;

  /// No description provided for @somethingWentWrongTrips.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while loading trips.'**
  String get somethingWentWrongTrips;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @book.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get book;

  /// No description provided for @full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get full;

  /// No description provided for @departed.
  ///
  /// In en, this message translates to:
  /// **'Departed'**
  String get departed;

  /// No description provided for @seatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat left} other{{count} seats left}}'**
  String seatsLeft(int count);

  /// No description provided for @seatsLeftAfterBooking.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 seats left after booking} =1{1 seat left after booking} other{{count} seats left after booking}}'**
  String seatsLeftAfterBooking(int count);

  /// No description provided for @seatsAvailableOf.
  ///
  /// In en, this message translates to:
  /// **'{remaining} of {capacity} seats available'**
  String seatsAvailableOf(int remaining, int capacity);

  /// No description provided for @istDepartureBooked.
  ///
  /// In en, this message translates to:
  /// **'IST Departure • {booked} booked'**
  String istDepartureBooked(int booked);

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick date'**
  String get pickDate;

  /// No description provided for @selectTravelDate.
  ///
  /// In en, this message translates to:
  /// **'Select Travel Date (IST)'**
  String get selectTravelDate;

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied: {link}'**
  String linkCopied(String link);

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My Bookings'**
  String get myBookings;

  /// No description provided for @myBookingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Lookup & manage reservations • IST'**
  String get myBookingsSubtitle;

  /// No description provided for @previousSelection.
  ///
  /// In en, this message translates to:
  /// **'Previous selection'**
  String get previousSelection;

  /// No description provided for @dismissMessage.
  ///
  /// In en, this message translates to:
  /// **'Dismiss message'**
  String get dismissMessage;

  /// No description provided for @switchLanguageLabel.
  ///
  /// In en, this message translates to:
  /// **'Switch language to Malayalam'**
  String get switchLanguageLabel;

  /// No description provided for @languageButtonText.
  ///
  /// In en, this message translates to:
  /// **'മ'**
  String get languageButtonText;

  /// No description provided for @bookShuttleSeats.
  ///
  /// In en, this message translates to:
  /// **'Book Shuttle Seats'**
  String get bookShuttleSeats;

  /// No description provided for @enterPilgrimDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter pilgrim details to reserve seats'**
  String get enterPilgrimDetails;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter pilgrim name'**
  String get fullNameHint;

  /// No description provided for @fullNameError.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 2 characters.'**
  String get fullNameError;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @mobileNumberHint.
  ///
  /// In en, this message translates to:
  /// **'10-digit number starting with 6-9'**
  String get mobileNumberHint;

  /// No description provided for @mobileNumberError.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number starting with 6-9.'**
  String get mobileNumberError;

  /// No description provided for @seats.
  ///
  /// In en, this message translates to:
  /// **'Seats'**
  String get seats;

  /// No description provided for @maxSeatsForTrip.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Max 1 seat for this trip} other{Max {count} seats for this trip}}'**
  String maxSeatsForTrip(int count);

  /// No description provided for @decreaseSeats.
  ///
  /// In en, this message translates to:
  /// **'Decrease seats'**
  String get decreaseSeats;

  /// No description provided for @increaseSeats.
  ///
  /// In en, this message translates to:
  /// **'Increase seats'**
  String get increaseSeats;

  /// No description provided for @selectedSeatsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat selected} other{{count} seats selected}}'**
  String selectedSeatsCount(int count);

  /// No description provided for @confirmBooking.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Confirm Booking (1 seat)} other{Confirm Booking ({count} seats)}}'**
  String confirmBooking(int count);

  /// No description provided for @bookingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'{seats, plural, =1{Booking {id} confirmed for 1 seat.} other{Booking {id} confirmed for {seats} seats.}}'**
  String bookingConfirmed(String id, int seats);

  /// No description provided for @bookingFailedAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Booking failed: {message}'**
  String bookingFailedAnnouncement(String message);

  /// No description provided for @refreshTrips.
  ///
  /// In en, this message translates to:
  /// **'Refresh trips'**
  String get refreshTrips;

  /// No description provided for @editedAfterFailureNote.
  ///
  /// In en, this message translates to:
  /// **'Details updated — submitting will check if your previous attempt went through first.'**
  String get editedAfterFailureNote;

  /// No description provided for @find.
  ///
  /// In en, this message translates to:
  /// **'Find'**
  String get find;

  /// No description provided for @enterPhonePrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number to view bookings.'**
  String get enterPhonePrompt;

  /// No description provided for @loadingBookings.
  ///
  /// In en, this message translates to:
  /// **'Loading bookings...'**
  String get loadingBookings;

  /// No description provided for @noBookingsFound.
  ///
  /// In en, this message translates to:
  /// **'No bookings found for this phone number.'**
  String get noBookingsFound;

  /// No description provided for @unableToLoadBookings.
  ///
  /// In en, this message translates to:
  /// **'Unable to load bookings.'**
  String get unableToLoadBookings;

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmed;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel Booking'**
  String get cancelBooking;

  /// No description provided for @keepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep Booking'**
  String get keepBooking;

  /// No description provided for @cancelBookingTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel Booking?'**
  String get cancelBookingTitle;

  /// No description provided for @cancelBookingConfirm.
  ///
  /// In en, this message translates to:
  /// **'{seats, plural, =1{Cancel booking {id} for {route} on {date} at {time} IST (1 seat)?} other{Cancel booking {id} for {route} on {date} at {time} IST ({seats} seats)?}}'**
  String cancelBookingConfirm(
    String id,
    String route,
    String date,
    String time,
    int seats,
  );

  /// No description provided for @bookingHasBeenCancelled.
  ///
  /// In en, this message translates to:
  /// **'This booking has been cancelled.'**
  String get bookingHasBeenCancelled;

  /// No description provided for @departedCancelReason.
  ///
  /// In en, this message translates to:
  /// **'Trip has already departed and can no longer be cancelled.'**
  String get departedCancelReason;

  /// No description provided for @seatCountBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat} other{{count} seats}}'**
  String seatCountBadge(int count);

  /// No description provided for @placeNilakkal.
  ///
  /// In en, this message translates to:
  /// **'Nilakkal'**
  String get placeNilakkal;

  /// No description provided for @placePamba.
  ///
  /// In en, this message translates to:
  /// **'Pamba'**
  String get placePamba;

  /// No description provided for @placeErumeli.
  ///
  /// In en, this message translates to:
  /// **'Erumeli'**
  String get placeErumeli;

  /// No description provided for @istSuffix.
  ///
  /// In en, this message translates to:
  /// **'IST'**
  String get istSuffix;

  /// No description provided for @tripBookableSemantics.
  ///
  /// In en, this message translates to:
  /// **'{time} IST, {remaining} of {capacity} seats available, tap to book'**
  String tripBookableSemantics(String time, int remaining, int capacity);

  /// No description provided for @tripFullSemantics.
  ///
  /// In en, this message translates to:
  /// **'{time} IST, full, cannot be booked'**
  String tripFullSemantics(String time);

  /// No description provided for @tripDepartedSemantics.
  ///
  /// In en, this message translates to:
  /// **'{time} IST, departed, cannot be booked'**
  String tripDepartedSemantics(String time);

  /// No description provided for @splashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Pilgrim Express • IST'**
  String get splashSubtitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ml'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ml':
      return AppLocalizationsMl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
