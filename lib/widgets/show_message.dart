// системное окно iOS с сообщением

import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/widgets.dart';

// показывает текст и кнопку OK
void showMessage(BuildContext context, String text) {
  CNAlert.show<void>(
    context: context,
    title: text,
    actions: const [CNAlertAction(label: 'OK', isDefault: true)],
  );
}
