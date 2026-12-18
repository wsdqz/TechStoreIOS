// добавление и редактирование товара

import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/product.dart';
import '../providers/products_cubit.dart';
import '../widgets/glass_button.dart';
import '../widgets/product_image.dart';
import '../widgets/show_message.dart';

// без productId это форма добавления, с productId это редактирование
class ProductFormScreen extends StatelessWidget {
  final String? productId;

  const ProductFormScreen({super.key, this.productId});

  // находит товар по id или открывает пустую форму
  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProductsCubit>().state;
    final product = productId == null ? null : state.byId(productId!);

    // Deep link мог открыть экран до загрузки или с неверным id
    if (productId != null && product == null) {
      return Scaffold(
        appBar: const CupertinoNavigationBar(transitionBetweenRoutes: false),
        body: Center(
          child: state.isLoading
              ? const CupertinoActivityIndicator(radius: 16)
              : const Text('Product not found'),
        ),
      );
    }

    return ProductForm(product: product);
  }
}

class ProductForm extends StatefulWidget {
  final Product? product;

  const ProductForm({super.key, this.product});

  // создаёт состояние экрана
  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.product?.title ?? '');
  late final _price = TextEditingController(
    text: widget.product?.price.toStringAsFixed(2) ?? '',
  );
  late final _stock = TextEditingController(
    text: widget.product?.stock.toString() ?? '',
  );
  late bool _inStock = widget.product?.inStock ?? true;
  bool _isSaving = false;

  // освобождает контроллеры полей
  @override
  void dispose() {
    _title.dispose();
    _price.dispose();
    _stock.dispose();
    super.dispose();
  }

  // собирает товар из полей формы
  Product _build() {
    final title = _title.text.trim();
    final price = double.parse(_price.text.replaceAll(',', '.'));
    final stock = int.parse(_stock.text);
    final old = widget.product;

    if (old != null) {
      return old.copyWith(
        title: title,
        price: price,
        stock: stock,
        inStock: _inStock,
      );
    }
    return Product(
      id: 'p${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      brand: 'Tech',
      category: 'Accessories',
      description: title,
      price: price,
      rating: 0,
      stock: stock,
      inStock: _inStock,
      images: const [],
      specs: const [],
    );
  }

  // проверяет поля и отправляет на сервер
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final ok = await context.read<ProductsCubit>().save(_build());
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      Navigator.pop(context);
    } else {
      showMessage(context, 'Not saved. Check the internet.');
    }
  }

  // рисует форму и кнопку Save
  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: CupertinoNavigationBar(
        middle: Text(product == null ? 'New product' : 'Edit product'),
        backgroundColor: theme.scaffoldBackgroundColor,
        border: null,
        transitionBetweenRoutes: false,
        trailing: product == null
            ? null
            : CNButton.icon(
                icon: const CNSymbol('square.and.arrow.up', size: 18),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: product.deepLink));
                  showMessage(context, 'Link copied: ${product.deepLink}');
                },
              ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          children: [
            if (product != null)
              SizedBox(
                height: 200,
                child: Hero(
                  tag: 'inventory-${product.id}',
                  child: ProductImage(url: product.imageUrl),
                ),
              ),
            CupertinoFormSection.insetGrouped(
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: BorderRadius.circular(26),
              ),
              backgroundColor: theme.scaffoldBackgroundColor,
              children: [
                CupertinoTextFormFieldRow(
                  controller: _title,
                  prefix: const Text('Title'),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodyLarge,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter a title' : null,
                ),
                CupertinoTextFormFieldRow(
                  controller: _price,
                  prefix: const Text('Price, \$'),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodyLarge,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (v) {
                    final price = double.tryParse(
                      (v ?? '').replaceAll(',', '.'),
                    );
                    return price == null || price <= 0
                        ? 'Enter a price above 0'
                        : null;
                  },
                ),
                CupertinoTextFormFieldRow(
                  controller: _stock,
                  prefix: const Text('Quantity'),
                  textAlign: TextAlign.end,
                  style: theme.textTheme.bodyLarge,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final stock = int.tryParse(v ?? '');
                    return stock == null || stock < 0
                        ? 'Enter 0 or more'
                        : null;
                  },
                ),
                CupertinoFormRow(
                  prefix: const Text('In stock'),
                  child: CupertinoSwitch(
                    value: _inStock,
                    onChanged: (value) => setState(() => _inStock = value),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: GlassButton(
                label: _isSaving ? 'Saving...' : 'Save',
                enabled: !_isSaving,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
