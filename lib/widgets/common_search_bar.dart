import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../../../utils/opacity_to_alpha.dart';
import '../../../utils/constants.dart';

class CommonSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final String hintText;
  final bool autoFocus;
  final double width;
  final double topPadding;

  const CommonSearchBar({
    super.key,
    required this.controller,
    this.onChanged,
    this.onClear,
    this.hintText = "Search...",
    this.autoFocus = false,
    this.width = 20,
    this.topPadding = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topRight,
      child: SizedBox(
        width: width.w,
        height: 30, // 🔑 FIXED height = stable on web
        child: TextField(
          controller: controller,
          textAlignVertical: TextAlignVertical.center, // 🔥 MAIN FIX
          cursorColor: gBlackColor,
          autofocus: autoFocus,
          style: TextStyle(
            fontSize: fontSize11,
            color: gBlackColor,
            fontFamily: fontMedium,
          ),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: gWhiteColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: newLightGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5))
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: newLightGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5))
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: newLightGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5))
              ),
            ),

            prefixIcon: Icon(
              Icons.search,
              size: 2.h,
              color: gHintTextColor,
            ),

            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
              icon: Icon(
                Icons.close_outlined,
                size: 2.h,
                color: gHintTextColor,
              ),
              onPressed: onClear,
            )
                : null,

            hintText: hintText,
            hintStyle: TextStyle(
              fontSize: fontSize10,
              color: gHintTextColor,
              fontFamily: fontBook,
            ),
          ),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
