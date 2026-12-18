// карточка заказа

import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/order.dart';
import '../providers/orders_cubit.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final String note;

  const OrderCard({super.key, required this.order, required this.note});

  static const _statuses = ['new', 'packing', 'shipped'];

  // цвет точки по статусу
  Color get _statusColor {
    if (order.status == 'new') return Colors.orange;
    if (order.status == 'packing') return const Color(0xFF0066CC);
    return Colors.green;
  }

  // окно для заметки к заказу
  Future<void> _editNote(BuildContext context) async {
    final cubit = context.read<OrdersCubit>();

    // системное окно iOS с текстовым полем
    final result = await CNAlert.show<bool>(
      context: context,
      title: 'Order note',
      textFields: [CNAlertTextField(placeholder: 'Note', initialText: note)],
      actions: const [
        CNAlertAction(label: 'Cancel', value: false, isCancel: true),
        CNAlertAction(label: 'Save', value: true, isDefault: true),
      ],
    );

    if (result?.value == true) {
      cubit.saveNote(order.id, result!.textFields.first.trim());
    }
  }

  // клиент, товары, статусы и заметка
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = order.createdAt.toString().substring(0, 16);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(CupertinoIcons.circle_fill, size: 12, color: _statusColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.customer,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  '\$${order.total.toStringAsFixed(2)}',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            Text(date, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            for (final line in order.lines) Text(line),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: CNSegmentedControl(
                labels: const ['New', 'Packing', 'Shipped'],
                selectedIndex: _statuses.indexOf(order.status),
                height: 36,
                onValueChanged: (i) => context.read<OrdersCubit>().changeStatus(
                  order.id,
                  _statuses[i],
                ),
              ),
            ),
            const SizedBox(height: 8),
            CNButton(
              label: note.isEmpty ? 'Add note' : note,
              icon: const CNSymbol('pencil', size: 16),
              onPressed: () => _editNote(context),
              config: const CNButtonConfig(shrinkWrap: true),
            ),
          ],
        ),
      ),
    );
  }
}
