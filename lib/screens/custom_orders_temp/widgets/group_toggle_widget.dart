import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/constants.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import '../list_tabs/packed_list_view.dart';

class GroupToggleWidget extends StatelessWidget {
  final GroupType selectedGroup;
  final Function(int) onChanged;

  const GroupToggleWidget({
    super.key,
    required this.selectedGroup,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isCourier = selectedGroup == GroupType.courier;

    return Container(
      height: 6.h,
      width: 160,
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: borderColor.withAlpha(
              AlphaHelper.fromOpacity(0.08),
            ),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),

      child: Stack(
        children: [
          /// 🔥 Sliding Background
          AnimatedAlign(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment:
            isCourier ? Alignment.centerLeft : Alignment.centerRight,
            child: Container(
              width: 80,
              height: double.infinity,
              decoration: BoxDecoration(
                color: gSecondaryColor,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),

          /// 🔹 FULL CLICK AREA BUTTONS
          Row(
            children: [
              /// LEFT (Courier)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => onChanged(0),
                  child: Container(
                    alignment: Alignment.center,
                    height: double.infinity, // 🔥 FULL HEIGHT CLICK
                    child: Text(
                      "Courier",
                      style: TextStyle(
                        fontSize:
                        isCourier ? fontSize13 : fontSize12,
                        fontFamily:
                        isCourier ? fontMedium : fontBook,
                        color:
                        isCourier ? gWhiteColor : gHintTextColor,
                      ),
                    ),
                  ),
                ),
              ),

              /// RIGHT (Date)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () => onChanged(1),
                  child: Container(
                    alignment: Alignment.center,
                    height: double.infinity, // 🔥 FULL HEIGHT CLICK
                    child: Text(
                      "Date",
                      style: TextStyle(
                        fontSize:
                        !isCourier ? fontSize13 : fontSize12,
                        fontFamily:
                        !isCourier ? fontMedium : fontBook,
                        color:
                        !isCourier ? gWhiteColor : gHintTextColor,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}