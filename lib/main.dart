import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_strategy/url_strategy.dart';
import 'main_bloc_provider.dart';
import 'src/app.dart';
import 'src/core/services/shared_pref_service/pref_utils.dart';

void main() async {
  HttpClient.enableTimelineLogging = false;
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp(
  //   options: DefaultFirebaseOptions.currentPlatform,
  // );
  setEdgeToEdgeMode();
  // FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  // await initializeNotifications();

  if (kIsWeb) {
    setPathUrlStrategy();
  }

  await Future.wait([
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
    PrefServices().init(),
  ]);
  runApp(
    const MainBlocProvider(
      child: MyApp(),
    ),
  );
}

void setEdgeToEdgeMode() {
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
}