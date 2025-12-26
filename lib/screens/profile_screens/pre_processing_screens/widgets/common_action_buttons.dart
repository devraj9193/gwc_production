import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/constants.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';

class CommonActionIconsRow extends StatelessWidget {
  final VoidCallback? onEdit;
  final VoidCallback? onView;
  final bool switchValue;
  final ValueChanged<bool>? onToggle;
  final Color activeColor;
  final Color inactiveColor;

  const CommonActionIconsRow({
    Key? key,
    this.onEdit,
    this.onView,
    required this.switchValue,
    this.onToggle,
    this.activeColor = gBlueColor,
    this.inactiveColor = gGreyColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onEdit != null)
          IconButton(
            icon: Icon(
              Icons.edit,
              color: activeColor,
              size: 3.h,
            ),
            onPressed: onEdit,
          ),
        if (onView != null)
          IconButton(
            icon: Icon(
              Icons.remove_red_eye,
              color: activeColor,
              size: 3.h,
            ),
            onPressed: onView,
          ),SizedBox(width: 0.5.w),
        SizedBox(
          height: 4.h,
          child: FittedBox(
            fit: BoxFit.fill,
            child: Switch(
              value: switchValue,
              onChanged: onToggle,
              activeColor: activeColor,
              inactiveTrackColor: inactiveColor.withAlpha(AlphaHelper.fromOpacity(0.4)),
              inactiveThumbColor: inactiveColor,
            ),
          ),
        ),
      ],
    );
  }
}
