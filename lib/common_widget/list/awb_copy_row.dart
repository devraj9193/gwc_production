import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../utils/app_config.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';

class AwbCopyRow extends StatelessWidget {
  final String? awb;

  const AwbCopyRow({
    super.key,
    required this.awb,
  });

  @override
  Widget build(BuildContext context) {
    if ((awb ?? '').isEmpty) return const SizedBox();
    return Row(
      children: [
        SelectableText(
          "Awb Number: ",
          style: AllListText().otherText(),
        ),
        SelectableText(
          awb!,
          style: AllListText().subHeadingText(),
        ),
        SizedBox(width: 0.5.w),
        GestureDetector(
          onTap: () {
            Clipboard.setData(ClipboardData(text: awb!));
            AppConfig().showSnackbar(context, "AWB Number Copied");
          },
          child: Icon(
            Icons.copy_sharp,
            size: 2.h,
            color: gHintTextColor,
          ),
        ),
      ],
    );
  }
}
