// строка товара на складе

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/product.dart';
import '../providers/products_cubit.dart';
import '../screens/product_form_screen.dart';
import 'product_image.dart';

class InventoryTile extends StatelessWidget {
  final Product product;
  final bool pinned;

  const InventoryTile({super.key, required this.product, required this.pinned});

  // фото, цена, булавка и переключатель наличия
  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ProductsCubit>();

    return Card(
      clipBehavior: Clip.antiAlias,
      // товар не в наличии становится полупрозрачным
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: product.inStock ? 1 : 0.45,
        child: CupertinoListTile(
          padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
          leadingSize: 56,
          leading: Hero(
            tag: 'inventory-${product.id}',
            child: ProductImage(url: product.imageUrl),
          ),
          title: Text(
            product.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '\$${product.price.toStringAsFixed(2)} · ${product.stock} pcs\n'
            '${product.inStock ? 'In stock' : 'Out of stock'}',
            maxLines: 2,
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                onPressed: () => cubit.togglePin(product.id),
                child: Icon(
                  pinned ? CupertinoIcons.pin_fill : CupertinoIcons.pin,
                ),
              ),
              CupertinoSwitch(
                value: product.inStock,
                onChanged: (value) =>
                    cubit.save(product.copyWith(inStock: value)),
              ),
            ],
          ),
          onTap: () => Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (_) => ProductFormScreen(productId: product.id),
            ),
          ),
        ),
      ),
    );
  }
}
