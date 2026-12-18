// большая стеклянная кнопка-капсула

import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/material.dart';

// главная кнопка: капсула из синего стекла на всю ширину
class GlassButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool enabled;

  const GlassButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
  });

  // нативная iOS-кнопка на всю ширину
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: CNButton(
        label: label,
        enabled: enabled,
        onPressed: onPressed,
        tint: Theme.of(context).colorScheme.primary,
        config: const CNButtonConfig(
          style: CNButtonStyle.prominentGlass,
          minHeight: 50,
        ),
      ),
    );
  }
}
