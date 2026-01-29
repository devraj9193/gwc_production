import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';

import '../../../utils/constants.dart';

class OrderTimeline extends StatelessWidget {
  final String? createdAt;
  final String? shippingDeliveryDate;
  final String? approvedDate;
  final String? packedDate;
  final String? dispatchedDate;

  /// true  → Pending list (Created + Shipping + Approved)
  /// false → Full timeline
  final bool isPendingList;

  const OrderTimeline({
    super.key,
    required this.createdAt,
    this.shippingDeliveryDate,
    required this.approvedDate,
    required this.packedDate,
    required this.dispatchedDate,
    this.isPendingList = false,
  });

  // ──────────────────────────────────────────────
  /// Parse API date WITHOUT timezone conversion
  /// Supported formats:
  /// 1) 2026-01-04T19:44:17.000000Z
  /// 2) 22-Oct-2025 10:26 AM
  /// 3) 31/01/2026
  /// 4) 31/01/2026 18:30
  DateTime? _parseApiDate(String? value) {
    if (value == null || value.trim().isEmpty || value == "null") {
      return null;
    }

    final v = value.trim();

    // 🔹 ISO FORMAT
    try {
      return DateTime.parse(v);
    } catch (_) {}

    // 🔹 dd-MMM-yyyy hh:mm a
    try {
      return DateFormat('dd-MMM-yyyy hh:mm a').parse(v);
    } catch (_) {}

    // 🔹 dd/MM/yyyy
    try {
      return DateFormat('dd/MM/yyyy').parse(v);
    } catch (_) {}

    // 🔹 dd/MM/yyyy HH:mm
    try {
      return DateFormat('dd/MM/yyyy HH:mm').parse(v);
    } catch (_) {}

    return null;
  }

  // ──────────────────────────────────────────────
  String _formatDate(String? value) {
    final date = _parseApiDate(value);
    if (date == null) return 'PENDING';

    // If only date is sent → show date only
    if (value!.contains('/') && !value.contains(':')) {
      return DateFormat('dd MMM yyyy').format(date);
    }

    return DateFormat('dd MMM yyyy, hh:mm a').format(date);
  }

  bool _isActive(String? value) {
    return value != null && value.trim().isNotEmpty && value != "null";
  }

  // ──────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final List<Widget> timelineWidgets = [];

    void addStep({
      required IconData icon,
      required String? date,
    }) {
      if (_isActive(date)) {
        if (timelineWidgets.isNotEmpty) {
          timelineWidgets.add(_line(active: true));
        }
        timelineWidgets.add(
          _timelineItem(icon: icon, date: date),
        );
      }
    }

    // 🔥 ORDER MATTERS
    addStep(
      icon: Icons.fiber_manual_record,
      date: createdAt,
    );

    addStep(
      icon: Icons.local_shipping,
      date: shippingDeliveryDate,
    );

    addStep(
      icon: Icons.check_circle_outline,
      date: approvedDate,
    );

    if (!isPendingList) {
      addStep(
        icon: Icons.inventory_2_outlined,
        date: packedDate,
      );

      addStep(
        icon: Icons.local_shipping_outlined,
        date: dispatchedDate,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: timelineWidgets,
    );
  }

  // ──────────────────────────────────────────────
  Widget _timelineItem({
    required IconData icon,
    required String? date,
  }) {
    final bool active = _isActive(date);

    final Color iconColor =
    active ? gPrimaryColor : newLightGreyColor;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 2.h,
          color: iconColor,
        ),
        SizedBox(width: 0.3.w),
        SelectableText(
          _formatDate(date),
          style: TextStyle(
            fontSize: fontSize10,
            fontFamily: fontMedium,
            color: iconColor,
          ),
        ),
      ],
    );
  }

  // ──────────────────────────────────────────────
  Widget _line({required bool active}) {
    return Container(
      height: 2,
      width: 2.w,
      margin: EdgeInsets.symmetric(horizontal: 0.6.w),
      color: active ? gPrimaryColor : newLightGreyColor,
    );
  }
}
