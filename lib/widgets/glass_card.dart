// карточка из Liquid Glass (iOS 26+)

import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/cupertino.dart';

// настоящее системное Liquid Glass (iOS 26+): нативный слой под нашим виджетом
class GlassCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;

  const GlassCard({
    super.key,
    required this.child,
    this.radius = 28,
    this.padding = const EdgeInsets.all(16),
  });

  // кладёт нативное стекло под содержимое
  @override
  Widget build(BuildContext context) {
    return LiquidGlassContainer(
      config: LiquidGlassConfig(
        effect: CNGlassEffect.regular,
        shape: CNGlassEffectShape.rect,
        cornerRadius: radius,
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}
