import 'package:flutter/material.dart';

import '../widgets/common_dialog.dart';

class DialogHelper {
  static Future<void> showCommonDialog({
    required BuildContext context,
    required String title,
    required Widget content,
    bool barrierDismissible = false,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => CommonDialog(title: title, content: content),
    );
  }
}
