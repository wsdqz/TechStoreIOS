// разбор deep link

import 'package:flutter/cupertino.dart';

import '../screens/product_form_screen.dart';

// открывает товар по ссылке narxoz://store/product/<id>, false если ссылка не та
bool openDeepLink(BuildContext context, Uri uri) {
  if (uri.scheme != 'narxoz' ||
      uri.host != 'store' ||
      uri.pathSegments.length != 2 ||
      uri.pathSegments.first != 'product') {
    return false;
  }
  final id = uri.pathSegments.last;
  Navigator.push(
    context,
    CupertinoPageRoute(builder: (_) => ProductFormScreen(productId: id)),
  );
  return true;
}
