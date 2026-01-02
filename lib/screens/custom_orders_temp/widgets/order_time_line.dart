import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/constants.dart';
import 'package:intl/intl.dart';

class OrderTimeline extends StatelessWidget {
  final String? createdAt;
  final String? approvedDate;
  final String? packedDate;
  final String? dispatchedDate;

  /// true  → Pending list (Created + Approved only)
  /// false → Full timeline
  final bool? isPendingList;

  const OrderTimeline({
    super.key,
    required this.createdAt,
    required this.approvedDate,
    required this.packedDate,
    required this.dispatchedDate,
    this.isPendingList = false,
  });

  // ──────────────────────────────────────────────
  DateTime? _parseApiDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    try {
      if (value.contains('T')) {
        return DateTime.parse(value).toLocal();
      }
      return DateFormat('yyyy-MM-dd HH:mm:ss').parse(value);
    } catch (_) {
      return null;
    }
  }

  String _formatDate(String? value) {
    final date = _parseApiDate(value);
    if (date == null) return 'Pending';

    return DateFormat('dd MMM yyyy, hh:mm a')
        .format(date)
        .toUpperCase();
  }

  bool _isActive(String? value) =>
      value != null && value != "null" && value.trim().isNotEmpty;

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
          timelineWidgets.add(
            _line(active: true),
          );
        }
        timelineWidgets.add(
          _timelineItem(icon: icon, date: date),
        );
      }
    }

    // Always check in order
    addStep(
      icon: Icons.fiber_manual_record,
      date: createdAt,
    );

    addStep(
      icon: Icons.check_circle_outline,
      date: approvedDate,
    );

    if (!isPendingList!) {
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

    return Row(crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 2.h,
          color: iconColor,
        ),
        SizedBox(width: 0.2.w),
        Text(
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
