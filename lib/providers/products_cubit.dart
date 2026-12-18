// состояние склада: товары, поиск, булавки

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class ProductsState extends Equatable {
  final List<Product> products;
  final List<String> pinned;
  final String query;
  final bool isLoading;
  final String? error;

  const ProductsState({
    this.products = const [],
    this.pinned = const [],
    this.query = '',
    this.isLoading = false,
    this.error,
  });

  // найденные товары, закреплённые сверху
  List<Product> get visible {
    final found = products
        .where((p) => '${p.title} ${p.brand}'.toLowerCase().contains(query))
        .toList();
    return [
      ...found.where((p) => pinned.contains(p.id)),
      ...found.where((p) => !pinned.contains(p.id)),
    ];
  }

  // ищет товар по id
  Product? byId(String id) {
    final found = products.where((p) => p.id == id);
    return found.isEmpty ? null : found.first;
  }

  // новое состояние, ошибка каждый раз сбрасывается
  ProductsState copyWith({
    List<Product>? products,
    List<String>? pinned,
    String? query,
    bool? isLoading,
    String? error,
  }) {
    return ProductsState(
      products: products ?? this.products,
      pinned: pinned ?? this.pinned,
      query: query ?? this.query,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  // по этим полям понимаем, изменилось ли состояние
  @override
  List<Object?> get props => [products, pinned, query, isLoading, error];
}

class ProductsCubit extends Cubit<ProductsState> {
  final StorageService _storage;
  final _api = ApiService();
  Timer? _debounce;

  // стартует с товарами из кэша
  ProductsCubit(this._storage)
    : super(
        ProductsState(
          products: _storage.cachedProducts.map((e) {
            final map = e as Map<String, dynamic>;
            return Product.fromJson(map['id'] as String, map);
          }).toList(),
          pinned: _storage.pinned,
        ),
      );

  // грузит товары с сервера
  Future<void> load() async {
    emit(state.copyWith(isLoading: true));
    try {
      final products = await _api.fetchProducts();
      await _saveCache(products);
      emit(state.copyWith(products: products, isLoading: false));
    } on TimeoutException {
      emit(state.copyWith(isLoading: false, error: 'Request timed out'));
    } catch (e) {
      debugPrint('loadProducts: $e');
      emit(state.copyWith(isLoading: false, error: 'No internet connection'));
    }
  }

  // сохраняет товар, true если сервер принял
  Future<bool> save(Product product) async {
    try {
      await _api.saveProduct(product);
    } catch (e) {
      debugPrint('saveProduct: $e');
      emit(state.copyWith(error: 'Product was not saved'));
      return false;
    }

    final products = List<Product>.from(state.products);
    final index = products.indexWhere((p) => p.id == product.id);
    if (index < 0) {
      products.add(product);
    } else {
      products[index] = product;
    }
    emit(state.copyWith(products: products));
    await _saveCache(products);
    return true;
  }

  // закрепляет или открепляет товар
  void togglePin(String id) {
    final pinned = List<String>.from(state.pinned);
    if (!pinned.remove(id)) pinned.add(id);
    _storage.savePinned(pinned);
    emit(state.copyWith(pinned: pinned));
  }

  // debounce: ищет через 400 мс после последней буквы
  void search(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      emit(state.copyWith(query: text.trim().toLowerCase()));
    });
  }

  // кладёт товары в кэш
  Future<void> _saveCache(List<Product> products) => _storage.saveProducts(
    products.map((p) => {'id': p.id, ...p.toJson()}).toList(),
  );

  // отменяет таймер поиска
  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
