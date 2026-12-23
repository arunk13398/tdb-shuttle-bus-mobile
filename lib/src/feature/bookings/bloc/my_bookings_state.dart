part of 'my_bookings_bloc.dart';

enum MyBookingsStatus {
  initial,
  loading,
  loaded,
  empty,
  error,
}

class MyBookingsState extends Equatable {
  const MyBookingsState({
    required this.status,
    required this.bookings,
    required this.nowUtc,
    this.phone,
    this.cancellingIds = const {},
    this.errorMessage,
    this.cancelErrorMessage,
    this.noticeMessage,
    this.hasSeatChange = false,
  });

  factory MyBookingsState.initial({required DateTime nowUtc}) {
    return MyBookingsState(
      status: MyBookingsStatus.initial,
      bookings: const [],
      nowUtc: nowUtc,
    );
  }

  final MyBookingsStatus status;
  final List<BookingDetails> bookings;
  final DateTime nowUtc;
  final String? phone;
  final Set<String> cancellingIds;
  final String? errorMessage;
  final String? cancelErrorMessage;
  final String? noticeMessage;

  /// True once at least one booking cancellation succeeded on the server so the
  /// trips screen knows to refresh seat availability on return.
  final bool hasSeatChange;

  MyBookingsState copyWith({
    MyBookingsStatus? status,
    List<BookingDetails>? bookings,
    DateTime? nowUtc,
    String? phone,
    Set<String>? cancellingIds,
    String? errorMessage,
    bool clearError = false,
    String? cancelErrorMessage,
    bool clearCancelError = false,
    String? noticeMessage,
    bool clearNotice = false,
    bool? hasSeatChange,
  }) {
    return MyBookingsState(
      status: status ?? this.status,
      bookings: bookings ?? this.bookings,
      nowUtc: nowUtc ?? this.nowUtc,
      phone: phone ?? this.phone,
      cancellingIds: cancellingIds ?? this.cancellingIds,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      cancelErrorMessage: clearCancelError
          ? null
          : (cancelErrorMessage ?? this.cancelErrorMessage),
      noticeMessage: clearNotice ? null : (noticeMessage ?? this.noticeMessage),
      hasSeatChange: hasSeatChange ?? this.hasSeatChange,
    );
  }

  @override
  List<Object?> get props => [
        status,
        bookings,
        nowUtc,
        phone,
        cancellingIds,
        errorMessage,
        cancelErrorMessage,
        noticeMessage,
        hasSeatChange,
      ];
}
