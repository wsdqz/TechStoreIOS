// экран заказов со статистикой

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../providers/orders_cubit.dart';
import '../widgets/error_view.dart';
import '../widgets/glass_card.dart';
import '../widgets/order_card.dart';
import '../widgets/show_message.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  // заголовок, обновление свайпом и список
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<OrdersCubit, OrdersState>(
        // listener показывает окно один раз, когда появляется ошибка
        listener: (context, state) {
          if (state.error != null && state.orders.isNotEmpty) {
            showMessage(context, state.error!);
          }
        },
        // builder рисует экран
        builder: (context, state) {
          return CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: const Text('Orders'),
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                border: null,
              ),
              CupertinoSliverRefreshControl(
                onRefresh: () => context.read<OrdersCubit>().load(),
              ),
              _buildBody(context, state),
            ],
          );
        },
      ),
    );
  }

  // показывает загрузку, ошибку или заказы
  Widget _buildBody(BuildContext context, OrdersState state) {
    if (state.orders.isEmpty && state.isLoading) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CupertinoActivityIndicator(radius: 16)),
      );
    }
    if (state.orders.isEmpty && state.error != null) {
      // SliverFillRemaining нельзя: нативная кнопка не умеет считать свою высоту
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(top: 60),
          child: ErrorView(
            message: state.error!,
            onRetry: () => context.read<OrdersCubit>().load(),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        MediaQuery.of(context).padding.bottom + 16,
      ),
      sliver: SliverList.list(
        children: [
          GlassCard(
            child: Row(
              children: [
                _Stat(
                  label: 'Revenue',
                  value: '\$${state.revenue.toStringAsFixed(0)}',
                ),
                _Stat(label: 'Orders', value: '${state.orders.length}'),
                _Stat(label: 'New', value: '${state.newCount}'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (state.orders.isEmpty) const Center(child: Text('No orders yet')),
          for (final order in state.orders)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: OrderCard(
                key: ValueKey(order.id),
                order: order,
                note: state.notes[order.id] ?? '',
              ),
            ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  // одна цифра в статистике
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          // FittedBox уменьшает большое число, чтобы не было overflow
          FittedBox(
            child: Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
