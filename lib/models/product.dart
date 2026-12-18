// модель товара

import 'package:equatable/equatable.dart';

class Product extends Equatable {
  final String id;
  final String title;
  final String brand;
  final String category;
  final String description;
  final double price;
  final double rating;
  final int stock;
  final bool inStock;
  final List<String> images;
  final List<String> specs;

  const Product({
    required this.id,
    required this.title,
    required this.brand,
    required this.category,
    required this.description,
    required this.price,
    required this.rating,
    required this.stock,
    required this.inStock,
    required this.images,
    required this.specs,
  });

  // есть ли товар в продаже
  bool get available => inStock && stock > 0;

  // первое фото или пустая строка
  String get imageUrl => images.isEmpty ? '' : images.first;

  // ссылка на этот товар
  String get deepLink => 'narxoz://store/product/$id';

  // поля, по которым equatable сравнивает товары
  @override
  List<Object?> get props => [
    id,
    title,
    brand,
    category,
    description,
    price,
    rating,
    stock,
    inStock,
    images,
    specs,
  ];

  // копия товара с изменёнными полями
  Product copyWith({String? title, double? price, int? stock, bool? inStock}) {
    return Product(
      id: id,
      title: title ?? this.title,
      brand: brand,
      category: category,
      description: description,
      price: price ?? this.price,
      rating: rating,
      stock: stock ?? this.stock,
      inStock: inStock ?? this.inStock,
      images: images,
      specs: specs,
    );
  }

  // собирает товар из json с сервера
  factory Product.fromJson(String id, Map<String, dynamic> json) {
    return Product(
      id: id,
      title: json['title'] as String? ?? 'No title',
      brand: json['brand'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      description: json['description'] as String? ?? '',
      // num.toDouble() не падает, если сервер прислал int вместо double
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      inStock: json['inStock'] as bool? ?? true,
      images: List<String>.from(json['images'] as List? ?? []),
      specs: List<String>.from(json['specs'] as List? ?? []),
    );
  }

  // превращает товар в json
  Map<String, dynamic> toJson() => {
    'title': title,
    'brand': brand,
    'category': category,
    'description': description,
    'price': price,
    'rating': rating,
    'stock': stock,
    'inStock': inStock,
    'images': images,
    'specs': specs,
  };
}
