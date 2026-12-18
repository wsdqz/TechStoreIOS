// заглушка при ошибке с кнопкой Retry

import 'package:flutter/cupertino.dart';

import 'glass_button.dart';

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorView({super.key, required this.message, required this.onRetry});

  // иконка, текст ошибки и кнопка повтора
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              CupertinoIcons.wifi_slash,
              size: 72,
              color: CupertinoColors.systemGrey,
            ),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            GlassButton(label: 'Retry', onPressed: onRetry),
          ],
        ),
      ),
    );
  }
}
