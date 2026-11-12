import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/button/pack_action_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/model/shipping_orders_model/order_lists_model.dart';
import '../../../controller/providers/order_lists_provider.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/providers/shipping_orders_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/dialog_helper.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/common_card.dart';
import '../../../widgets/common_empty_state.dart';
import '../../../widgets/custom_tag_icon.dart';
import '../../custom_orders_temp/widgets/order_time_line.dart';
import '../../summary_screens/summary_screen.dart';
import '../common_screen/address_popup.dart';
import '../common_screen/packed_details_dialog.dart';

class PendingTab extends StatefulWidget {
  final String? tapIndex;
  final UserDetails? userDetails;
  final List<PendingList> pendingList;

  const PendingTab({
    Key? key,
    required this.pendingList,
    this.userDetails,
    this.tapIndex,
  }) : super(key: key);

  @override
  State<PendingTab> createState() => _PendingTabState();
}

class _PendingTabState extends State<PendingTab>
    with SingleTickerProviderStateMixin {
  late AnimationController _pageController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _pageController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 650));

    _fadeAnimation =
        CurvedAnimation(parent: _pageController, curve: Curves.easeOutCubic);

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.025), end: Offset.zero).animate(
      CurvedAnimation(parent: _pageController, curve: Curves.easeOutCubic),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _pageController.forward();
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  DateTime? getToBePackedDate(PendingList item) {
    final deliveryDateStr = item.patient?.shippingDeliveryDate;
    final updatedAtStr = item.patient?.updatedAt;

    if (deliveryDateStr == null || deliveryDateStr.isEmpty) {
      return null;
    }

    try {
      final deliveryDate = DateFormat("dd/MM/yyyy").parse(deliveryDateStr);

      final etd = int.tryParse(item.patient?.estimatedDeliveryDays ?? '0') ?? 0;

      DateTime packedDate = deliveryDate.subtract(Duration(days: etd));

      // If updatedAt == packedDate → add 1 day
      if (updatedAtStr != null && updatedAtStr.isNotEmpty) {
        final updatedAt = DateTime.parse(updatedAtStr);

        final isSameDay = updatedAt.year == packedDate.year &&
            updatedAt.month == packedDate.month &&
            updatedAt.day == packedDate.day;

        if (isSameDay) {
          packedDate = packedDate.add(const Duration(days: 1));
        }
      }

      // Sunday → Saturday
      if (packedDate.weekday == DateTime.sunday) {
        packedDate = packedDate.subtract(const Duration(days: 1));
      }

      return packedDate;
    } catch (_) {
      return null;
    }
  }

  /// EMPTY WIDGET
  String get _tabName {
    switch (widget.tapIndex) {
      case '0':
        return 'approved';
      case '1':
        return 'paused';
      default:
        return 'pending';
    }
  }

  String get _initialEmptyTitle {
    switch (widget.tapIndex) {
      case '0':
        return 'No Approved Orders';
      case '1':
        return 'No Paused Orders';
      default:
        return 'No Pending Orders';
    }
  }

  String get _initialEmptyMessage {
    switch (widget.tapIndex) {
      case '0':
        return 'There are no approved orders available right now.';
      case '1':
        return 'There are no paused orders available right now.';
      default:
        return 'There are no pending orders available right now.';
    }
  }

  Widget _buildEmptyState({required bool isFilterEmpty}) {
    if (isFilterEmpty) {
      return CommonEmptyState(
        title: 'No Matching Orders',
        message:
            'No $_tabName orders match your current search or date filter. '
            'Please change or clear your filters and try again.',
        icon: Icons.search_off_rounded,
      );
    }

    return CommonEmptyState(
      title: _initialEmptyTitle,
      message: _initialEmptyMessage,
      icon: Icons.inventory_2_outlined,
    );
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider =
        Provider.of<SearchFilterProvider<PendingList>>(context);

    List<PendingList> filteredList = widget.pendingList.where((item) {
      final name = item.patient?.user?.name?.toLowerCase() ?? '';

      final search = searchProvider.searchText.toLowerCase();

      final matchesSearch = name.contains(search);

      final packedDate = getToBePackedDate(item);

      final matchesDate = searchProvider.selectedDate == null
          ? true
          : packedDate != null &&
              DateFormat('dd/MM/yyyy').format(packedDate) ==
                  DateFormat('dd/MM/yyyy').format(searchProvider.selectedDate!);

      return matchesSearch && matchesDate;
    }).toList();

    // ============================================================
    // SORT
    // ============================================================

    filteredList.sort((a, b) {
      final dateA = a.patient?.shippingDeliveryDate;

      final dateB = b.patient?.shippingDeliveryDate;

      if (dateA == null || dateA.isEmpty) {
        return 1;
      }

      if (dateB == null || dateB.isEmpty) {
        return -1;
      }

      try {
        return DateFormat("dd/MM/yyyy")
            .parse(dateA)
            .compareTo(DateFormat("dd/MM/yyyy").parse(dateB));
      } catch (_) {
        return 0;
      }
    });

    if (widget.pendingList.isEmpty) {
      return _buildEmptyState(isFilterEmpty: false);
    }

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Column(
          children: [
            SearchFilterBar<PendingList>(
              provider: searchProvider,
              isPending: true,
              isOnSummary: () {
                NavigationHelper.push(
                  context,
                  const SummaryScreen(),
                );
              },
            ),
            Expanded(
              child: filteredList.isEmpty
                  ? _buildEmptyState(isFilterEmpty: true)
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.only(
                        top: 1.2.h,
                        bottom: 3.h,
                      ),
                      child: buildGroupedList(
                        filteredList,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // GROUPED LIST
  // ============================================================

  Widget buildGroupedList(
    List<PendingList> list,
  ) {
    // ============================================================
    // PRIORITY
    // ============================================================

    final priorityItems = list.where((item) {
      return item.userLabelId != null &&
          item.userLabelId!.isNotEmpty &&
          item.userLabelId != "null";
    }).toList();

    // ============================================================
    // NORMAL
    // ============================================================

    final normalItems = list.where((item) {
      return item.userLabelId == null ||
          item.userLabelId!.isEmpty ||
          item.userLabelId == "null";
    }).toList();

    // ============================================================
    // GROUP BY DATE
    // ============================================================

    final Map<String, List<PendingList>> grouped = {};

    for (final item in normalItems) {
      final packedDate = getToBePackedDate(item);

      if (packedDate == null) {
        continue;
      }

      final dateKey = DateFormat("dd MMM yyyy").format(packedDate);

      grouped
          .putIfAbsent(
            dateKey,
            () => [],
          )
          .add(item);
    }

    // ============================================================
    // SORT GROUPS
    // ============================================================

    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) {
        final d1 = DateFormat("dd MMM yyyy").parse(a.key);

        final d2 = DateFormat("dd MMM yyyy").parse(b.key);

        return d1.compareTo(d2);
      });

    if (priorityItems.isEmpty && sortedEntries.isEmpty) {
      return const CommonEmptyState(
        title: "No pending orders",
        message: "There are no pending orders available.",
        icon: Icons.inventory_2_outlined,
      );
    }

    return Column(
      children: [
        // ========================================================
        // PRIORITY
        // ========================================================

        if (priorityItems.isNotEmpty)
          _buildPrioritySection(
            priorityItems,
          ),

        // ========================================================
        // NORMAL GROUPS
        // ========================================================

        ...sortedEntries.asMap().entries.map(
          (entry) {
            return _buildDateGroup(
              groupIndex: entry.key,
              date: entry.value.key,
              items: entry.value.value,
            );
          },
        ),
      ],
    );
  }

  // ============================================================
  // DATE GROUP
  // ============================================================

  Widget _buildDateGroup({
    required int groupIndex,
    required String date,
    required List<PendingList> items,
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(
        milliseconds: 400 + (groupIndex * 80),
      ),
      curve: Curves.easeOutCubic,
      tween: Tween(
        begin: 0,
        end: 1,
      ),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
              0,
              15 * (1 - value),
            ),
            child: child,
          ),
        );
      },
      child: Container(
        // ========================================================
        // ONE GROUP CONTAINER
        // ========================================================

        margin: EdgeInsets.only(
          left: 1.2.w,
          right: 1.2.w,
          bottom: 1.8.h,
        ),
        padding: EdgeInsets.fromLTRB(
          0.8.w,
          1.1.h,
          0.8.w,
          1.0.h,
        ),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFE8EDF2),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: gBlackColor.withAlpha(
                AlphaHelper.fromOpacity(
                  0.025,
                ),
              ),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ====================================================
            // SIMPLE DATE HEADER
            // NO CONTAINER
            // ====================================================

            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 0.6.w,
                vertical: 0.3.h,
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFF39AFC0).withAlpha(
                        AlphaHelper.fromOpacity(
                          0.10,
                        ),
                      ),
                      borderRadius: BorderRadius.circular(
                        9,
                      ),
                    ),
                    child: const Icon(
                      Icons.calendar_month_rounded,
                      color: Color(0xFF249AAC),
                      size: 17,
                    ),
                  ),

                  SizedBox(width: 0.7.w),

                  Expanded(
                    child: Text(
                      date,
                      style: TextStyle(
                        fontSize: fontSize11,
                        fontFamily: fontMedium,
                        color: const Color(
                          0xFF249AAC,
                        ),
                      ),
                    ),
                  ),

                  // COUNT
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 0.7.w,
                      vertical: 0.4.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(
                        0xFF39AFC0,
                      ).withAlpha(
                        AlphaHelper.fromOpacity(
                          0.10,
                        ),
                      ),
                      borderRadius: BorderRadius.circular(
                        20,
                      ),
                    ),
                    child: Text(
                      "${items.length} ${items.length == 1 ? 'Order' : 'Orders'}",
                      style: TextStyle(
                        fontSize: fontSize08,
                        fontFamily: fontMedium,
                        color: const Color(
                          0xFF249AAC,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 0.8.h),

            // ====================================================
            // ITEMS
            // ====================================================

            ...items.asMap().entries.map(
              (entry) {
                return _buildAnimatedItem(
                  data: entry.value,
                  index: entry.key,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ANIMATED ITEM
  // ============================================================

  Widget _buildAnimatedItem({
    required PendingList data,
    required int index,
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(
        milliseconds: 300 + (index * 70),
      ),
      curve: Curves.easeOutCubic,
      tween: Tween(
        begin: 0,
        end: 1,
      ),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
              12 * (1 - value),
              4 * (1 - value),
            ),
            child: child,
          ),
        );
      },
      child: buildMainView(data),
    );
  }

  // ============================================================
  // MAIN ITEM
  // ============================================================

  Widget buildMainView(
    PendingList data, {
    bool isPriority = false,
  }) {
    final bool priority = data.userLabelId != null &&
        data.userLabelId!.isNotEmpty &&
        data.userLabelId != "null";

    return _PendingOrderItem(
      isPriority: priority,
      onTap: () {
        context.read<OrderListsProvider>().setSelectedItem(
              id: data.id.toString(),
              tabIndex: widget.tapIndex.toString(),
            );

        NavigationHelper.goReplace(
          context,
          '/shipping-details?id=${data.id}&tab=${widget.tapIndex}',
        );
      },
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 0.8.w,
          vertical: 1.0.h,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // ==================================================
            // CUSTOMER
            // ==================================================

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --------------------------------------------
                  // NAME
                  // --------------------------------------------

                  Row(
                    children: [
                      Flexible(
                        child: SelectableText(
                          data.patient?.user?.name ?? '',
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: fontSize12,
                            color: gBlackColor,
                            fontFamily: fontMedium,
                          ),
                        ),
                      ),
                      if (data.isJain == "1") ...[
                        SizedBox(
                          width: 0.45.w,
                        ),
                        const CustomerTagIcon(
                          icon: Icons.eco_outlined,
                          tooltip: "Jain Customer",
                        ),
                      ],
                      if (priority) ...[
                        SizedBox(
                          width: 0.45.w,
                        ),
                        const CustomerTagIcon(
                          icon: Icons.priority_high,
                          tooltip: "Priority",
                        ),
                      ],
                    ],
                  ),

                  SizedBox(
                    height: 0.35.h,
                  ),

                  // --------------------------------------------
                  // LOCATION
                  // --------------------------------------------

                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: gHintTextColor,
                      ),
                      SizedBox(
                        width: 0.25.w,
                      ),
                      Flexible(
                        child: SelectableText(
                          "${data.patient?.city ?? ''}, "
                          "${data.patient?.state ?? ''}",
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: fontSize09,
                            color: gHintTextColor,
                            fontFamily: fontBook,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(
                    height: 0.65.h,
                  ),

                  // --------------------------------------------
                  // TIMELINE
                  // --------------------------------------------

                  OrderTimeline(
                    createdAt: data.patient?.updatedAt,
                    shippingDeliveryDate: data.patient?.shippingDeliveryDate,
                    approvedDate: "",
                    packedDate: "",
                    dispatchedDate: "",
                    isPendingList: true,
                  ),
                ],
              ),
            ),

            SizedBox(width: 1.w),

            // ==================================================
            // ACTIONS
            // ==================================================

            buildCell(data),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PRIORITY
  // ============================================================

  Widget _buildPrioritySection(
    List<PendingList> items,
  ) {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutCubic,
      tween: Tween(
        begin: 0,
        end: 1,
      ),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(
              0,
              15 * (1 - value),
            ),
            child: child,
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(
          left: 1.2.w,
          right: 1.2.w,
          bottom: 1.8.h,
        ),
        padding: EdgeInsets.fromLTRB(
          0.8.w,
          1.2.h,
          0.8.w,
          1.0.h,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFCF7),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFFFD58A),
          ),
        ),
        child: Column(
          children: [
            // ==================================================
            // PRIORITY HEADER
            // ==================================================

            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 0.6.w,
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF9800).withAlpha(
                        AlphaHelper.fromOpacity(
                          0.12,
                        ),
                      ),
                      borderRadius: BorderRadius.circular(
                        10,
                      ),
                    ),
                    child: const Icon(
                      Icons.priority_high_rounded,
                      color: Color(0xFFE65100),
                      size: 21,
                    ),
                  ),
                  SizedBox(width: 0.7.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Priority Orders",
                          style: TextStyle(
                            fontSize: fontSize13,
                            fontFamily: fontMedium,
                            color: const Color(
                              0xFFE65100,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 0.15.h,
                        ),
                        Text(
                          "Requires attention first",
                          style: TextStyle(
                            fontSize: fontSize09,
                            fontFamily: fontBook,
                            color: const Color(
                              0xFF9A6200,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 0.75.w,
                      vertical: 0.45.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(
                        0xFFE65100,
                      ),
                      borderRadius: BorderRadius.circular(
                        20,
                      ),
                    ),
                    child: Text(
                      "${items.length}",
                      style: TextStyle(
                        fontSize: fontSize09,
                        fontFamily: fontBold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 0.8.h),

            // ==================================================
            // PRIORITY ITEMS
            // ==================================================

            ...items.asMap().entries.map(
              (entry) {
                return _buildAnimatedItem(
                  data: entry.value,
                  index: entry.key,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PACK ACTIONS
  // ============================================================

  Widget buildCell(PendingList data) {
    final provider = Provider.of<ShippingOrdersProvider>(
      context,
    );

    return PackActionsRow(
      isPacking:
          provider.isPacking && provider.packingItemId == data.id.toString(),
      isCourier: true,
      pinCode: data.patient?.user?.pincode ?? '',
      weight: provider.weightController.text,
      onAddress:
          (widget.userDetails?.email == ShippingMemberStorage.debugAdminEmail)
              ? () {
                  DialogHelper.showCommonDialog(
                    context: context,
                    title: data.patient?.user?.name ?? '',
                    content: AddressPopup(
                      pending: data,
                    ),
                  );
                }
              : null,
      onPack: provider.isPacking
          ? () {}
          : () async {
              provider.packOrder(
                context: context,
                id: data.id.toString(),
                status: "packed",
                reason: "",
                userId: data.patient?.user?.id.toString() ?? '',
                pinCode: data.patient?.user?.pincode ?? '',
                weight: double.parse(
                  provider.weightController.text,
                ),
                length: provider.lengthController.text,
                breadth: provider.breadthController.text,
                height: provider.heightController.text,
              );
            },
      onEditAndPack: () async {
        buildPackedDetails(
          data.patient?.user?.id.toString() ?? '',
          data.patient?.user?.pincode ?? '',
          data.id.toString(),
        );
      },
    );
  }

  // ============================================================
  // PACK DETAILS
  // ============================================================

  void buildPackedDetails(
    String userId,
    String pinCode,
    String id,
  ) {
    showDialog(
      context: context,
      builder: (_) {
        return Consumer<ShippingOrdersProvider>(
          builder: (_, provider, __) {
            return PackedDetailsDialog(
              id: id,
              pinCode: pinCode,
              weightController: provider.weightController,
              lengthController: provider.lengthController,
              breadthController: provider.breadthController,
              heightController: provider.heightController,
              isPacking: provider.isPacking,
              onSubmit: () {
                provider.packOrder(
                  context: context,
                  id: id,
                  status: "packed",
                  reason: "",
                  userId: userId,
                  pinCode: pinCode,
                  weight: double.parse(
                    provider.weightController.text,
                  ),
                  length: provider.lengthController.text,
                  breadth: provider.breadthController.text,
                  height: provider.heightController.text,
                  isDialog: true,
                );
              },
            );
          },
        );
      },
    );
  }
}

// ============================================================================
// ORDER HOVER ITEM
// ============================================================================

class _PendingOrderItem extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool isPriority;

  const _PendingOrderItem({
    required this.child,
    required this.onTap,
    required this.isPriority,
  });

  @override
  State<_PendingOrderItem> createState() => _PendingOrderItemState();
}

class _PendingOrderItemState extends State<_PendingOrderItem> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final accentColor =
        widget.isPriority ? const Color(0xFFFF9800) : const Color(0xFF39AFC0);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          _isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _isHovered = false;
        });
      },
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) {
          setState(() {
            _isPressed = true;
          });
        },
        onTapUp: (_) {
          setState(() {
            _isPressed = false;
          });
        },
        onTapCancel: () {
          setState(() {
            _isPressed = false;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          margin: EdgeInsets.only(
            bottom: 0.55.h,
          ),
          transform: Matrix4.translationValues(
            0,
            _isHovered ? -2 : 0,
            0,
          ),
          decoration: BoxDecoration(
            color: _isHovered
                ? accentColor.withAlpha(
                    AlphaHelper.fromOpacity(
                      0.025,
                    ),
                  )
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _isHovered
                  ? accentColor.withAlpha(
                      AlphaHelper.fromOpacity(
                        0.14,
                      ),
                    )
                  : Colors.transparent,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: accentColor.withAlpha(
                        AlphaHelper.fromOpacity(
                          0.07,
                        ),
                      ),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: AnimatedScale(
            scale: _isPressed ? 0.995 : 1.0,
            duration: const Duration(milliseconds: 120),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

class DateCountSummaryRow extends StatefulWidget {
  final String date;
  final int count;
  final Widget? child;
  final Color? textColor;
  final double? textSize;
  final String? textFamily;
  final double? totalAmount;

  const DateCountSummaryRow({
    super.key,
    required this.date,
    required this.count,
    this.child,
    this.textColor = gBlueColor,
    this.textSize,
    this.textFamily,
    this.totalAmount,
  });

  @override
  State<DateCountSummaryRow> createState() => _DateCountSummaryRowState();
}

class _DateCountSummaryRowState extends State<DateCountSummaryRow> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final Color accentColor = widget.textColor ?? gBlueColor;

    return MouseRegion(
      cursor: SystemMouseCursors.basic,
      onEnter: (_) {
        setState(() => _isHovered = true);
      },
      onExit: (_) {
        setState(() => _isHovered = false);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        margin: EdgeInsets.only(
          left: 1.2.w,
          right: 1.2.w,
          bottom: 1.h,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: 0.9.w,
          vertical: 0.8.h,
        ),
        transform: Matrix4.translationValues(
          0,
          _isHovered ? -2 : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isHovered
                ? accentColor.withAlpha(
                    AlphaHelper.fromOpacity(0.35),
                  )
                : accentColor.withAlpha(
                    AlphaHelper.fromOpacity(0.10),
                  ),
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withAlpha(
                AlphaHelper.fromOpacity(
                  _isHovered ? 0.10 : 0.04,
                ),
              ),
              blurRadius: _isHovered ? 16 : 8,
              offset: Offset(0, _isHovered ? 5 : 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            /// ----------------------------------------------------------
            /// DATE ICON
            /// ----------------------------------------------------------
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: accentColor.withAlpha(
                  AlphaHelper.fromOpacity(
                    _isHovered ? 0.13 : 0.08,
                  ),
                ),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                Icons.calendar_month_rounded,
                size: 18,
                color: accentColor,
              ),
            ),

            SizedBox(width: 0.7.w),

            /// ----------------------------------------------------------
            /// DATE
            /// ----------------------------------------------------------
            Flexible(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  fontSize: widget.textSize ?? fontSize11,
                  fontFamily: widget.textFamily ?? fontMedium,
                  color: accentColor,
                  height: 1,
                ),
                child: Text(
                  widget.date,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),

            SizedBox(width: 0.6.w),

            /// ----------------------------------------------------------
            /// COUNT
            /// ----------------------------------------------------------
            if (widget.count > 0)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: EdgeInsets.symmetric(
                  horizontal: 0.65.w,
                  vertical: 0.45.h,
                ),
                decoration: BoxDecoration(
                  color: accentColor.withAlpha(
                    AlphaHelper.fromOpacity(
                      _isHovered ? 0.95 : 0.78,
                    ),
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 12,
                      color: gWhiteColor,
                    ),
                    SizedBox(width: 0.25.w),
                    Text(
                      '${widget.count}',
                      style: TextStyle(
                        fontSize: fontSize08,
                        fontFamily: fontBold,
                        color: gWhiteColor,
                        height: 1,
                      ),
                    ),
                  ],
                ),
              ),

            /// ----------------------------------------------------------
            /// TOTAL AMOUNT
            /// ----------------------------------------------------------
            if ((widget.totalAmount ?? 0) > 0) ...[
              SizedBox(width: 0.5.w),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                child: CommonCard(
                  margin: EdgeInsets.zero,
                  padding: EdgeInsets.symmetric(
                    horizontal: 0.7.w,
                    vertical: 0.45.h,
                  ),
                  borderClr: Colors.green.withAlpha(
                    AlphaHelper.fromOpacity(0.30),
                  ),
                  backgroundColor: Colors.green.withAlpha(
                    AlphaHelper.fromOpacity(
                      _isHovered ? 0.12 : 0.07,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.currency_rupee_rounded,
                        size: 12,
                        color: Colors.green,
                      ),
                      Text(
                        widget.totalAmount!.toStringAsFixed(2),
                        style: TextStyle(
                          fontSize: fontSize08,
                          fontFamily: fontBold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            /// ----------------------------------------------------------
            /// RIGHT SIDE ACTION
            /// ----------------------------------------------------------
            if (widget.child != null) ...[
              SizedBox(width: 0.7.w),
              Container(
                width: 1,
                height: 24,
                color: gGreyColor.withAlpha(
                  AlphaHelper.fromOpacity(0.20),
                ),
              ),
              SizedBox(width: 0.7.w),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: widget.child!,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
