import 'package:shuttle_bus/api/mock_shuttle_api.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';
import 'package:shuttle_bus/src/feature/Login/bloc/login_bloc.dart';
import 'package:shuttle_bus/src/feature/Login/repo/i_login.dart';
import 'package:shuttle_bus/src/feature/Login/repo/login_repo.dart';
import 'package:shuttle_bus/src/feature/settings/alerts/bloc/settings_bloc.dart';
import 'package:shuttle_bus/src/feature/trips/bloc/trip_list_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MainBlocProvider extends StatelessWidget {
  final Widget child;

  const MainBlocProvider({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<LoginRepo>(create: (_) => ILogin()),
        RepositoryProvider<ShuttleApi>(create: (_) => MockShuttleApi()),
      ],
      child: MultiBlocProvider(
        providers: [
          // Always needed Blocs (core functionality)
          BlocProvider<SettingsBloc>(
            create: (_) => SettingsBloc(),
          ),
          BlocProvider<LoginBloc>(
            create: (context) => LoginBloc(context.read<LoginRepo>()),
          ),
          BlocProvider<TripListBloc>(
            create: (context) => TripListBloc(context.read<ShuttleApi>())
              ..add(const InitializeTripList()),
          ),
        ],
        child: child,
      ),
    );
  }
}