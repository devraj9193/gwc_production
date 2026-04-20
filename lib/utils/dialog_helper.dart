import 'package:flutter/material.dart';

import '../screens/profile_screens/pre_processing_screens/widgets/common_dialog.dart';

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
      builder: (_) => CommonDialog(
        title: title,
        content: content,
      ),
    );
  }
}
