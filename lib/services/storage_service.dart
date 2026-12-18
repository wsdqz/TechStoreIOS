// всё, что сохраняется на телефоне

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _kDarkMode = 'dark_mode';
  static const _kPinned = 'pinned_products';
  static const _kNotes = 'order_notes';
  static const _kOrders = 'orders_cache';
  static const _kProducts = 'products_cache';
  static const _kPin = 'admin_pin';

  final SharedPreferences _prefs;
  // PIN хранится зашифрованным (Keychain / KeyStore)
  final _secure = const FlutterSecureStorage();

  StorageService(this._prefs);

  // открывает хранилище до запуска приложения
  static Future<StorageService> create() async {
    return StorageService(await SharedPreferences.getInstance());
  }

  // читает тему
  bool get isDark => _prefs.getBool(_kDarkMode) ?? false;
  // сохраняет тему
  Future<void> saveDark(bool value) => _prefs.setBool(_kDarkMode, value);

  // читает закреплённые товары
  List<String> get pinned => _prefs.getStringList(_kPinned) ?? [];
  // сохраняет закреплённые товары
  Future<void> savePinned(List<String> ids) =>
      _prefs.setStringList(_kPinned, ids);

  // читает заметки к заказам
  Map<String, String> get notes {
    final raw = _prefs.getString(_kNotes);
    return raw == null ? {} : Map<String, String>.from(jsonDecode(raw) as Map);
  }

  // сохраняет заметки
  Future<void> saveNotes(Map<String, String> value) =>
      _prefs.setString(_kNotes, jsonEncode(value));

  // читает кэш заказов
  List<dynamic> get cachedOrders => _readList(_kOrders);
  // сохраняет кэш заказов
  Future<void> saveOrders(List<dynamic> value) =>
      _prefs.setString(_kOrders, jsonEncode(value));

  // читает кэш товаров
  List<dynamic> get cachedProducts => _readList(_kProducts);
  // сохраняет кэш товаров
  Future<void> saveProducts(List<dynamic> value) =>
      _prefs.setString(_kProducts, jsonEncode(value));

  // читает PIN, по умолчанию 1234
  Future<String> readPin() async => await _secure.read(key: _kPin) ?? '1234';
  // сохраняет PIN зашифрованным
  Future<void> savePin(String pin) => _secure.write(key: _kPin, value: pin);

  // достаёт список из json-строки
  List<dynamic> _readList(String key) {
    final raw = _prefs.getString(key);
    return raw == null ? [] : jsonDecode(raw) as List<dynamic>;
  }
}
