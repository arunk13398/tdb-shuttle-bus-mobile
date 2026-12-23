// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'ഷട്ടിൽ ബസ്';

  @override
  String get appSubtitle => 'തീർഥാടക എക്സ്പ്രസ് • IST സമയക്രമം';

  @override
  String get selectRoute => 'റൂട്ട് തിരഞ്ഞെടുക്കുക';

  @override
  String get travelDateIst => 'യാത്രാ തീയതി (IST)';

  @override
  String get today => 'ഇന്ന്';

  @override
  String get departures => 'പുറപ്പെടലുകൾ';

  @override
  String tripsSummary(int total, int available) {
    return '$total സർവീസുകൾ • $available ലഭ്യം';
  }

  @override
  String get loadingTrips => 'സർവീസുകൾ ലോഡ് ചെയ്യുന്നു...';

  @override
  String get noTripsScheduled => 'ഈ തീയതിയിൽ സർവീസുകൾ ഇല്ല.';

  @override
  String get somethingWentWrongTrips =>
      'സർവീസുകൾ ലോഡ് ചെയ്യുന്നതിൽ പിശക് സംഭവിച്ചു.';

  @override
  String get retry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get book => 'ബുക്ക് ചെയ്യുക';

  @override
  String get full => 'നിറഞ്ഞു';

  @override
  String get departed => 'പുറപ്പെട്ടു';

  @override
  String seatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count സീറ്റുകൾ ബാക്കി',
      one: '1 സീറ്റ് ബാക്കി',
    );
    return '$_temp0';
  }

  @override
  String seatsLeftAfterBooking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ബുക്കിംഗിനു ശേഷം $count സീറ്റുകൾ ബാക്കി',
      one: 'ബുക്കിംഗിനു ശേഷം 1 സീറ്റ് ബാക്കി',
      zero: 'ബുക്കിംഗിനു ശേഷം 0 സീറ്റ് ബാക്കി',
    );
    return '$_temp0';
  }

  @override
  String seatsAvailableOf(int remaining, int capacity) {
    return '$capacity സീറ്റുകളിൽ $remaining ലഭ്യം';
  }

  @override
  String istDepartureBooked(int booked) {
    return 'IST പുറപ്പെടൽ • $booked ബുക്ക് ചെയ്തു';
  }

  @override
  String get pickDate => 'തീയതി തിരഞ്ഞെടുക്കുക';

  @override
  String get selectTravelDate => 'യാത്രാ തീയതി തിരഞ്ഞെടുക്കുക (IST)';

  @override
  String get copyLink => 'ലിങ്ക് പകർത്തുക';

  @override
  String linkCopied(String link) {
    return 'ലിങ്ക് പകർത്തി: $link';
  }

  @override
  String get myBookings => 'എന്റെ ബുക്കിംഗുകൾ';

  @override
  String get myBookingsSubtitle => 'ബുക്കിംഗുകൾ കാണുക • നിയന്ത്രിക്കുക • IST';

  @override
  String get previousSelection => 'മുമ്പത്തെ തിരഞ്ഞെടുപ്പ്';

  @override
  String get dismissMessage => 'സന്ദേശം അടയ്ക്കുക';

  @override
  String get switchLanguageLabel => 'ഭാഷ ഇംഗ്ലീഷിലേക്ക് മാറ്റുക';

  @override
  String get languageButtonText => 'EN';

  @override
  String get bookShuttleSeats => 'ഷട്ടിൽ സീറ്റുകൾ ബുക്ക് ചെയ്യുക';

  @override
  String get enterPilgrimDetails => 'സീറ്റ് ബുക്ക് ചെയ്യാൻ വിവരങ്ങൾ നൽകുക';

  @override
  String get fullName => 'പൂർണ്ണ നാമം';

  @override
  String get fullNameHint => 'തീർഥാടകന്റെ പേര് നൽകുക';

  @override
  String get fullNameError => 'കുറഞ്ഞത് 2 അക്ഷരങ്ങൾ നൽകുക.';

  @override
  String get mobileNumber => 'മൊബൈൽ നമ്പർ';

  @override
  String get mobileNumberHint => '6-9ൽ തുടങ്ങുന്ന 10 അക്ക നമ്പർ';

  @override
  String get mobileNumberError =>
      '6-9ൽ തുടങ്ങുന്ന സാധുവായ 10 അക്ക മൊബൈൽ നമ്പർ നൽകുക.';

  @override
  String get seats => 'സീറ്റുകൾ';

  @override
  String maxSeatsForTrip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ഈ സർവീസിൽ പരമാവധി $count സീറ്റുകൾ',
      one: 'ഈ സർവീസിൽ പരമാവധി 1 സീറ്റ്',
    );
    return '$_temp0';
  }

  @override
  String get decreaseSeats => 'സീറ്റ് കുറയ്ക്കുക';

  @override
  String get increaseSeats => 'സീറ്റ് കൂട്ടുക';

  @override
  String selectedSeatsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count സീറ്റുകൾ തിരഞ്ഞെടുത്തു',
      one: '1 സീറ്റ് തിരഞ്ഞെടുത്തു',
    );
    return '$_temp0';
  }

  @override
  String confirmBooking(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ബുക്കിംഗ് ഉറപ്പാക്കുക ($count സീറ്റുകൾ)',
      one: 'ബുക്കിംഗ് ഉറപ്പാക്കുക (1 സീറ്റ്)',
    );
    return '$_temp0';
  }

  @override
  String bookingConfirmed(String id, int seats) {
    String _temp0 = intl.Intl.pluralLogic(
      seats,
      locale: localeName,
      other: '$id എന്ന ബുക്കിംഗ് $seats സീറ്റുകൾക്കായി ഉറപ്പാക്കി.',
      one: '$id എന്ന ബുക്കിംഗ് 1 സീറ്റിനായി ഉറപ്പാക്കി.',
    );
    return '$_temp0';
  }

  @override
  String bookingFailedAnnouncement(String message) {
    return 'ബുക്കിംഗ് പരാജയപ്പെട്ടു: $message';
  }

  @override
  String get refreshTrips => 'സർവീസുകൾ പുതുക്കുക';

  @override
  String get editedAfterFailureNote =>
      'വിവരങ്ങൾ മാറ്റി — വീണ്ടും സമർപ്പിക്കുമ്പോൾ മുമ്പത്തെ ശ്രമം പരിശോധിക്കും.';

  @override
  String get find => 'കണ്ടെത്തുക';

  @override
  String get enterPhonePrompt => 'ബുക്കിംഗുകൾ കാണാൻ മൊബൈൽ നമ്പർ നൽകുക.';

  @override
  String get loadingBookings => 'ബുക്കിംഗുകൾ ലോഡ് ചെയ്യുന്നു...';

  @override
  String get noBookingsFound => 'ഈ ഫോൺ നമ്പറിൽ ബുക്കിംഗുകൾ ഇല്ല.';

  @override
  String get unableToLoadBookings => 'ബുക്കിംഗുകൾ ലോഡ് ചെയ്യാനായില്ല.';

  @override
  String get confirmed => 'ഉറപ്പാക്കി';

  @override
  String get cancelled => 'റദ്ദാക്കി';

  @override
  String get cancelBooking => 'ബുക്കിംഗ് റദ്ദാക്കുക';

  @override
  String get keepBooking => 'ബുക്കിംഗ് നിലനിർത്തുക';

  @override
  String get cancelBookingTitle => 'ബുക്കിംഗ് റദ്ദാക്കണോ?';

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
          '$date $time IST-ന് $route സർവീസിലെ $id ($seats സീറ്റുകൾ) റദ്ദാക്കണോ?',
      one: '$date $time IST-ന് $route സർവീസിലെ $id (1 സീറ്റ്) റദ്ദാക്കണോ?',
    );
    return '$_temp0';
  }

  @override
  String get bookingHasBeenCancelled => 'ഈ ബുക്കിംഗ് റദ്ദാക്കിയിരിക്കുന്നു.';

  @override
  String get departedCancelReason =>
      'സർവീസ് പുറപ്പെട്ടു കഴിഞ്ഞു; ഇനി റദ്ദാക്കാനാവില്ല.';

  @override
  String seatCountBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count സീറ്റുകൾ',
      one: '1 സീറ്റ്',
    );
    return '$_temp0';
  }

  @override
  String get placeNilakkal => 'നിലയ്ക്കൽ';

  @override
  String get placePamba => 'പമ്പ';

  @override
  String get placeErumeli => 'എരുമേലി';

  @override
  String get istSuffix => 'IST';

  @override
  String tripBookableSemantics(String time, int remaining, int capacity) {
    return '$time IST, $capacity സീറ്റുകളിൽ $remaining ലഭ്യം, ബുക്ക് ചെയ്യാൻ ടാപ്പ് ചെയ്യുക';
  }

  @override
  String tripFullSemantics(String time) {
    return '$time IST, സീറ്റുകൾ നിറഞ്ഞു, ബുക്ക് ചെയ്യാനാവില്ല';
  }

  @override
  String tripDepartedSemantics(String time) {
    return '$time IST, സർവീസ് പുറപ്പെട്ടു, ബുക്ക് ചെയ്യാനാവില്ല';
  }

  @override
  String get splashSubtitle => 'തീർഥാടക എക്സ്പ്രസ് • IST';
}
