import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:gwc_shipping_web/utils/constants.dart';
import 'package:intl/intl.dart';
import '../../controller/model/shipping_orders_model/order_lists_model.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/common_tooltip_widget.dart';

List shippingDetail = [
  {
    "title": "Mainfest",
    "image": "assets/images/Group 3007.png",
    "id": "1",
  },
  {
    "title": "Labels",
    "image": "assets/images/Group 3009.png",
    "id": "2",
  },
  {
    "title": "Welcome Letter",
    "image": "assets/images/Group 3009.png",
    "id": "3",
  }
];

class CommonProfileTileWidget extends StatelessWidget {
  final String? title;
  final String? subTitle;
  final String? status;
  final String? address2;
  final String? city;
  final String? state;
  final String? country;
  final String? pinCode;
  final List<Orders> order;
  final bool showJain;
  final bool showRepeat;
  final bool showDispatch;
  final bool showPriority;
  final bool showAddressNo;

  const CommonProfileTileWidget({
    Key? key,
    this.title,
    this.subTitle,
    this.status,
    this.address2,
    this.city,
    this.state,
    this.country,
    this.pinCode,
    this.showJain = false,
    this.showRepeat = false,
    this.showDispatch = false,
    this.showPriority = false,
    this.showAddressNo = false,
    required this.order,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final orders = order.isNotEmpty ? order.first : null;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 3.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTitleSubTitle(),
          SizedBox(height: 1.h),
          _buildStatus(),
          if (_hasBadges()) ...[
            SizedBox(height: 1.h),
            _buildBadges(),
          ],
          SizedBox(height: 1.h),
          _buildAddress(),
          if(order.isNotEmpty)...[
            SizedBox(height: 1.h),
            if (orders?.courierName != null && orders?.courierName != "null")
              Row(
                children: [
                  SelectableText("Courier Name : ", style: AllListText().otherText()),
                  SelectableText(orders?.courierName ?? '', style: AllListText().subHeadingText()),
                ],
              ),
            SizedBox(height: 1.h),
            Row(
              children: [
                SelectableText("Pickup Scheduled On : ",
                    style: AllListText().otherText()),
                SelectableText(
                  (orders?.pickupScheduledDate == null ||
                      orders?.pickupScheduledDate == "null")
                      ? "Courier not assigned"
                      : DateFormat('dd MMM yyyy').format(
                      DateFormat("yyyy-MM-dd hh:mm:ss")
                          .parse(orders?.pickupScheduledDate ?? '')),
                  style: AllListText()
                      .pickupScheduledDateText(orders?.pickupScheduledDate ?? ''),
                ),
              ],
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildTitleSubTitle() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(title ?? '', style: AllListText().otherText()),
        Expanded(
          child: HtmlWidget(
            subTitle ?? '',
            textStyle: AllListText().subHeadingText(),
          ),
        ),
      ],
    );
  }

  Widget _buildStatus() {
    final value = _statusText(status ?? '');
    return Row(
      children: [
        SelectableText("Status : ", style: AllListText().otherText()),
        SelectableText(value, style: AllListText().deliveryDateText(value)),
      ],
    );
  }

  bool _hasBadges() => showJain || showRepeat || showDispatch || showPriority;

  Widget _buildBadges() {
    return Wrap(
      spacing: 2.w,
      runSpacing: 1.h,
      children: [
        if (showJain) _badgeText('JAIN CUSTOMER'),
        if (showRepeat) _repeatIcon(),
        if (showDispatch) _dispatchBadge(),
        if (showPriority) _badgeText('PRIORITY'),
      ],
    );
  }

  Widget _buildAddress() {
    final addressParts = <String>[];

    // if (showAddressNo && (address2?.isNotEmpty ?? false)) {
    //   addressParts.add(address2!);
    // }

    if (city?.isNotEmpty ?? false) addressParts.add(city!);
    if (state?.isNotEmpty ?? false) addressParts.add(state!);
    if (country?.isNotEmpty ?? false) addressParts.add(country!);

    final address = addressParts.join(', ');
    final fullAddress = '$address${pinCode != null ? ' - $pinCode' : ''}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText("Address : ", style: AllListText().otherText()),
        Expanded(
          child: HtmlWidget(
            fullAddress,
            textStyle: AllListText().subHeadingText(),
          ),
        ),
      ],
    );
  }

  String _statusText(String status) {
    switch (status) {
      case "report_upload":
        return "MR Upload";
      case "check_user_reports":
        return "Check User Reports";
      case "meal_plan_completed":
        return "Meal Plan Completed";
      case "shipping_paused":
        return "Shipment Paused";
      case "shipping_packed":
        return "Shipment Packed";
      case "shipping_approved":
        return "Shipment Approved";
      case "shipping_delivered":
        return "Shipment Delivered";
      case "prep_meal_plan_completed":
        return "Meal Plan Pending";
      case "start_program":
        return "Start Program";
      case "gmg_submitted":
        return "GMG Submitted";
      case "post_appointment_reschedule":
        return "Post Appointment Reschedule";
      default:
        return status;
    }
  }

  Widget _badgeText(String text) => SelectableText(
        text,
        style: TextStyle(
          fontFamily: fontMedium,
          color: gSecondaryColor,
          fontSize: fontSize10,
        ),
      );

  Widget _repeatIcon() => CommonTooltipWidget(
        message: 'Repeat Customer',
        isImage: true,
        assetPath: 'assets/images/loop.png',
        size: 3.h,
      );

  Widget _dispatchBadge() => Container(
        padding: const EdgeInsets.all(5),
        margin: EdgeInsets.only(bottom: 1.h),
        decoration: BoxDecoration(
          color: gWhiteColor,
          border: Border.all(
            color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.4)),
          ),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle, color: gPrimaryColor, size: 2.h),
            SizedBox(width: 1.w),
            SelectableText(
              "Approved",
              style: TextStyle(
                fontFamily: fontBook,
                color: newBlackColor,
                fontSize: fontSize10,
              ),
            ),
          ],
        ),
      );
}
