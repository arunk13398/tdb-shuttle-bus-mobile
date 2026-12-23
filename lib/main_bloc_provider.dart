import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shuttle_bus/api/mock_shuttle_api.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';
import 'package:shuttle_bus/src/feature/trips/bloc/trip_list_bloc.dart';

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
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<TripListBloc>(
            create: (context) => TripListBloc(context.read<ShuttleApi>()),
          ),
        ],
        child: child,
      ),
    );
  }
}
