// модель заказа

import 'package:equatable/equatable.dart';

const orderStatuses = ['new', 'packing', 'shipped'];

class Order extends Equatable {
  final String id;
  final String customer;
  final List<String> lines;
  final double total;
  final String status;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.customer,
    required this.lines,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  // копия заказа с новым статусом
  Order copyWith({String? status}) => Order(
    id: id,
    customer: customer,
    lines: lines,
    total: total,
    status: status ?? this.status,
    createdAt: createdAt,
  );

  // собирает заказ из json с сервера
  factory Order.fromJson(String id, Map<String, dynamic> json) {
    final items = json['items'] as List? ?? [];
    return Order(
      id: id,
      customer: json['customer'] as String? ?? 'Guest',
      // каждый товар превращаем в строку вида "2 × Apple Airpods"
      lines: items.map((e) => '${e['qty']} × ${e['title']}').toList(),
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'new',
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (json['createdAt'] as num?)?.toInt() ?? 0,
      ),
    );
  }

  // превращает заказ в json для кэша
  Map<String, dynamic> toJson() => {
    'customer': customer,
    'lines': lines,
    'total': total,
    'status': status,
    'createdAt': createdAt.millisecondsSinceEpoch,
  };

  // читает заказ из кэша, там товары уже строками
  factory Order.fromCache(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    customer: json['customer'] as String,
    lines: List<String>.from(json['lines'] as List),
    total: (json['total'] as num).toDouble(),
    status: json['status'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int),
  );

  // поля для сравнения заказов
  @override
  List<Object?> get props => [id, customer, lines, total, status, createdAt];
}
