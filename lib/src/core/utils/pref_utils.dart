//ignore: unused_import
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PrefUtils {
  static SharedPreferences? _sharedPreferences;

  PrefUtils() {
    // init();
    SharedPreferences.getInstance().then((value) {
      _sharedPreferences = value;
    });
  }

  Future<void> init() async {
    _sharedPreferences ??= await SharedPreferences.getInstance();
    print('SharedPreference Initialized');
  }

  // Saves a boolean value with the given key to SharedPreferences
  static Future<bool>? saveBool(String key, bool value) async {
    return await _sharedPreferences!.setBool(key, value);
  }

  // Saves an integer value with the given key to SharedPreferences
  static Future<bool> saveInt(String key, int value) async {
    return await _sharedPreferences!.setInt(key, value);
  }

  // Saves a double value with the given key to SharedPreferences
  static Future<bool> saveDouble(String key, double value) async {
    return await _sharedPreferences!.setDouble(key, value);
  }

  // Saves a string value with the given key to SharedPreferences
  static Future<bool> saveString(String key, String value) async {
    return await _sharedPreferences!.setString(key, value);
  }

  // Saves a list of strings with the given key to SharedPreferences
  static Future<bool> saveStringList(String key, List<String> value) async {
    return await _sharedPreferences!.setStringList(key, value);
  }

  // Retrieves a boolean value with the given key from SharedPreferences
  static bool? getBool(String key) {
    return _sharedPreferences!.getBool(key);
  }

  // Retrieves an integer value with the given key from SharedPreferences
  static int? getInt(String key) {
    return _sharedPreferences!.getInt(key);
  }

  // Retrieves a double value with the given key from SharedPreferences
  static double? getDouble(String key) {
    return _sharedPreferences!.getDouble(key);
  }

  // Retrieves a string value with the given key from SharedPreferences
  static String? getString(String key) {
    return _sharedPreferences!.getString(key);
  }

  // Retrieves a list of strings with the given key from SharedPreferences
  static List<String>? getStringList(String key) {
    return _sharedPreferences!.getStringList(key);
  }

  // Removing data from SharedPreferences
  static void removeData(String key) {
    _sharedPreferences!.remove(key);
  }

// Clearing all data from SharedPreferences
  static void clearData() {
    _sharedPreferences!.clear();
  }

  ///will clear all the data stored in preference
  void clearPreferencesData() {
    _sharedPreferences!.clear();
  }

  Future<void> setThemeData(String value) {
    return _sharedPreferences!.setString('themeData', value);
  }

  String getThemeData() {
    try {
      return _sharedPreferences!.getString('themeData')!;
    } catch (e) {
      return 'primary';
    }
  }
}
