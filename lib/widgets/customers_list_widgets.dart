import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';

import '../utils/common_screen_widget.dart';
import '../utils/constants.dart';

String statusText = "";

buildTapCount(String title, int count) {
  return Row(
    // crossAxisAlignment: CrossAxisAlignment.center,
    // mainAxisAlignment: MainAxisAlignment.center,
    children: [
      SelectableText(title),
      SizedBox(width: 0.5.w),
      count == 0
          ? const SizedBox()
          : Container(
              padding: const EdgeInsets.symmetric(horizontal: 6,vertical: 4),
              decoration: BoxDecoration(
                color: kNumberCircleRed,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SelectableText(
                count.toString(),
                style: TextStyle(
                  fontSize: 09.dp,
                  fontFamily: fontMedium,
                  color: gWhiteColor,
                ),
              ),
            ),
    ],
  );
}

String buildStatusText(String status) {
  if (status == "report_upload") {
    return "MR Upload";
  } else if (status == "check_user_reports") {
    return "Check User Reports";
  } else if (status == "meal_plan_completed") {
    return "Meal Plan Completed";
  } else if (status == "shipping_paused") {
    return "Shipment Paused";
  } else if (status == "shipping_packed") {
    return "Shipment Packed";
  } else if (status == "shipping_approved") {
    return "Shipment Approved";
  } else if (status == "shipping_delivered") {
    return "Shipment Delivered";
  } else if (status == "prep_meal_plan_completed") {
    return "Meal Plan Pending";
  } else if (status == 'start_program') {
    return "Start Program";
  } else if (status == "gmg_submitted") {
    return "GMG Submitted";
  } else if (status == "post_appointment_reschedule") {
    return "Post Appointment Reschedule";
  }
  return statusText;
}

Widget buildInfoRow(String label, String value, {bool isDate = false}) {
  return Row(
    children: [
      SelectableText(label, style: AllListText().otherText()),
      SelectableText(value,
          style: isDate
              ? AllListText().pickupScheduledDateText(value)
              : AllListText().subHeadingText()),
    ],
  );
}

String formatPickup(String? date) {
  if (date == null || date.trim().isEmpty || date == "null") {
    return "Pickup schedule date not set";
  }

  try {
    final parsedDate = DateFormat("yyyy-MM-dd HH:mm:ss").parse(date);
    return DateFormat('dd/MM/yyyy').format(parsedDate);
  } catch (e) {
    debugPrint("❌ Error parsing pickup date: $date → $e");
    return "Pickup schedule date not set";
  }
}

String formatDateTime(String? dateStr) {
  if (dateStr == null) return '';
  final date = DateTime.parse(dateStr);
  return "${DateFormat('dd MMM yyyy').format(date)}, ${DateFormat('hh : mm aa').format(date)}";
}
