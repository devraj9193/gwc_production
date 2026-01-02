import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../../../controller/model/create_purchase_model/get_vendor_list_model.dart';
import '../../../../../utils/constants.dart';
import '../../../../../utils/opacity_to_alpha.dart';

class CommonDropdown extends StatelessWidget {
  final String label;
  final String? value;
  final bool isApp;
  final List<VendorList>? items;
  final bool isVendor;
  final List<String>? priority;
  final ValueChanged<String?> onChanged;
  final bool isFullBorder;
  final String? Function(String?)? validator;
  final double? height; // optional min height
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
    this.items,
    this.isVendor = false,
    this.isFullBorder = false,
    this.isApp = false,
    this.validator,
    this.height,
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
    final errColor = errorBorderColor ?? theme.colorScheme.error;
    final width = borderWidth ?? 1.2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField2<String>(
          value: value?.isNotEmpty == true ? value : null,
          isExpanded: true,
          style: TextStyle(
            overflow: TextOverflow.ellipsis,
            fontSize: fontSize13,
            color: gBlackColor,
            fontFamily: fontMedium,
          ),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.3.h),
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
            errorBorder: getInputBorder(errColor, width),
            focusedErrorBorder: getInputBorder(errColor, width + 0.3),
            suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (showCheckIcon && value != null && value!.isNotEmpty)
                  Icon(Icons.check, color: gPrimaryColor, size: 3.h),
                Icon(Icons.arrow_drop_down, color: gGreyColor, size: 3.h),
                SizedBox(width: 1.w),
              ],
            ),
          ),
          hint: Text(
            label,
            style: TextStyle(
              fontSize: fontSize12,
              fontFamily: fontBook,
              color: gGreyColor,
            ),
          ),
          buttonStyleData: const ButtonStyleData(
            padding: EdgeInsets.zero,
            width: double.infinity,
          ),
          iconStyleData: const IconStyleData(icon: SizedBox.shrink()),
          dropdownStyleData: DropdownStyleData(
            offset: const Offset(0, -4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: gWhiteColor,
            ),
          ),
          items:  isVendor
              ? items?.map((item) {
            return DropdownMenuItem<String>(
              value: item.vendorName,
              child: Text(
                item.vendorName ?? '',
                style: TextStyle(
                  fontSize: fontSize12,
                  fontFamily: fontMedium,
                  color: gBlackColor,
                ),
              ),
            );
          }).toList()
              : priority
              ?.map((item) => DropdownMenuItem<String>(
            value: item,
            child: Text(
              item,
              style: TextStyle(
                fontSize: fontSize12,
                fontFamily: fontMedium,
                color: gBlackColor,
              ),
            ),
          ))
              .toList(),
          validator: validator ??
                  (val) {
                if (val == null || val.isEmpty) {
                  return 'Please select $label';
                }
                return null;
              },
          onChanged: onChanged,
        ),
      ],
    );
  }
}
