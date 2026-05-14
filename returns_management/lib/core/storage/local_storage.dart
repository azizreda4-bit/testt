import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:logger/logger.dart';

class LocalStorage {
  static LocalStorage? _instance;
  SharedPreferences? _prefs;
  final Logger _logger = Logger();

  LocalStorage._internal();

  factory LocalStorage() {
    _instance ??= LocalStorage._internal();
    return _instance!;
  }

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get prefs {
    if (_prefs == null) throw StateError('LocalStorage not initialized. Call init() first.');
    return _prefs!;
  }

  // String
  Future<bool> setString(String key, String value) async {
    return prefs.setString(key, value);
  }

  String? getString(String key) => prefs.getString(key);

  // Int
  Future<bool> setInt(String key, int value) async {
    return prefs.setInt(key, value);
  }

  int? getInt(String key) => prefs.getInt(key);

  // Bool
  Future<bool> setBool(String key, bool value) async {
    return prefs.setBool(key, value);
  }

  bool? getBool(String key) => prefs.getBool(key);

  // JSON (List or Map)
  Future<bool> setJson(String key, dynamic value) async {
    try {
      return prefs.setString(key, jsonEncode(value));
    } catch (e) {
      _logger.e('setJson error: $e');
      return false;
    }
  }

  dynamic getJson(String key) {
    final str = prefs.getString(key);
    if (str == null) return null;
    try {
      return jsonDecode(str);
    } catch (e) {
      _logger.e('getJson error: $e');
      return null;
    }
  }

  Future<bool> remove(String key) async {
    return prefs.remove(key);
  }

  Future<bool> clear() async {
    return prefs.clear();
  }

  bool hasKey(String key) => prefs.containsKey(key);
}
