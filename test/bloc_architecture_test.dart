import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuttle_bus/api/shuttle_api.dart';
import 'package:shuttle_bus/main_bloc_provider.dart';
import 'package:shuttle_bus/src/core/localization/locale_bloc.dart';
import 'package:shuttle_bus/src/feature/trips/bloc/trip_list_bloc.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MainBlocProvider', () {
    testWidgets('provides LocaleBloc, TripListBloc, and ShuttleApi',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(
        MaterialApp(
          home: MainBlocProvider(
            child: Builder(
              builder: (context) {
                expect(context.read<LocaleBloc>(), isA<LocaleBloc>());
                expect(context.read<TripListBloc>(), isA<TripListBloc>());
                expect(context.read<ShuttleApi>(), isA<ShuttleApi>());
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    });
  });
}
