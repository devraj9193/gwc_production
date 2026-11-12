import 'package:flutter/material.dart';

import '../../../utils/constants.dart';

class CommonEmptyYearState extends StatelessWidget {
  final int year;
  final String? message;

  const CommonEmptyYearState({super.key, required this.year, this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(
              begin: .75,
              end: 1,
            ),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) {
              return Transform.scale(
                scale: scale,
                child: child,
              );
            },
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: gSecondaryColor.withAlpha(12),
                border: Border.all(
                  color: gSecondaryColor.withAlpha(25),
                ),
              ),
              child: Icon(
                Icons.bar_chart_rounded,
                size: 32,
                color: gSecondaryColor.withAlpha(170),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'No data for $year',
            style: TextStyle(
              fontSize: 14,
              fontFamily: fontBold,
              color: gBlackColor,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            message ?? 'There are no orders recorded for this year.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontFamily: fontBook,
              color: gHintTextColor,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: gBgColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  size: 14,
                  color: gSecondaryColor,
                ),
                const SizedBox(width: 6),
                Text(
                  'Choose another year',
                  style: TextStyle(
                    fontSize: 10,
                    fontFamily: fontMedium,
                    color: gSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
