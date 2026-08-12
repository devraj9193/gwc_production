import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/button/button_widget.dart';
import '../../../../controller/model/user_leaves_model/get_user_leaves_model.dart';
import '../../../../controller/providers/leave_provider.dart';
import '../../../../utils/common_utils.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/responsive_helper.dart';
import '../../../../widgets/common_divider.dart';
import '../../../../widgets/common_search_bar.dart';

class LeaveLog extends StatefulWidget {
  final List<Leaves> leaves;
  const LeaveLog({super.key, required this.leaves});

  @override
  State<LeaveLog> createState() => _LeaveLogState();
}

class _LeaveLogState extends State<LeaveLog> {
  final searchController = TextEditingController();
  List<String> statusTabs = ["ALL", "PENDING", "APPROVED", "DECLINED"];

  String selectedStatus = "ALL";
  String searchText = "";

  List<Leaves> getFilteredLeaves(LeaveProvider provider) {
    return provider.userLeaves.where((leave) {
      /// Search
      final matchesSearch = searchText.isEmpty ||
          leave.name!.toLowerCase().contains(searchText.toLowerCase()) ||
          leave.reason!.toLowerCase().contains(searchText.toLowerCase());

      /// Status
      final matchesStatus = selectedStatus == "ALL" ||
          leave.status?.toUpperCase() == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  int getStatusCount(LeaveProvider provider, String tab) {
    if (tab == "ALL") {
      return provider.userLeaves.length;
    }

    return provider.userLeaves
        .where((e) => e.status?.toUpperCase() == tab)
        .length;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    final provider = context.watch<LeaveProvider>();

    final filteredLeaves = getFilteredLeaves(provider);

    return Card(
      color: gWhiteColor,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: borderColor, width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 1.5.w : 3.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Leave Log & Activity",
                    style: TextStyle(
                      fontSize: fontSize16,
                      fontFamily: fontBold,
                      color: gBlackColor,
                    ),
                  ),
                ),

                /// Status Tabs
                if (isDesktop) statusTab(provider, isDesktop),
              ],
            ),
            if (!isDesktop) ...[
              SizedBox(height: 2.h),
              statusTab(provider, isDesktop),
            ],

            const CommonDivider(opacity: 60),

            /// Search + Filter
            CommonSearchBar(
              controller: searchController,
              width: isDesktop ? 20 : 50,
              hintText: "Search applicant or leave title...",
              onChanged: (value) {
                setState(() {
                  searchText = value;
                });
              },
              onClear: () {
                setState(() {
                  searchText = "";
                });
              },
            ),

            /// Leave Cards
            Expanded(
              child: filteredLeaves.isEmpty
                  ? emptyState()
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.only(top: 2.h),
                      itemCount: filteredLeaves.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final leave = filteredLeaves[index];
                        return LeaveLogCard(leave: leave);
                      },
                    ),
            ),

            const CommonDivider(opacity: 60),
            SizedBox(height: 2.h),
            Text(
              "Showing ${filteredLeaves.length} leave applications on page",
              style: TextStyle(
                fontSize: fontSize10,
                fontFamily: fontMedium,
                color: gGreyColor,
              ),
            ),
            SizedBox(height: 1.h),
          ],
        ),
      ),
    );
  }

  statusTab(LeaveProvider provider, bool isDesktop) {
    return Card(
      color: gBgColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(isDesktop ? 12 : 8),
        side: const BorderSide(color: borderColor, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: statusTabs.map((tab) {
            final isSelected = selectedStatus == tab;

            return InkWell(
              onTap: () {
                setState(() {
                  selectedStatus = tab;
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
                margin: const EdgeInsets.symmetric(horizontal: 5),
                decoration: BoxDecoration(
                  color: isSelected ? gWhiteColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(isDesktop ? 10 : 6),
                  border: isSelected ? Border.all(color: borderColor) : null,
                ),
                child: Row(
                  children: [
                    Text(
                      tab,
                      style: TextStyle(
                        fontSize: isSelected ? fontSize11 : fontSize10,
                        fontFamily: fontMedium,
                        color: isSelected ? gBlackColor : gGreyColor,
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      width: 18,
                      height: 18,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? gGreyColor : newLightGreyColor,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        "${getStatusCount(provider, tab)}",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: fontSize08,
                          fontFamily: fontMedium,
                          color: isSelected ? gWhiteColor : gBlackColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget emptyState() {
    return Center(
      child: Container(
        width: 45.w,
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: borderColor.withAlpha(70),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.grey.withAlpha(30),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60,
              height: 60,
              decoration:
                  BoxDecoration(color: borderColor, shape: BoxShape.circle),
              child: Icon(
                Icons.filter_alt_off_outlined,
                size: 4.h,
                color: gGreyColor,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              "No leave requests found",
              style: TextStyle(
                fontSize: fontSize16,
                fontFamily: fontBold,
                color: gBlackColor,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              "There are no results matching the selected filters.\nTry clearing filters to continue.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: fontSize11,
                color: gGreyColor,
                fontFamily: fontBook,
              ),
            ),
            SizedBox(height: 2.h),
            ButtonWidget(
              text: "Clear Filter Constraints",
              onPressed: () {
                setState(() {
                  selectedStatus = "ALL";
                  searchText = "";
                  searchController.clear();
                });
              },
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
              isLoading: false,
              color: gWhiteColor,
              borderClr: borderColor,
              radius: 8,
              textColor: gBlackColor,
            ),
          ],
        ),
      ),
    );
  }
}

class LeaveLogCard extends StatefulWidget {
  final Leaves leave;
  final VoidCallback? onDelete;
  final VoidCallback? onTap;

  const LeaveLogCard(
      {super.key, required this.leave, this.onDelete, this.onTap});

  @override
  State<LeaveLogCard> createState() => _LeaveLogCardState();
}

class _LeaveLogCardState extends State<LeaveLogCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _blinkController;

  Color get statusColor {
    switch ((widget.leave.status ?? "").toLowerCase()) {
      case "pending":
        return Colors.orange;

      case "approved":
        return Colors.green;

      case "declined":
        return Colors.red;

      default:
        return Colors.blueGrey;
    }
  }

  bool get isPending => (widget.leave.status ?? "").toLowerCase() == "pending";

  @override
  void initState() {
    super.initState();

    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _blinkController.dispose();
    super.dispose();
  }

  String formatApiTime(String? time) {
    if (time == null || time.trim().isEmpty) return "--";

    try {
      final parsed = DateFormat("HH:mm:ss").parse(time);

      return DateFormat("hh:mm a").format(parsed);
    } catch (_) {
      return time;
    }
  }

  String calculateDuration(String? startTime, String? endTime) {
    if (startTime == null ||
        endTime == null ||
        startTime.isEmpty ||
        endTime.isEmpty) {
      return "--";
    }

    try {
      final start = DateFormat("HH:mm:ss").parse(startTime);

      final end = DateFormat("HH:mm:ss").parse(endTime);

      final diff = end.difference(start);

      final hours = diff.inHours;
      final minutes = diff.inMinutes % 60;

      return "${hours > 0 ? '$hours Hr ' : ''}"
          "${minutes > 0 ? '$minutes Min' : ''}";
    } catch (_) {
      return "--";
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: widget.onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 1.5.w : 2.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(22),
          border: Border(
            left: BorderSide(color: statusColor, width: 4),
          ),
          boxShadow: [
            BoxShadow(
              color: gBlackColor.withAlpha(10),
              blurRadius: 5,
              offset: const Offset(2, 3),
            ),
          ],
        ),
        child: isDesktop ? _desktopLayout(isDesktop) : _mobileLayout(isDesktop),
      ),
    );

    // return InkWell(
    //   borderRadius: BorderRadius.circular(22),
    //   onTap: widget.onTap,
    //   child: Container(
    //     padding: const EdgeInsets.all(20),
    //     decoration: BoxDecoration(
    //       color: gWhiteColor,
    //       borderRadius: BorderRadius.circular(22),
    //       border: Border(
    //         left: BorderSide(color: statusColor, width: 4),
    //       ),
    //       boxShadow: [
    //         BoxShadow(
    //           color: gBlackColor.withAlpha(10),
    //           blurRadius: 5,
    //           offset: const Offset(2, 3),
    //         ),
    //       ],
    //     ),
    //     child: Row(
    //       children: [
    //         /// Avatar
    //         Container(
    //           width: 48,
    //           height: 48,
    //           decoration: BoxDecoration(
    //             shape: BoxShape.circle,
    //             border: Border.all(
    //               color: statusColor.withAlpha(60),
    //               width: 1.2,
    //             ),
    //             color: statusColor.withAlpha(30),
    //             boxShadow: [
    //               BoxShadow(
    //                 color: statusColor.withAlpha(40),
    //                 blurRadius: 5,
    //                 offset: const Offset(1, 2),
    //               ),
    //             ],
    //           ),
    //           child: Center(
    //             child: Text(
    //               getInitials(widget.leave.name),
    //               style: TextStyle(
    //                 fontSize: fontSize13,
    //                 fontFamily: fontMedium,
    //                 color: statusColor,
    //               ),
    //             ),
    //           ),
    //         ),
    //
    //         SizedBox(width: 1.5.w),
    //
    //         /// Content
    //         Expanded(
    //           child: Column(
    //             crossAxisAlignment: CrossAxisAlignment.start,
    //             children: [
    //               /// Title
    //               Text(
    //                 widget.leave.name ?? '',
    //                 style: TextStyle(
    //                   fontSize: fontSize14,
    //                   fontFamily: fontBold,
    //                   color: gBlackColor,
    //                 ),
    //               ),
    //
    //               SizedBox(height: 0.5.h),
    //
    //               /// Details
    //               if (showLeaveDetails) ...[
    //                 Wrap(
    //                   crossAxisAlignment: WrapCrossAlignment.center,
    //                   spacing: 12,
    //                   runSpacing: 8,
    //                   children: [
    //                     /// DATE OR TIME
    //                     Row(
    //                       mainAxisSize: MainAxisSize.min,
    //                       children: [
    //                         if (isHalfDay) ...[
    //                           Icon(
    //                             Icons.calendar_today_outlined,
    //                             size: 2.h,
    //                             color: Colors.grey.shade600,
    //                           ),
    //                           const SizedBox(width: 5),
    //                           Text(
    //                             DateFormat('dd MMM yyyy').format(DateTime.parse(
    //                                 widget.leave.leaveStartDate ?? '')),
    //                             style: TextStyle(
    //                               fontSize: fontSize10,
    //                               fontFamily: fontBook,
    //                               color: gHintTextColor,
    //                             ),
    //                           ),
    //                           const SizedBox(width: 5),
    //                           Container(
    //                             width: 4,
    //                             height: 4,
    //                             decoration: const BoxDecoration(
    //                               color: newLightGreyColor,
    //                               shape: BoxShape.circle,
    //                             ),
    //                           ),
    //                           const SizedBox(width: 5),
    //                         ],
    //                         Icon(
    //                           isHalfDay
    //                               ? Icons.access_time_outlined
    //                               : Icons.calendar_today_outlined,
    //                           size: 2.h,
    //                           color: Colors.grey.shade600,
    //                         ),
    //                         const SizedBox(width: 5),
    //                         Text(
    //                           isHalfDay
    //                               ? "${formatApiTime(widget.leave.leaveStartTime)} - "
    //                                   "${formatApiTime(widget.leave.leaveEndTime)}"
    //                               : "${DateFormat('dd MMM yyyy').format(DateTime.parse(widget.leave.leaveStartDate ?? ''))} - ${DateFormat('dd MMM yyyy').format(DateTime.parse(widget.leave.leaveEndDate ?? ''))}",
    //                           style: TextStyle(
    //                             fontSize: fontSize10,
    //                             fontFamily: fontBook,
    //                             color: gHintTextColor,
    //                           ),
    //                         ),
    //                       ],
    //                     ),
    //
    //                     Container(
    //                       width: 4,
    //                       height: 4,
    //                       decoration: const BoxDecoration(
    //                         color: newLightGreyColor,
    //                         shape: BoxShape.circle,
    //                       ),
    //                     ),
    //
    //                     /// LEAVE TYPE
    //                     Container(
    //                       padding: const EdgeInsets.symmetric(
    //                         horizontal: 8,
    //                         vertical: 4,
    //                       ),
    //                       decoration: BoxDecoration(
    //                         color: isHalfDay
    //                             ? Colors.orange.withAlpha(20)
    //                             : Colors.blue.withAlpha(20),
    //                         borderRadius: BorderRadius.circular(4),
    //                       ),
    //                       child: Text(
    //                         isHalfDay ? "Half Day" : "Full Day",
    //                         style: TextStyle(
    //                           fontSize: fontSize08,
    //                           fontFamily: fontMedium,
    //                           color: isHalfDay
    //                               ? Colors.orange.shade700
    //                               : Colors.blue.shade700,
    //                         ),
    //                       ),
    //                     ),
    //
    //                     Container(
    //                       width: 4,
    //                       height: 4,
    //                       decoration: const BoxDecoration(
    //                         color: newLightGreyColor,
    //                         shape: BoxShape.circle,
    //                       ),
    //                     ),
    //
    //                     /// DURATION
    //                     Text(
    //                       isHalfDay ? durationText : getLeaveDays(),
    //                       style: TextStyle(
    //                         color: gSecondaryColor,
    //                         fontFamily: fontMedium,
    //                         fontSize: fontSize10,
    //                       ),
    //                     ),
    //                   ],
    //                 ),
    //                 SizedBox(height: 0.5.h),
    //               ],
    //
    //               /// Reason
    //               Card(
    //                 color: borderColor.withAlpha(90),
    //                 elevation: 0,
    //                 shape: RoundedRectangleBorder(
    //                   borderRadius: BorderRadius.circular(12),
    //                   side: BorderSide(color: borderColor, width: 1),
    //                 ),
    //                 child: Padding(
    //                   padding: EdgeInsets.symmetric(
    //                       vertical: 1.5.h, horizontal: 1.5.w),
    //                   child: Text(
    //                     '"${widget.leave.reason}"',
    //                     style: TextStyle(
    //                       color: gHintTextColor,
    //                       fontFamily: fontMedium,
    //                       fontSize: fontSize10,
    //                     ),
    //                   ),
    //                 ),
    //               ),
    //             ],
    //           ),
    //         ),
    //
    //         SizedBox(width: 2.w),
    //
    //         /// Status + Delete
    //         _statusChip(),
    //       ],
    //     ),
    //   ),
    // );
  }

  Widget _desktopLayout(bool isDesktop) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _avatar(isDesktop),
        SizedBox(width: 1.5.w),
        Expanded(child: _content(isDesktop)),
        SizedBox(width: 2.w),
        _statusChip(isDesktop),
      ],
    );
  }

  Widget _mobileLayout(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _avatar(isDesktop),
            const SizedBox(width: 12),
            Expanded(child: _content(isDesktop)),
          ],
        ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerRight,
          child: _statusChip(isDesktop),
        ),
      ],
    );
  }

  Widget _avatar(bool isDesktop) {
    return Container(
      width: isDesktop ? 48 : 35,
      height: isDesktop ? 48 : 35,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: statusColor.withAlpha(60), width: 1.2),
        color: statusColor.withAlpha(30),
      ),
      child: Center(
        child: Text(
          getInitials(widget.leave.name),
          style: TextStyle(
            fontSize: fontSize12,
            fontFamily: fontMedium,
            color: statusColor,
          ),
        ),
      ),
    );
  }

  Widget _content(bool isDesktop) {
    final bool showLeaveDetails = widget.leave.leaveType != null &&
        widget.leave.leaveType.toString().trim().isNotEmpty &&
        widget.leave.leaveType.toString().toLowerCase() != "null";

    final bool isHalfDay = widget.leave.isUserLeave == "0";

    final durationText = calculateDuration(
      widget.leave.leaveStartTime,
      widget.leave.leaveEndTime,
    );

    String getLeaveDays() {
      try {
        final start = DateTime.parse(widget.leave.leaveStartDate ?? '');

        final end = DateTime.parse(widget.leave.leaveEndDate ?? '');

        final days = end.difference(start).inDays + 1;

        return "$days Day${days > 1 ? 's' : ''}";
      } catch (e) {
        return "--";
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// Employee Name
        Text(
          widget.leave.name ?? '',
          style: TextStyle(
            fontSize: fontSize14,
            fontFamily: fontBold,
            color: gBlackColor,
          ),
        ),

        SizedBox(height: 0.5.h),

        /// Leave Details
        if (showLeaveDetails) ...[
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              /// Date / Time
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isHalfDay) ...[
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      DateFormat('dd MMM yyyy').format(
                        DateTime.parse(
                          widget.leave.leaveStartDate ?? '',
                        ),
                      ),
                      style: TextStyle(
                        fontSize: fontSize10,
                        fontFamily: fontBook,
                        color: gHintTextColor,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      width: 4,
                      height: 4,
                      decoration: const BoxDecoration(
                        color: newLightGreyColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                  ],
                  Icon(
                    isHalfDay
                        ? Icons.access_time_outlined
                        : Icons.calendar_today_outlined,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      isHalfDay
                          ? "${formatApiTime(widget.leave.leaveStartTime)} - ${formatApiTime(widget.leave.leaveEndTime)}"
                          : "${DateFormat('dd MMM yyyy').format(DateTime.parse(widget.leave.leaveStartDate ?? ''))} - ${DateFormat('dd MMM yyyy').format(DateTime.parse(widget.leave.leaveEndDate ?? ''))}",
                      style: TextStyle(
                        fontSize: fontSize10,
                        fontFamily: fontBook,
                        color: gHintTextColor,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: newLightGreyColor,
                  shape: BoxShape.circle,
                ),
              ),

              /// Leave Type
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.blue.withAlpha(20),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  widget.leave.leaveType ?? '',
                  style: TextStyle(
                    fontSize: fontSize08,
                    fontFamily: fontMedium,
                    color:Colors.blue.shade700,
                  ),
                ),
              ),
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: newLightGreyColor,
                  shape: BoxShape.circle,
                ),
              ),

              /// Leave Type
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isHalfDay
                      ? Colors.orange.withAlpha(20)
                      : Colors.blue.withAlpha(20),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  isHalfDay ? "Half Day" : "Full Day",
                  style: TextStyle(
                    fontSize: fontSize08,
                    fontFamily: fontMedium,
                    color: isHalfDay
                        ? Colors.orange.shade700
                        : Colors.blue.shade700,
                  ),
                ),
              ),

              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  color: newLightGreyColor,
                  shape: BoxShape.circle,
                ),
              ),

              /// Duration
              Text(
                isHalfDay ? durationText : getLeaveDays(),
                style: TextStyle(
                  color: gSecondaryColor,
                  fontFamily: fontMedium,
                  fontSize: fontSize10,
                ),
              ),
            ],
          ),
          SizedBox(height: 1.h),
        ],

        /// Reason Card
        Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: ResponsiveHelper(context).isDesktop ? 35.w : 75.w,
            ),
            child: Card(
              color: borderColor.withAlpha(90),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: const BorderSide(color: borderColor),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                    vertical: 1.h, horizontal: isDesktop ? 1.w : 2.w),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.format_quote,
                      color: statusColor,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        widget.leave.reason ?? '',
                        style: TextStyle(
                          fontSize: fontSize11,
                          fontFamily: fontMedium,
                          color: gGreyColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _statusChip(bool isDesktop) {
    final color = statusColor;

    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 1.w : 2.w, vertical: 0.81.h),
      decoration: BoxDecoration(
        color: color.withAlpha(20),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: color.withAlpha(50),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// Blink only for Pending
          widget.leave.status == "pending"
              ? FadeTransition(
                  opacity: Tween<double>(begin: .2, end: 1)
                      .animate(_blinkController),
                  child: CircleAvatar(radius: 4, backgroundColor: color),
                )
              : CircleAvatar(radius: 4, backgroundColor: color),

          const SizedBox(width: 8),

          Text(
            widget.leave.status!.toUpperCase(),
            style: TextStyle(
              color: color,
              fontFamily: fontMedium,
              fontSize: fontSize09,
            ),
          ),
        ],
      ),
    );
  }
}
