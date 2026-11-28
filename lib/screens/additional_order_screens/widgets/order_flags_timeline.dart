import 'package:flutter/material.dart';
import 'package:gwc_shipping_web/widgets/common_divider.dart';
import 'package:intl/intl.dart';

import '../../../utils/shipping_member_storage.dart';

/// Compact horizontal timeline. All three steps are always visible;
/// a value of 1 is active and any other value is shown in grey.
class OrderUserFlagsTimeline extends StatelessWidget {
  final int? isProgramUser;
  final int? isOrientationUser;
  final int? isFeedbackUser;

  final String? signupDate;
  final String? orientationDate;
  final String? feedbackCallDate;

  final String? grrDate;

  final String? type9BookingDate;

  const OrderUserFlagsTimeline({
    super.key,
    this.isProgramUser,
    this.isOrientationUser,
    this.isFeedbackUser,
    this.signupDate,
    this.orientationDate,
    this.feedbackCallDate,
    this.grrDate,this.type9BookingDate,
  });

  @override
  Widget build(BuildContext context) {
    if ([1, 2].contains(ShippingMemberStorage.doctorAdminValue)) {
      final entries = <_TimelineEntry>[
        _TimelineEntry(
          title: 'Program',
          date: signupDate,
          icon: Icons.auto_awesome_rounded,
          color: const Color(0xFF6657D9),
          isActive: isProgramUser == 1,
        ),
        _TimelineEntry(
          title: 'Orientation',
          date: orientationDate,
          icon: Icons.explore_rounded,
          color: const Color(0xFF12877D),
          isActive: isOrientationUser == 1,
        ),
        _TimelineEntry(
          title: 'GRR Date',
          date: grrDate,
          icon: Icons.calendar_month_rounded,
          color: const Color(0xFF2878C8),
          isActive: grrDate != null &&
              grrDate!.trim().isNotEmpty &&
              grrDate!.trim().toLowerCase() != 'null',
        ),
        _TimelineEntry(
          title: 'Feedback',
          date: feedbackCallDate,
          icon: Icons.forum_rounded,
          color: const Color(0xFFE18A2D),
          isActive: isFeedbackUser == 1,
        ),
        _TimelineEntry(
          title: 'Re - Engage Booking',
          date: type9BookingDate,
          icon: Icons.event_available_rounded,
          color: const Color(0xFF16A085),
          isActive: type9BookingDate != null &&
              type9BookingDate!.trim().isNotEmpty &&
              type9BookingDate!.trim().toLowerCase() != 'null',
        ),
      ];

      // final activeCount = entries.where((entry) => entry.isActive).length;

      return Padding(
        padding: const EdgeInsets.only(top: 7, bottom: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Short centered divider; avoids a full-width line across the card.
            const CommonDivider(verticalMargin: 0),
            const SizedBox(height: 10),
            // Row(
            //   mainAxisSize: MainAxisSize.min,
            //   children: [
            //     Icon(Icons.route_rounded,
            //         size: 13, color: Colors.blueGrey.shade600),
            //     const SizedBox(width: 5),
            //     Text(
            //       'USER JOURNEY',
            //       style: TextStyle(
            //         fontSize: 9,
            //         letterSpacing: .8,
            //         fontWeight: FontWeight.w800,
            //         color: Colors.blueGrey.shade700,
            //       ),
            //     ),
            //     const SizedBox(width: 7),
            //     Container(
            //       padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            //       decoration: BoxDecoration(
            //         color: const Color(0xFF168A80).withAlpha(18),
            //         borderRadius: BorderRadius.circular(10),
            //       ),
            //       child: Text(
            //         '$activeCount ACTIVE',
            //         style: const TextStyle(
            //           fontSize: 8,
            //           fontWeight: FontWeight.w800,
            //           letterSpacing: .25,
            //           color: Color(0xFF168A80),
            //         ),
            //       ),
            //     ),
            //   ],
            // ),
            // const SizedBox(height: 9),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  for (var index = 0; index < entries.length; index++) ...[
                    _TimelineStep(entry: entries[index], index: index),
                    if (index < entries.length - 1)
                      _TimelineConnector(
                        fromActive: entries[index].isActive,
                        toActive: entries[index + 1].isActive,
                        index: index,
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox();
  }
}

class _TimelineStep extends StatelessWidget {
  final _TimelineEntry entry;
  final int index;

  const _TimelineStep({required this.entry, required this.index});

  @override
  Widget build(BuildContext context) {
    final color = entry.isActive ? entry.color : const Color(0xFF9AA3AD);

    String? formatDate(String? value) {
      if (value == null || value.trim().isEmpty || value == 'null') {
        return null;
      }

      try {
        return DateFormat('dd MMM yyyy').format(DateTime.parse(value));
      } catch (_) {
        return value;
      }
    }

    return TweenAnimationBuilder<double>(
      key: ValueKey('${entry.title}-${entry.isActive}'),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + index * 120),
      curve: Curves.easeOutCubic,
      builder: (context, progress, child) => Opacity(
        opacity: progress,
        child: Transform.translate(
          offset: Offset(0, 4 * (1 - progress)),
          child: child,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            width: 27,
            height: 27,
            decoration: BoxDecoration(
              color: color.withAlpha(entry.isActive ? 24 : 14),
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withAlpha(entry.isActive ? 150 : 90),
              ),
            ),
            child: Icon(
              entry.icon,
              size: 13,
              color: color,
            ),
          ),
          const SizedBox(width: 6),
          Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 250),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                  child: Text(entry.title),
                ),
                if (entry.date != null &&
                    entry.date!.trim().isNotEmpty &&
                    entry.date!.trim().toLowerCase() != 'null') ...[
                  const SizedBox(height: 3),
                  Text(
                    formatDate(entry.date) ?? '',
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w500,
                      color: entry.isActive
                          ? const Color(0xFF59636F)
                          : const Color(0xFF9AA3AD),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineConnector extends StatelessWidget {
  final bool fromActive;
  final bool toActive;
  final int index;

  const _TimelineConnector({
    required this.fromActive,
    required this.toActive,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final color = fromActive && toActive
        ? const Color(0xFF168A80).withAlpha(150)
        : const Color(0xFFB8C0C8);

    final isMobile = MediaQuery.sizeOf(context).width < 600;
    final connectorWidth = isMobile ? 20.0 : 30.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: TweenAnimationBuilder<double>(
        key: ValueKey('connector-$index-$fromActive-$toActive'),
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 350 + index * 130),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => Container(
          width: connectorWidth * value,
          height: 2,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

class _TimelineEntry {
  final String title;
  final String? date;
  final IconData icon;
  final Color color;
  final bool isActive;

  const _TimelineEntry({
    required this.title,
    required this.date,
    required this.icon,
    required this.color,
    required this.isActive,
  });
}
