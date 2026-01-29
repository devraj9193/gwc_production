import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';

import '../../../../utils/constants.dart';

class UploadStatusSelector extends StatelessWidget {
  final List<String> statuses;
  final String selectedStatus;
  final ValueChanged<String> onStatusSelected;

  const UploadStatusSelector({
    Key? key,
    required this.statuses,
    required this.selectedStatus,
    required this.onStatusSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: statuses.map((status) => Padding(
        padding: EdgeInsets.symmetric(vertical: 2.h,horizontal: 2.w),
        child: GestureDetector(
          onTap: () => onStatusSelected(status),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                  blurRadius: 3,
                  offset: const Offset(2, 3),
                ),
              ],
            ),
            child: Row(
              children: [
                SelectableText(
                  status,
                  style: TextStyle(
                      fontFamily: fontBook,
                      color: gBlackColor,
                      height: 1.5,
                      fontSize: 13.dp,
                  ),
                ),
                const SizedBox(width: 8),
                Radio<String>(
                  value: status,
                  groupValue: selectedStatus,
                  onChanged: (_) => onStatusSelected(status),
                  activeColor: gSecondaryColor,
                ),
              ],
            ),
          ),
        ),
      )).toList(),
    );
  }
}