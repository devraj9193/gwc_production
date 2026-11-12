import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:marquee/marquee.dart';
import 'package:provider/provider.dart';

import '../../../../controller/providers/leave_provider.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/responsive_helper.dart';
import '../../../../widgets/loading_indicator.dart';

class LeaveStatusBanner extends StatefulWidget {
  const LeaveStatusBanner({super.key});

  @override
  State<LeaveStatusBanner> createState() => _LeaveStatusBannerState();
}

class _LeaveStatusBannerState extends State<LeaveStatusBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -.35),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutBack,
      ),
    );

    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<LeaveProvider>();

      if (provider.approvedLeaves.isEmpty) {
        await provider.fetchUserLeaves(context);
      }

      if (provider.usersList.isEmpty) {
        await provider.fetchUserList(context);
      }
    });
  }

  bool isTodayOrTomorrow(DateTime date) {
    final now = DateTime.now();

    final today = DateTime(
      now.year,
      now.month,
      now.day,
    );

    final tomorrow = today.add(
      const Duration(days: 1),
    );

    final current = DateTime(
      date.year,
      date.month,
      date.day,
    );

    return current == today || current == tomorrow;
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    final provider = context.watch<LeaveProvider>();

    if (provider.isLoading(LeaveType.getLeaves) ||
        provider.isLoading(LeaveType.getUsers)) {
      return const LoadingIndicator();
    }

    final approvedLeaves = provider.approvedLeaves.where((e) {
      final date = DateTime.tryParse(
        e.leaveStartDate ?? "",
      );

      if (date == null) {
        return false;
      }

      return isTodayOrTomorrow(date);
    }).toList();

    if (approvedLeaves.isEmpty) {
      return const SizedBox.shrink();
    }

    final leaveNames = approvedLeaves.map((e) => e.name ?? "").toSet();

    final availableUsers = provider.usersList
        .where((e) => !leaveNames.contains(e.userName))
        .map((e) => e.userName ?? "")
        .toList();

    final leaveText = approvedLeaves.map((e) {
      final date = DateTime.parse(e.leaveStartDate!);

      final label =
          DateUtils.isSameDay(date, DateTime.now()) ? "Today" : "Tomorrow";

      return "${e.name} ($label)";
    }).join("   •   ");

    final availableText = availableUsers.join("   •   ");

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _animationController,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: isDesktop ?0 : 1.h),
          child: SizedBox(
            width: isDesktop ? MediaQuery.of(context).size.width * .45 : double.maxFinite,
            height: 40,
            child: Container(
              decoration: BoxDecoration(
                color: gWhiteColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xffE8E8E8),
                ),
                boxShadow: [
                  BoxShadow(
                    color: gBlackColor.withAlpha(15),
                    blurRadius: 3,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  /// Leave Users
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: const BoxDecoration(
                      border: Border(
                        right: BorderSide(
                          color: Color(0xffECECEC),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: gSecondaryColor.withAlpha(18),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.home_outlined,
                            color: gSecondaryColor,
                            size: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          leaveText,
                          style: TextStyle(
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// Available Users
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: Colors.green.withAlpha(18),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.people_alt_outlined,
                              color: Colors.green,
                              size: 14,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Marquee(
                              text: availableText,
                              blankSpace: 50,
                              velocity: 28,
                              pauseAfterRound: const Duration(seconds: 1),
                              style: TextStyle(
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
