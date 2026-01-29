import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/constants.dart';

class ShippingGrid extends StatelessWidget {
  final List<dynamic> items;
  final Function(String id) onItemTap;
  final Color backgroundColor;
  final Color iconColor;
  final bool showOnlyThirdItem; // ✅ New parameter

  const ShippingGrid({
    Key? key,
    required this.items,
    required this.onItemTap,
    required this.backgroundColor,
    required this.iconColor,
    this.showOnlyThirdItem = false, // ✅ Default false
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Adjust number of columns based on screen width
        int crossAxisCount;
        double itemHeight;
        double spacing;

        if (constraints.maxWidth >= 1000) {
          // Desktop
          crossAxisCount = 5;
          itemHeight = 12.h;
          spacing = 2.w;
        } else if (constraints.maxWidth >= 600) {
          // Tablet
          crossAxisCount = 4;
          itemHeight = 11.h;
          spacing = 3.w;
        } else {
          // Mobile
          crossAxisCount = 3;
          itemHeight = 10.h;
          spacing = 4.w;
        }

        // ✅ Filter items based on the flag
        final visibleItems = showOnlyThirdItem && items.length >= 3
            ? [items[2]]
            : items;

        return GridView.builder(
          padding: EdgeInsets.symmetric(horizontal: spacing),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: 10,
            mainAxisExtent: itemHeight,
          ),
          itemCount: visibleItems.length,
          itemBuilder: (context, index) {
            final item = visibleItems[index];
            return GestureDetector(
              onTap: () => onItemTap(item["id"]),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: backgroundColor,
                ),
                child: Center(
                  child: Row(
                    children: [
                      Image.asset(item["image"], height: 5.h, color: iconColor),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: SelectableText(
                          item["title"],
                          style:  TextStyle(
                            fontFamily: "GothamMedium",
                            color: gWhiteColor,
                            fontSize: fontSize13,
                          ),
                          // overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
