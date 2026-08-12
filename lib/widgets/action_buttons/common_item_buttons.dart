import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';

class CommonItemButtons extends StatelessWidget {
  final VoidCallback? onEdit;
  final VoidCallback? onView;
  final VoidCallback? onStockDetails;
  final VoidCallback? vendorDetails;
  final VoidCallback? vendorRawMaterials;
  final VoidCallback? poDetails;
  final VoidCallback? existingReqDetails;
  final bool switchValue;
  final ValueChanged<bool>? onToggle;
  final Color activeColor;
  final Color inactiveColor;

  const CommonItemButtons({
    super.key,
    this.onEdit,
    this.onView,
    this.onStockDetails,
    this.switchValue = false,
    this.onToggle,
    this.activeColor = gSecondaryColor,
    this.inactiveColor = gGreyColor,
    this.vendorDetails,
    this.poDetails,this.existingReqDetails,
    this.vendorRawMaterials,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (onEdit != null) _icon("Edit",Icons.edit, onEdit),
        if (onStockDetails != null)
          _icon("",Icons.local_shipping_outlined, onStockDetails),
        if (onView != null) _icon("",Icons.remove_red_eye_outlined, onView),
        if (vendorDetails != null)
          _icon(
            "Vendor Details",
            Icons.business_rounded,   // ✅ Best for Vendor / Company
            vendorDetails,
          ),

        if (poDetails != null)
          _icon(
            "PO Details",
            Icons.receipt_long_rounded,  // ✅ Best for Purchase Order / Invoice
            poDetails,
          ),

        if (existingReqDetails != null)
          _icon(
            "Existing Requirements",
            Icons.assignment_turned_in_rounded,  // ✅ Best for Purchase Order / Invoice
            existingReqDetails,
          ),

        if (vendorRawMaterials != null)
          _icon("Vendor Raw Materials",Icons.link, vendorRawMaterials),

        SizedBox(width: 0.2.w),
        if (onToggle != null)
          PillSwitch(
          value: switchValue,
          onChanged: onToggle!,
        ),
      ],
    );
  }

  Widget _icon(String msg,IconData icon, VoidCallback? onTap) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 0.2.w),
      child: Tooltip(
        message: msg,
        child: InkWell(
          onTap: onTap,
          child: Icon(
            icon,
            size: 2.2.h,
            color: activeColor.withAlpha(AlphaHelper.fromOpacity(0.6)),
          ),
        ),
      ),
    );
  }
}

class PillSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const PillSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 1.6.w,
        height: 1.8.h,  
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: value ? gSecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.6)) : Colors.grey.shade300,
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 180),
          alignment:
          value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 10,   // ⬅ reduced
            height: 10,  // ⬅ reduced
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
