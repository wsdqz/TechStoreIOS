// тёмная или светлая тема

import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/storage_service.dart';

// State здесь это просто bool: тёмная тема или нет
class ThemeCubit extends Cubit<bool> {
  final StorageService _storage;

  // берёт сохранённую тему с диска
  ThemeCubit(this._storage) : super(_storage.isDark);

  // меняет тему и запоминает её
  void setDark(bool value) {
    _storage.saveDark(value);
    emit(value);
  }
}
