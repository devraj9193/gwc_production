import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../utils/constants.dart';

class CommonDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final bool isApp;
  final List<String>? priority;
  final ValueChanged<String?> onChanged;
  final bool isFullBorder;
  final String? Function(String?)? validator;
  final double? height;
  final double? fullWidth;
  final Color? borderColor;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double? borderWidth;
  final bool showCheckIcon;

  const CommonDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.priority,
    this.isFullBorder = false,
    this.isApp = false,
    this.validator,
    this.height,
    this.fullWidth,
    this.borderColor,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.borderWidth,
    this.showCheckIcon = true,
  });

  InputBorder getInputBorder(Color color, double width) {
    return isFullBorder
        ? OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: color, width: width),
          )
        : UnderlineInputBorder(
            borderSide: BorderSide(color: color, width: width),
          );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final defaultColor = borderColor ?? Colors.grey.shade400;
    final focusColor = focusedBorderColor ?? theme.colorScheme.primary;
    final errColor = errorBorderColor ?? theme.colorScheme.error;
    final width = borderWidth ?? 1.2;

    return SizedBox(
      width: fullWidth ?? 20.w,
      child: DropdownButtonFormField2<String>(
        value: value?.isNotEmpty == true ? value : null,
        isExpanded: true,

        // TEXT STYLE
        style: TextStyle(
          overflow: TextOverflow.ellipsis,
          fontSize: fontSize12,
          color: gBlackColor,
          fontFamily: fontMedium,
        ),

        // REMOVE hintText from decoration
        decoration: InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 1.w,
            vertical: isFullBorder ? 1.8.h : 1.h,
          ),
          border: getInputBorder(defaultColor, width),
          filled: true,
          fillColor: gWhiteColor,
          enabledBorder: getInputBorder(defaultColor, width),
          focusedBorder: getInputBorder(focusColor, width + 0.3),
          errorBorder: getInputBorder(errColor, width),
          focusedErrorBorder: getInputBorder(errColor, width + 0.3),
          errorStyle: const TextStyle(height: 0.8, fontSize: 11),
          suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showCheckIcon &&
                  value != null &&
                  value!.isNotEmpty &&
                  value != 'Select Vendor')
                Icon(Icons.check, color: gPrimaryColor, size: 3.h),
              Icon(Icons.keyboard_arrow_down, color: gGreyColor, size: 3.h),
              SizedBox(width: 1.w),
            ],
          ),
        ),

// ⭐ PERFECT CENTER HINT — HERE
        hint: Text(
          label,
          style: TextStyle(
            fontSize: fontSize09,
            fontFamily: fontBook,
            color: gGreyColor,
          ),
        ),


        iconStyleData: const IconStyleData(icon: SizedBox.shrink()),

        // ⭐ MENU STYLE
        buttonStyleData: const ButtonStyleData(
          padding: EdgeInsets.zero,
          width: double.infinity,
        ),

        dropdownStyleData: DropdownStyleData(
          offset: const Offset(0, -4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: gWhiteColor,
          ),
        ),

        menuItemStyleData: const MenuItemStyleData(
          height: 42, // uniform height -> no jumping
        ),

        // ITEMS
        items: priority?.map((item) {
          return DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              maxLines: 2,
              style: TextStyle(
                fontSize: fontSize12,
                fontFamily: fontMedium,
                color: gBlackColor,
              ),
            ),
          );
        }).toList(),

        // VALIDATION
        validator: validator ??
            (val) {
              if (val == null || val.isEmpty || val == label) {
                return 'Please select $label';
              }
              return null;
            },

        onChanged: onChanged,
      ),
    );
  }
}
