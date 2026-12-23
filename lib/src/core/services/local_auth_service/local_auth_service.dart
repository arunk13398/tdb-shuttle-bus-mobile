import 'dart:async';

import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class LocalAuthService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> isDeviceSupported() async {
    try {
      return await _auth.isDeviceSupported();
    } on PlatformException catch (e) {
      print('Error checking device support: ${e.message}');
      return false;
    }
  }

  Future<bool?> canCheckBiometrics() async {
    try {
      return await _auth.canCheckBiometrics;
    } on PlatformException catch (e) {
      print('Error checking biometrics support: ${e.message}');
      return false;
    }
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      return [];
    }
  }

  Future<bool> authenticate({
    required String localizedReason,
  }) async {
    List<BiometricType> type = await getAvailableBiometrics();
    try {
      return await _auth.authenticate(
        authMessages: [],
        localizedReason: localizedReason,
        options: const AuthenticationOptions(
            stickyAuth: true,
            useErrorDialogs: true,
            sensitiveTransaction: true,
            biometricOnly: false),
      );
    } on PlatformException catch (e) {
      print('Error authenticating: ${e.message}');
      return false;
    }
  }

  Future<void> stopAuthentication() async {
    await _auth.stopAuthentication();
  }
}
