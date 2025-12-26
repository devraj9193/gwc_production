import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/constants.dart';

import '../../../../utils/responsive_helper.dart';

class ActionButtonData {
  final IconData icon;
  final String title;
  final VoidCallback onPressed;

  ActionButtonData({
    required this.icon,
    required this.title,
    required this.onPressed,
  });
}

class CommonActionRow extends StatelessWidget {
  final List<ActionButtonData> buttons;
  final Color? backgroundColor;
  final Color? textColor;
  final String? fontFamily;
  final double? spacing;

  const CommonActionRow({
    Key? key,
    required this.buttons,
    this.backgroundColor = gBlueColor,
    this.textColor = gWhiteColor,
    this.fontFamily = fontMedium,
    this.spacing = 1.0, // default gap in w units
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        for (int i = 0; i < buttons.length; i++) ...[
          ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth:
                  responsive.isMobile ? 35.w : 20.w, // 🔥 smaller mobile width
            ),
            child: ElevatedButton.icon(
              onPressed: buttons[i].onPressed,
              icon: Icon(
                buttons[i].icon,
                color: textColor,
                size: responsive.isMobile ? 1.8.h : 3.h, // 🔥 reduce icon size
              ),
              label: Text(
                buttons[i].title,
                overflow: TextOverflow.ellipsis, // 🔥 add text ellipsis
                maxLines: 1, // 🔥 keep single line
                style: TextStyle(
                  fontFamily: fontFamily,
                  color: textColor,
                  fontSize: responsive.isMobile ? fontSize09 : fontSize11,
                ),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 9, // 🔥 less padding
                    vertical: 8),
                backgroundColor: gBlueColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
          ),
          if (i < buttons.length - 1) SizedBox(width: spacing?.w),
        ],
      ],
    );
  }
}
