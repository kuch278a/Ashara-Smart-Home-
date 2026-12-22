import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  LocalStorage._();
  static LocalStorage? _instance;
  static LocalStorage get instance => _instance ??= LocalStorage._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    await Hive.initFlutter();
    _prefs = await SharedPreferences.getInstance();
  }

  /// Prefs
  Future<bool> setString(String key, String value) async {
    await _ensurePrefs();
    return _prefs!.setString(key, value);
  }

  String? getString(String key) => _prefs?.getString(key);

  Future<bool> setBool(String key, bool value) async {
    await _ensurePrefs();
    return _prefs!.setBool(key, value);
  }

  bool? getBool(String key) => _prefs?.getBool(key);

  Future<bool> setInt(String key, int value) async {
    await _ensurePrefs();
    return _prefs!.setInt(key, value);
  }

  int? getInt(String key) => _prefs?.getInt(key);

  Future<bool> remove(String key) async {
    await _ensurePrefs();
    return _prefs!.remove(key);
  }

  Future<bool> clear() async {
    await _ensurePrefs();
    return _prefs!.clear();
  }

  /// Hive boxes
  Box<T> box<T>(String name) => Hive.box<T>(name);

  Future<void> openBox(String name) async {
    if (!Hive.isBoxOpen(name)) {
      await Hive.openBox(name);
    }
  }

  Future<void> closeBox(String name) async {
    if (Hive.isBoxOpen(name)) {
      await Hive.box(name).close();
    }
  }

  String? serializeJson(Object? value) {
    if (value == null) return null;
    return jsonEncode(value);
  }

  dynamic deserializeJson(String? json) {
    if (json == null) return null;
    return jsonDecode(json);
  }

  Future<void> _ensurePrefs() async {
    if (_prefs == null) {
      _prefs = await SharedPreferences.getInstance();
    }
  }
}
