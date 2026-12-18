// картинка товара из интернета

import 'package:flutter/cupertino.dart';

// картинка из сети с запасной иконкой, если интернета нет
class ProductImage extends StatelessWidget {
  final String url;

  const ProductImage({super.key, required this.url});

  // крутилка пока грузится, иконка если не вышло
  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : const Center(child: CupertinoActivityIndicator()),
      errorBuilder: (context, error, stack) => const Center(
        child: Icon(CupertinoIcons.device_phone_portrait, size: 40),
      ),
    );
  }
}
