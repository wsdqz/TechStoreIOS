// состояние заказов: статусы, заметки, выручка

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/order.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class OrdersState extends Equatable {
  final List<Order> orders;
  final Map<String, String> notes;
  final bool isLoading;
  final String? error;

  const OrdersState({
    this.orders = const [],
    this.notes = const {},
    this.isLoading = false,
    this.error,
  });

  // сколько новых заказов, это бейдж на вкладке
  int get newCount => orders.where((o) => o.status == 'new').length;

  // общая выручка
  double get revenue => orders.fold(0.0, (sum, o) => sum + o.total);

  // новое состояние, ошибка каждый раз сбрасывается
  OrdersState copyWith({
    List<Order>? orders,
    Map<String, String>? notes,
    bool? isLoading,
    String? error,
  }) {
    return OrdersState(
      orders: orders ?? this.orders,
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  // по этим полям понимаем, изменилось ли состояние
  @override
  List<Object?> get props => [orders, notes, isLoading, error];
}

class OrdersCubit extends Cubit<OrdersState> {
  final StorageService _storage;
  final _api = ApiService();

  // стартует с заказами и заметками из кэша
  OrdersCubit(this._storage)
    : super(
        OrdersState(
          orders: _storage.cachedOrders
              .map((e) => Order.fromCache(e as Map<String, dynamic>))
              .toList(),
          notes: _storage.notes,
        ),
      );

  // грузит заказы с сервера
  Future<void> load() async {
    emit(state.copyWith(isLoading: true));
    try {
      final orders = await _api.fetchOrders();
      await _saveCache(orders);
      emit(state.copyWith(orders: orders, isLoading: false));
    } on TimeoutException {
      emit(state.copyWith(isLoading: false, error: 'Request timed out'));
    } catch (e) {
      debugPrint('loadOrders: $e');
      emit(state.copyWith(isLoading: false, error: 'No internet connection'));
    }
  }

  // меняет статус сразу, при ошибке откатывает
  Future<void> changeStatus(String id, String status) async {
    final before = state.orders;
    final after = before
        .map((o) => o.id == id ? o.copyWith(status: status) : o)
        .toList();

    // сначала меняем на экране, потом отправляем на сервер
    emit(state.copyWith(orders: after));
    try {
      await _api.updateOrderStatus(id, status);
      await _saveCache(state.orders);
    } catch (e) {
      debugPrint('changeStatus: $e');
      emit(state.copyWith(orders: before, error: 'Status was not saved'));
    }
  }

  // сохраняет заметку к заказу
  void saveNote(String orderId, String text) {
    final notes = Map<String, String>.from(state.notes);
    if (text.isEmpty) {
      notes.remove(orderId);
    } else {
      notes[orderId] = text;
    }
    _storage.saveNotes(notes);
    emit(state.copyWith(notes: notes));
  }

  // кладёт заказы в кэш
  Future<void> _saveCache(List<Order> orders) => _storage.saveOrders(
    orders.map((o) => {'id': o.id, ...o.toJson()}).toList(),
  );
}
