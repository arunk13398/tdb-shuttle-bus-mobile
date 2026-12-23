import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shuttle_bus/api/mock_shuttle_api.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';
import 'package:shuttle_bus/src/core/localization/locale_bloc.dart';
import 'package:shuttle_bus/src/feature/bookings/repo/bookings_repo.dart';
import 'package:shuttle_bus/src/feature/bookings/repo/i_bookings.dart';
import 'package:shuttle_bus/src/feature/trips/bloc/trip_list_bloc.dart';
import 'package:shuttle_bus/src/feature/trips/repo/i_trips.dart';
import 'package:shuttle_bus/src/feature/trips/repo/trips_repo.dart';

class MainBlocProvider extends StatelessWidget {
  final Widget child;

  const MainBlocProvider({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ShuttleApi>(
          create: (_) => MockShuttleApi(failureRate: 0),
        ),
        RepositoryProvider<TripsRepo>(
          create: (context) => ITrips(context.read<ShuttleApi>()),
        ),
        RepositoryProvider<BookingsRepo>(
          create: (context) => IBookings(context.read<ShuttleApi>()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<LocaleBloc>(
            create: (_) => LocaleBloc()..add(const LoadLocale()),
          ),
          BlocProvider<TripListBloc>(
            create: (context) => TripListBloc(context.read<TripsRepo>()),
          ),
        ],
        child: child,
      ),
    );
  }
}
