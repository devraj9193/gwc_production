
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/constants.dart';

class ShippingGrid extends StatelessWidget {
  final List<dynamic> items;
  final Function(String id) onItemTap;
  final Color backgroundColor;
  final Color iconColor;
  final bool showOnlyThirdItem;

  const ShippingGrid({
    super.key,
    required this.items,
    required this.onItemTap,
    required this.backgroundColor,
    required this.iconColor,
    this.showOnlyThirdItem = false,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;

        final visibleItems = showOnlyThirdItem && items.length >= 3
            ? [items[2]]
            : items;

        return GridView.builder(
          padding: EdgeInsets.symmetric(horizontal: 3.w),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: isMobile ? 1.5.w : 1.w,
            mainAxisSpacing: 10,
            mainAxisExtent: isMobile ? 65 : 75,
          ),
          itemCount: visibleItems.length,
          itemBuilder: (context, index) {
            final itemGrid = visibleItems[index];

            return TweenAnimationBuilder<double>(
              key: ValueKey(itemGrid['id']),
              tween: Tween<double>(begin: 0.94, end: 1),
              duration: Duration(milliseconds: 250 + (index * 70)),
              curve: Curves.easeOutCubic,
              builder: (context, scale, child) {
                return Transform.scale(
                  scale: scale,
                  child: child,
                );
              },
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(10),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onItemTap(
                    itemGrid['id'].toString(),
                  ),
                  child: Ink(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 2.w : 1.w,
                      vertical: isMobile ? 1.h : 0.5.h,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: backgroundColor,
                    ),
                    child: isMobile
                        ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          itemGrid['image'],
                          height: 3.h,
                          color: iconColor,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(height: 0.5.h),
                        Expanded(
                          child: Center(
                            child: Text(
                              itemGrid['title'].toString(),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: fontMedium,
                                color: iconColor,
                                fontSize: 9.dp,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          itemGrid['image'],
                          height: 4.h,
                          color: iconColor,
                          fit: BoxFit.contain,
                        ),
                        SizedBox(width: 1.w),
                        Flexible(
                          child: Text(
                            itemGrid['title'].toString(),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: fontMedium,
                              color: iconColor,
                              fontSize: fontSize13,
                            ),
                          ),
                        ),
                      ],
                    ),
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
