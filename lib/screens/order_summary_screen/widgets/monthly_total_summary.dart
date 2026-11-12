import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/constants.dart';
import '../../../utils/shipping_member_storage.dart';

class MonthlyTotalSummary extends StatelessWidget {
  final double totalAmount;
  final int totalOrders;
  final int totalItems;

  // Optional
  final int? totalUsers;

  const MonthlyTotalSummary({
    super.key,
    required this.totalAmount,
    required this.totalOrders,
    required this.totalItems,
    this.totalUsers,
  });

  String _formatAmount(double amount) {
    return "₹${amount.toStringAsFixed(2)}";
  }

  @override
  Widget build(BuildContext context) {
    final bool isAnita = ShippingMemberStorage.isAnitaUser;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 1.2.w,
        vertical: 0.8.h,
      ),
      decoration: BoxDecoration(
        color: gSecondaryColor.withAlpha(18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: gSecondaryColor.withAlpha(50),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isAnita) ...[
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 2.2.h,
              color: gSecondaryColor,
            ),

            SizedBox(width: 0.6.w),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Total',
                  style: TextStyle(
                    fontSize: fontSize09,
                    fontFamily: fontMedium,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  _formatAmount(totalAmount),
                  style: TextStyle(
                    fontSize: fontSize13,
                    fontFamily: fontBold,
                    color: gSecondaryColor,
                  ),
                ),
              ],
            ),

            SizedBox(width: 1.w),
            _divider(),
            SizedBox(width: 1.w),
          ],

          // ========================================================
          // ORDERS
          // ========================================================

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Orders',
                style: TextStyle(
                  fontSize: fontSize09,
                  fontFamily: fontMedium,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                '$totalOrders',
                style: TextStyle(
                  fontSize: fontSize12,
                  fontFamily: fontBold,
                  color: gBlackColor,
                ),
              ),
            ],
          ),

          SizedBox(width: 1.w),

          _divider(),

          SizedBox(width: 1.w),

          // ========================================================
          // ITEMS
          // ========================================================

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Items',
                style: TextStyle(
                  fontSize: fontSize09,
                  fontFamily: fontMedium,
                  color: Colors.grey.shade600,
                ),
              ),
              Text(
                '$totalItems',
                style: TextStyle(
                  fontSize: fontSize12,
                  fontFamily: fontBold,
                  color: gBlackColor,
                ),
              ),
            ],
          ),

          // ========================================================
          // USERS - ONLY WHEN PROVIDED
          // ========================================================

          if (totalUsers != null) ...[
            SizedBox(width: 1.w),

            _divider(),

            SizedBox(width: 1.w),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Users',
                  style: TextStyle(
                    fontSize: fontSize09,
                    fontFamily: fontMedium,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  '$totalUsers',
                  style: TextStyle(
                    fontSize: fontSize12,
                    fontFamily: fontBold,
                    color: gBlackColor,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ==============================================================
  // DIVIDER
  // ==============================================================

  Widget _divider() {
    return Container(
      height: 3.h,
      width: 1,
      color: Colors.grey.withAlpha(60),
    );
  }
}