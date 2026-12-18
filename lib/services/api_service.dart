// запросы к Firebase по REST

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/order.dart';
import '../models/product.dart';

// обычный REST поверх Firebase Realtime Database
class ApiService {
  static const _baseUrl =
      'https://techstore-narxoz-default-rtdb.europe-west1.firebasedatabase.app';
  static const _timeout = Duration(seconds: 20);

  // скачивает все товары
  Future<List<Product>> fetchProducts() async {
    final data = await _getMap('products');
    return data.entries
        .map((e) => Product.fromJson(e.key, e.value as Map<String, dynamic>))
        .toList();
  }

  // скачивает заказы, новые сверху
  Future<List<Order>> fetchOrders() async {
    final data = await _getMap('orders');
    final orders = data.entries
        .map((e) => Order.fromJson(e.key, e.value as Map<String, dynamic>))
        .toList();
    // новые сверху
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  // patch: меняет только статус
  Future<void> updateOrderStatus(String id, String status) async {
    final response = await http
        .patch(
          Uri.parse('$_baseUrl/orders/$id.json'),
          body: jsonEncode({'status': status}),
        )
        .timeout(_timeout);
    _check(response);
  }

  // put: записывает товар целиком
  Future<void> saveProduct(Product product) async {
    final response = await http
        .put(
          Uri.parse('$_baseUrl/products/${product.id}.json'),
          body: jsonEncode(product.toJson()),
        )
        .timeout(_timeout);
    _check(response);
  }

  // общий get-запрос
  Future<Map<String, dynamic>> _getMap(String path) async {
    final response = await http
        .get(Uri.parse('$_baseUrl/$path.json'))
        .timeout(_timeout);
    _check(response);
    return jsonDecode(response.body) as Map<String, dynamic>? ?? {};
  }

  // кидает ошибку, если сервер ответил не 200
  void _check(http.Response response) {
    if (response.statusCode != 200) {
      throw Exception('Server error (${response.statusCode})');
    }
  }
}
