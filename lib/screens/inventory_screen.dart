// склад: список товаров и поиск

import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../providers/products_cubit.dart';
import '../widgets/error_view.dart';
import '../widgets/inventory_tile.dart';
import '../widgets/show_message.dart';
import 'product_form_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  // создаёт состояние экрана
  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  late final _searchController = TextEditingController(
    text: context.read<ProductsCubit>().state.query,
  );

  // освобождает контроллер поиска
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // заголовок с плюсом, поиск и список
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // клавиатура ложится поверх списка
      resizeToAvoidBottomInset: false,
      body: BlocConsumer<ProductsCubit, ProductsState>(
        listener: (context, state) {
          // если поверх открыта форма, окно с ошибкой покажет она сама
          final isCurrent = ModalRoute.of(context)?.isCurrent ?? false;
          if (isCurrent && state.error != null && state.products.isNotEmpty) {
            showMessage(context, state.error!);
          }
        },
        builder: (context, state) {
          return CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: const Text('Inventory'),
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                border: null,
                transitionBetweenRoutes: false,
                // круглая стеклянная кнопка
                trailing: CNButton.icon(
                  icon: const CNSymbol('plus', size: 18),
                  onPressed: () => Navigator.push(
                    context,
                    CupertinoPageRoute(
                      builder: (_) => const ProductFormScreen(),
                    ),
                  ),
                ),
              ),
              CupertinoSliverRefreshControl(
                onRefresh: () => context.read<ProductsCubit>().load(),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                sliver: SliverToBoxAdapter(
                  child: CupertinoSearchTextField(
                    controller: _searchController,
                    placeholder: 'Search products',
                    borderRadius: BorderRadius.circular(30),
                    padding: const EdgeInsets.fromLTRB(6, 12, 6, 12),
                    onChanged: (text) =>
                        context.read<ProductsCubit>().search(text),
                  ),
                ),
              ),
              _buildBody(context, state),
            ],
          );
        },
      ),
    );
  }

  // показывает загрузку, ошибку или товары
  Widget _buildBody(BuildContext context, ProductsState state) {
    if (state.products.isEmpty && state.isLoading) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CupertinoActivityIndicator(radius: 16)),
      );
    }
    if (state.products.isEmpty && state.error != null) {
      // SliverFillRemaining нельзя: нативная кнопка не умеет считать свою высоту
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: ErrorView(
            message: state.error!,
            onRetry: () => context.read<ProductsCubit>().load(),
          ),
        ),
      );
    }

    final products = state.visible;
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      sliver: SliverList.separated(
        itemCount: products.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final product = products[index];
          return InventoryTile(
            key: ValueKey(product.id),
            product: product,
            pinned: state.pinned.contains(product.id),
          );
        },
      ),
    );
  }
}
