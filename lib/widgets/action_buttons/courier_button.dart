
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/responsive_helper.dart';
import 'package:gwc_shipping_web/widgets/loading_indicator.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/button/common_circle_icon_button.dart';
import '../../../controller/providers/ship_rocket_orders_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../common_dialog.dart';
import '../common_empty_state.dart';

class CourierButton extends StatelessWidget {
  final String pinCode;
  final double weight;

  const CourierButton({
    Key? key,
    required this.pinCode,
    required this.weight,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CommonCircleIconButton(
      icon: Icons.local_shipping_outlined,
      tooltip: 'Courier Partner',
      onTap: () => _showCourierDialog(context),
    );
  }

  void _showCourierDialog(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    debugPrint('Total Weight: $weight');
    debugPrint('Total Pin Code: $pinCode');

    final provider = Provider.of<ShipRocketOrdersProvider>(
      context,
      listen: false,
    );

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return FutureBuilder(
          future: provider.fetchCourier(
            context: dialogContext,
            pinCode: pinCode,
            weight: weight,
          ),
          builder: (context, snapshot) {
            return Consumer<ShipRocketOrdersProvider>(
              builder: (context, courierProvider, _) {
                final isLoading = courierProvider.isCourierPacking;
                final couriers = courierProvider.couriers;

                return CommonDialog(
                  title: 'Available Courier Partners',
                  width: isDesktop ?  50 : 100,
                  radius: 14,
                  centerTitle: false,
                  isButtons: false,
                  onSecondaryPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  content: SizedBox(
                    width: double.infinity,
                    child: _buildCourierContent(
                      isLoading: isLoading,
                      couriers: couriers,
                      isDesktop: isDesktop,
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildCourierContent({
    required bool isLoading,
    required List<dynamic> couriers,
    required bool isDesktop,
  }) {
    if (isLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 5.h),
        child: const LoadingIndicator(),
      );
    }

    if (couriers.isEmpty) {
      return SizedBox(
        height: isDesktop? 70.h : 50.h,
        child: const CommonEmptyState(
          title: 'No Couriers Available',
          message:
          'No courier partners are available for this PIN code. Please try again later.',
          icon: Icons.local_shipping_outlined,
        ),
      );
    }

    // Preserve the existing behavior: display the first,
    // recommended courier only.
    final courier = couriers.first;

    return Container(
      padding: EdgeInsets.all(isDesktop ? 1.2.w : 3.w),
      margin: EdgeInsets.only(bottom: 3.h),
      decoration: BoxDecoration(
        color: gBgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: gPrimaryColor.withAlpha(
            AlphaHelper.fromOpacity(0.25),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: isDesktop ? 4.5.h : 12.w,
                height: isDesktop ? 4.5.h : 12.w,
                decoration: BoxDecoration(
                  color: gPrimaryColor.withAlpha(
                    AlphaHelper.fromOpacity(0.10),
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.local_shipping_outlined,
                  color: gPrimaryColor,
                  size: isDesktop ? 2.5.h : 6.w,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      courier.courierName ?? 'Unknown Courier',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: fontMedium,
                        fontSize: fontSize13,
                        color: gBlackColor,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.w,
                        vertical: 0.6.h,
                      ),
                      decoration: BoxDecoration(
                        color: gPrimaryColor.withAlpha(
                          AlphaHelper.fromOpacity(0.12),
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_rounded,
                            size: 1.5.h,
                            color: gPrimaryColor,
                          ),
                          SizedBox(width: 1.w),
                          Text(
                            'Recommended',
                            style: TextStyle(
                              fontFamily: fontMedium,
                              fontSize: fontSize10,
                              color: gPrimaryColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          const Divider(height: 1),
          SizedBox(height: 1.8.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 2.h,
                color: gHintTextColor,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estimated delivery',
                      style: TextStyle(
                        fontFamily: fontBook,
                        fontSize: fontSize10,
                        color: gHintTextColor,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      '${courier.estimatedDeliveryDays ?? '-'} days',
                      style: TextStyle(
                        fontFamily: fontMedium,
                        fontSize: fontSize12,
                        color: gBlackColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
