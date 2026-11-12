import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/providers/additional_orders_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/shipping_member_storage.dart';
import 'empty_year_state.dart';

enum GraphType { amount, orders, items }

enum AnalyticsTab { dayWise, thisYear }

class DayWiseGraph extends StatefulWidget {
  final List<DailyOrderSummary> summaries;

  final List<MonthlyOrderSummary> yearlySummaries;

  final String monthName;
  final int year;

  const DayWiseGraph({
    super.key,
    required this.summaries,
    required this.yearlySummaries,
    required this.monthName,
    required this.year,
  });

  @override
  State<DayWiseGraph> createState() => DayWiseGraphState();
}

class DayWiseGraphState extends State<DayWiseGraph>
    with SingleTickerProviderStateMixin {
  final isAnita = ShippingMemberStorage.isAnitaUser;

  GraphType selectedGraph =
      ShippingMemberStorage.isAnitaUser ? GraphType.orders : GraphType.amount;

  AnalyticsTab selectedTab = AnalyticsTab.dayWise;

  int? hoveredIndex;
  Offset? tooltipPosition;

  late AnimationController animationController;

  int selectedYear = 0;
  List<MonthlyOrderSummary> selectedYearSummaries = [];

  @override
  void initState() {
    super.initState();

    selectedYear = widget.year;
    selectedYearSummaries = widget.yearlySummaries;

    animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    animationController.forward();
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  double _value(DailyOrderSummary item) {
    switch (selectedGraph) {
      case GraphType.amount:
        return item.totalAmount;

      case GraphType.orders:
        return item.orderCount.toDouble();

      case GraphType.items:
        return item.totalQuantity.toDouble();
    }
  }

  String _title() {
    switch (selectedGraph) {
      case GraphType.amount:
        return 'Daily Revenue';

      case GraphType.orders:
        return 'Daily Orders';

      case GraphType.items:
        return 'Daily Items';
    }
  }

  String _formattedValue(double value) {
    switch (selectedGraph) {
      case GraphType.amount:
        return '₹${value.toStringAsFixed(0)}';

      case GraphType.orders:
        return value.toInt().toString();

      case GraphType.items:
        return value.toInt().toString();
    }
  }

  int? _getNearestPointIndex(Offset position, double actualWidth) {
    final values = widget.summaries.reversed.toList();

    if (values.isEmpty) return null;

    const leftPadding = 58.0;
    const rightPadding = 18.0;

    // 🔥 IMPORTANT:
    // Use the ACTUAL graph width.
    final chartWidth = actualWidth - leftPadding - rightPadding;

    if (chartWidth <= 0) return null;

    if (values.length == 1) {
      return 0;
    }

    final step = chartWidth / (values.length - 1);

    int index = ((position.dx - leftPadding) / step).round();

    index = index.clamp(0, values.length - 1);

    // Exact X position of the selected dot.
    final pointX = leftPadding + (step * index);

    // Only activate when mouse is reasonably close
    // to the corresponding point.
    if ((position.dx - pointX).abs() > step * .45) {
      return null;
    }

    return index;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 700;

    return Container(
      constraints: BoxConstraints(
          maxWidth: 1100, maxHeight: MediaQuery.of(context).size.height * .88),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            blurRadius: 40,
            spreadRadius: 5,
            color: Colors.black.withAlpha(30),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(isMobile),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 3.w : 2.w, vertical: 2.h),
                child: Column(
                  children: [
                    _buildAnalyticsTabs(isMobile),
                    SizedBox(height: 1.5.h),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: selectedTab == AnalyticsTab.dayWise
                          ? _buildDayWiseContent(isMobile)
                          : _buildYearWiseContent(isMobile),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isMobile) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 4.w : 2.w,
        vertical: 1.8.h,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            gSecondaryColor,
            gSecondaryColor.withAlpha(210),
          ],
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 5.h,
            height: 5.h,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(35),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.insights_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          SizedBox(width: 1.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Day-wise Analytics',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isMobile ? 13 : 16,
                    fontFamily: fontBold,
                  ),
                ),
                SizedBox(height: .3.h),
                Text(
                  '${widget.monthName} ${widget.year}',
                  style: TextStyle(
                    color: Colors.white.withAlpha(210),
                    fontSize: isMobile ? 10 : 11,
                    fontFamily: fontBook,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Close',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(
              Icons.close_rounded,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTabs(bool isMobile) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: gBgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _analyticsTabButton(
              title: 'Day-wise',
              icon: Icons.calendar_view_day_rounded,
              tab: AnalyticsTab.dayWise,
            ),
            const SizedBox(width: 5),
            _analyticsTabButton(
              title: 'This Year',
              icon: Icons.calendar_month_rounded,
              tab: AnalyticsTab.thisYear,
            ),
          ],
        ),
      ),
    );
  }

  Widget _analyticsTabButton(
      {required String title,
      required IconData icon,
      required AnalyticsTab tab}) {
    final selected = selectedTab == tab;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        setState(() {
          selectedTab = tab;
          hoveredIndex = null;
          tooltipPosition = null;
        });
        animationController
          ..reset()
          ..forward();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 20),
        decoration: BoxDecoration(
          color: selected ? gSecondaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: gSecondaryColor.withAlpha(35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? gWhiteColor : gHintTextColor,
            ),
            const SizedBox(width: 7),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontFamily: selected ? fontBold : fontMedium,
                color: selected ? gWhiteColor : gHintTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildYearWiseContent(bool isMobile) {
    return Column(
      key: const ValueKey('yearWise'),
      children: [
        _buildYearSummaryCards(isMobile),
        SizedBox(height: 1.5.h),
        _buildYearGraph(),
        SizedBox(height: 1.h),
        Text(
          'Monthly totals for $selectedYear',
          style: TextStyle(
            fontSize: fontSize09,
            fontFamily: fontBook,
            color: gHintTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildYearSelector(bool isMobile) {
    final currentYear = DateTime.now().year;

    final years = List.generate(
      6,
      (index) => currentYear - index,
    );

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: gBgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: gSecondaryColor.withAlpha(35),
          ),
        ),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: selectedYear,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              size: 18,
            ),
            style: TextStyle(
              fontSize: 11,
              fontFamily: fontMedium,
              color: gBlackColor,
            ),
            items: years.map((year) {
              return DropdownMenuItem(
                value: year,
                child: Text('$year'),
              );
            }).toList(),
            onChanged: (year) {
              if (year == null) return;

              final provider = context.read<AdditionalOrdersProvider>();

              setState(() {
                selectedYear = year;

                selectedYearSummaries = provider.getYearlyOrderSummary(year);

                hoveredIndex = null;
                tooltipPosition = null;
              });

              animationController
                ..reset()
                ..forward();
            },
          ),
        ),
      ),
    );
  }

  Widget _buildYearSummaryCards(bool isMobile) {
    final orders = selectedYearSummaries.fold(
      0,
      (sum, item) => sum + item.orderCount,
    );

    final items = selectedYearSummaries.fold(
      0,
      (sum, item) => sum + item.totalQuantity,
    );

    final amount = selectedYearSummaries.fold(
      0.0,
      (sum, item) => sum + item.totalAmount,
    );

    return Row(
      children: [
        Expanded(
          child: _yearMetricCard(
            icon: Icons.receipt_long_rounded,
            title: 'Orders',
            value: orders.toString(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _yearMetricCard(
            icon: Icons.inventory_2_rounded,
            title: 'Items',
            value: items.toString(),
          ),
        ),
        if (!isAnita) ...[
          const SizedBox(width: 10),
          Expanded(
            child: _yearMetricCard(
              icon: Icons.currency_rupee_rounded,
              title: 'Amount',
              value: '₹${amount.toStringAsFixed(0)}',
            ),
          ),
        ],
        const SizedBox(width: 10),
        _buildYearSelector(isMobile),
      ],
    );
  }

  Widget _yearMetricCard(
      {required IconData icon, required String title, required String value}) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: gSecondaryColor.withAlpha(10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: gSecondaryColor.withAlpha(30)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: gSecondaryColor.withAlpha(50),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(icon, color: gSecondaryColor, size: 14),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: fontSize09,
                    fontFamily: fontBook,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: fontSize12,
                    fontFamily: fontBold,
                    color: gBlackColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildYearGraph() {
    return Container(
      width: double.infinity,
      height: 400,
      padding: EdgeInsets.fromLTRB(1.w, 1.5.h, 1.w, 1.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.withAlpha(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: .8.w),
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: gSecondaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isAnita ? 'Monthly Orders' : 'Monthly Revenue',
                  style: TextStyle(
                    fontSize: fontSize12,
                    fontFamily: fontBold,
                    color: gBlackColor,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: gSecondaryColor.withAlpha(12),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(
                      color: gSecondaryColor.withAlpha(25),
                    ),
                  ),
                  child: Text(
                    '$selectedYear',
                    style: TextStyle(
                      fontSize: fontSize10,
                      fontFamily: fontBold,
                      color: gSecondaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 1.h),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              switchInCurve: Curves.easeOutBack,
              child: selectedYearSummaries.isEmpty
                  ? CommonEmptyYearState(year: selectedYear)
                  : AnimatedBuilder(
                      key: const ValueKey('yearChart'),
                      animation: animationController,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: _YearWiseChartPainter(
                            summaries: selectedYearSummaries,
                            progress: animationController.value,
                          ),
                          child: const SizedBox.expand(),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayWiseContent(bool isMobile) {
    return Column(
      key: const ValueKey('dayWise'),
      children: [
        _buildSummaryCards(isMobile),
        SizedBox(height: 2.h),
        _buildGraphSelector(isMobile),
        SizedBox(height: 2.h),
        _buildGraph(),
        SizedBox(height: 1.h),
        _buildLegend(),
      ],
    );
  }

  Widget _buildSummaryCards(bool isMobile) {
    int totalOrders =
        widget.summaries.fold(0, (sum, item) => sum + item.orderCount);
    int totalItems =
        widget.summaries.fold(0, (sum, item) => sum + item.totalQuantity);
    double totalAmount =
        widget.summaries.fold(0.0, (sum, item) => sum + item.totalAmount);

    return Row(
      children: [
        Expanded(
          child: _yearMetricCard(
            icon: Icons.receipt_long_rounded,
            title: 'Orders',
            value: totalOrders.toString(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _yearMetricCard(
            icon: Icons.inventory_2_rounded,
            title: 'Items',
            value: totalItems.toString(),
          ),
        ),
        if (!isAnita) ...[
          const SizedBox(width: 10),
          Expanded(
            child: _yearMetricCard(
              icon: Icons.currency_rupee_rounded,
              title: 'Amount',
              value: '₹${totalAmount.toStringAsFixed(0)}',
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildGraphSelector(bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: gBgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (!isAnita) ...[
            Expanded(
              child: _selectorButton(
                'Revenue',
                Icons.currency_rupee_rounded,
                GraphType.amount,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Expanded(
            child: _selectorButton(
              'Orders',
              Icons.shopping_bag_outlined,
              GraphType.orders,
            ),
          ),
        ],
      ),
    );
  }

  Widget _selectorButton(String title, IconData icon, GraphType type) {
    final selected = selectedGraph == type;

    return InkWell(
      onTap: () {
        setState(() {
          selectedGraph = type;
        });

        animationController
          ..reset()
          ..forward();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? gSecondaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: gSecondaryColor.withAlpha(35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? gWhiteColor : gHintTextColor,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 11,
                fontFamily: selected ? fontBold : fontMedium,
                color: selected ? gWhiteColor : gHintTextColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGraph() {
    return Container(
      width: double.infinity,
      height: 400,
      padding: EdgeInsets.fromLTRB(1.w, 1.5.h, 1.w, 1.h),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: gGreyColor.withAlpha(30),
        ),
        boxShadow: [
          BoxShadow(
            color: gBlackColor.withAlpha(8),
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: .8.w),
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: gSecondaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _title(),
                  style: TextStyle(
                    fontSize: fontSize12,
                    fontFamily: fontBold,
                    color: gBlackColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 1.h),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  onHover: (event) {
                    final index = _getNearestPointIndex(
                      event.localPosition,
                      constraints.maxWidth,
                    );

                    if (index != null) {
                      setState(() {
                        hoveredIndex = index;
                        tooltipPosition = event.localPosition;
                      });
                    }
                  },
                  onExit: (_) {
                    setState(() {
                      hoveredIndex = null;
                      tooltipPosition = null;
                    });
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: animationController,
                          builder: (context, child) {
                            return CustomPaint(
                              painter: _DayWiseChartPainter(
                                summaries: widget.summaries,
                                progress: animationController.value,
                                valueGetter: _value,
                                valueFormatter: _formattedValue,
                              ),
                            );
                          },
                        ),
                      ),
                      if (hoveredIndex != null && tooltipPosition != null)
                        _buildGraphTooltip(hoveredIndex!, tooltipPosition!),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGraphTooltip(int index, Offset position) {
    final data = widget.summaries.reversed.toList()[index];

    final value = _value(data);

    final screenWidth = MediaQuery.of(context).size.width;

    double left = position.dx + 12;

    if (left + 190 > screenWidth) {
      left = position.dx - 200;
    }

    return Positioned(
      left: left.clamp(5.0, screenWidth - 200),
      top: (position.dy - 85).clamp(5.0, 260.0),
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: .85, end: 1),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) {
            return Transform.scale(
                scale: scale, alignment: Alignment.bottomLeft, child: child);
          },
          child: Container(
            width: 185,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xff202124),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(45),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: gSecondaryColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      _formatTooltipDate(data.date),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _title(),
                  style: TextStyle(
                      color: Colors.white.withAlpha(150), fontSize: 10),
                ),
                const SizedBox(height: 2),
                Text(
                  _formattedValue(value),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                if (selectedGraph == GraphType.amount)
                  Text(
                    '${data.orderCount} ${data.orderCount == 1 ? 'order' : 'orders'} • '
                    '${data.totalQuantity} items',
                    style: TextStyle(
                      color: Colors.white.withAlpha(150),
                      fontSize: 9,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTooltipDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} ${date.year}';
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.touch_app_rounded,
          size: 15,
          color: Colors.grey.shade500,
        ),
        const SizedBox(width: 6),
        Text(
          'Day-wise ${_title().toLowerCase()} for ${widget.monthName}',
          style: TextStyle(
            fontSize: fontSize09,
            fontFamily: fontBook,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

class _YearWiseChartPainter extends CustomPainter {
  final bool isAnita = ShippingMemberStorage.isAnitaUser;

  final List<MonthlyOrderSummary> summaries;
  final double progress;

  _YearWiseChartPainter({
    required this.summaries,
    required this.progress,
  });

  static const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (summaries.isEmpty) return;

    final data = List<MonthlyOrderSummary>.from(
      summaries,
    )..sort(
        (a, b) => a.month.compareTo(b.month),
      );

    const leftPadding = 58.0;
    const rightPadding = 18.0;
    const topPadding = 25.0;
    const bottomPadding = 48.0;

    final chartWidth = size.width - leftPadding - rightPadding;

    final chartHeight = size.height - topPadding - bottomPadding;

    final maxValue = data.fold<double>(
      0,
      (max, item) {
        final value = isAnita ? item.orderCount.toDouble() : item.totalAmount;

        return value > max ? value : max;
      },
    );

    final chartMax = maxValue <= 0 ? 1 : maxValue * 1.2;

    final gridPaint = Paint()
      ..color = Colors.grey.withAlpha(35)
      ..strokeWidth = 1;

    // GRID
    for (int i = 0; i <= 4; i++) {
      final y = topPadding + chartHeight - (chartHeight * i / 4);

      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(
          size.width - rightPadding,
          y,
        ),
        gridPaint,
      );

      final value = chartMax * i / 4;

      final painter = TextPainter(
        text: TextSpan(
          text: isAnita ? value.toInt().toString() : _formatAmount(value),
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      painter.paint(
        canvas,
        Offset(
          leftPadding - painter.width - 8,
          y - painter.height / 2,
        ),
      );
    }

    // BAR WIDTH
    final slotWidth = chartWidth / 12;

    final barWidth = slotWidth * .55;

    for (int i = 0; i < 12; i++) {
      final month = i + 1;

      MonthlyOrderSummary? summary;

      for (final item in data) {
        if (item.month.month == month) {
          summary = item;
          break;
        }
      }

      final value = isAnita
          ? (summary?.orderCount ?? 0).toDouble()
          : (summary?.totalAmount ?? 0);

      final barHeight = chartHeight * (value / chartMax) * progress;

      final x = leftPadding + (slotWidth * i) + ((slotWidth - barWidth) / 2);

      final y = topPadding + chartHeight - barHeight;

      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          x,
          y,
          barWidth,
          barHeight,
        ),
        const Radius.circular(7),
      );

      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            gSecondaryColor,
            gSecondaryColor.withAlpha(150),
          ],
        ).createShader(
          Rect.fromLTWH(
            x,
            y,
            barWidth,
            barHeight,
          ),
        );

      canvas.drawRRect(
        rect,
        paint,
      );

      // MONTH LABEL
      final monthPainter = TextPainter(
        text: TextSpan(
          text: months[i],
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      monthPainter.paint(
        canvas,
        Offset(
          x + (barWidth - monthPainter.width) / 2,
          topPadding + chartHeight + 10,
        ),
      );

      // VALUE ABOVE BAR
      if (value > 0) {
        final valuePainter = TextPainter(
          text: TextSpan(
            text: isAnita ? value.toInt().toString() : _formatAmount(value),
            style: TextStyle(
              fontSize: 9,
              color: gSecondaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        valuePainter.paint(
          canvas,
          Offset(
            x + (barWidth - valuePainter.width) / 2,
            y - 18,
          ),
        );
      }
    }
  }

  String _formatAmount(double value) {
    if (value >= 100000) {
      return '₹${(value / 100000).toStringAsFixed(1)}L';
    }

    if (value >= 1000) {
      return '₹${(value / 1000).toStringAsFixed(1)}K';
    }

    return '₹${value.toStringAsFixed(0)}';
  }

  @override
  bool shouldRepaint(
    covariant _YearWiseChartPainter oldDelegate,
  ) {
    return oldDelegate.progress != progress ||
        oldDelegate.summaries != summaries;
  }
}

class _DayWiseChartPainter extends CustomPainter {
  final List<DailyOrderSummary> summaries;
  final double progress;
  final double Function(DailyOrderSummary) valueGetter;
  final String Function(double) valueFormatter;

  _DayWiseChartPainter({
    required this.summaries,
    required this.progress,
    required this.valueGetter,
    required this.valueFormatter,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (summaries.isEmpty) return;

    final values = summaries.map(valueGetter).toList().reversed.toList();

    final maxValue = values.fold<double>(
      0,
      (max, value) => value > max ? value : max,
    );

    final chartMax = maxValue <= 0 ? 1 : maxValue * 1.2;

    const leftPadding = 58.0;
    const rightPadding = 18.0;
    const topPadding = 25.0;
    const bottomPadding = 48.0;

    final chartWidth = size.width - leftPadding - rightPadding;

    final chartHeight = size.height - topPadding - bottomPadding;

    // ------------------------------------------------------------
    // GRID
    // ------------------------------------------------------------

    final gridPaint = Paint()
      ..color = Colors.grey.withAlpha(35)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = topPadding + chartHeight - (chartHeight * i / 4);

      canvas.drawLine(
        Offset(leftPadding, y),
        Offset(size.width - rightPadding, y),
        gridPaint,
      );

      final value = chartMax * i / 4;

      final textPainter = TextPainter(
        text: TextSpan(
          text: valueFormatter(value),
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          leftPadding - textPainter.width - 8,
          y - textPainter.height / 2,
        ),
      );
    }

    // ------------------------------------------------------------
    // POINTS
    // ------------------------------------------------------------

    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? leftPadding + chartWidth / 2
          : leftPadding + chartWidth * i / (values.length - 1);

      final normalized = values[i] / chartMax;

      final y =
          topPadding + chartHeight - (chartHeight * normalized * progress);

      points.add(Offset(x, y));
    }

    if (points.isEmpty) return;

    // ------------------------------------------------------------
    // AREA GRADIENT
    // ------------------------------------------------------------

    final areaPath = Path()..moveTo(points.first.dx, topPadding + chartHeight);

    for (final point in points) {
      areaPath.lineTo(point.dx, point.dy);
    }

    areaPath.lineTo(
      points.last.dx,
      topPadding + chartHeight,
    );

    areaPath.close();

    final areaPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          gSecondaryColor.withAlpha(65),
          gSecondaryColor.withAlpha(5),
        ],
      ).createShader(
        Rect.fromLTWH(
          0,
          topPadding,
          size.width,
          chartHeight,
        ),
      );

    canvas.drawPath(areaPath, areaPaint);

    // ------------------------------------------------------------
    // LINE
    // ------------------------------------------------------------

    final linePath = Path()..moveTo(points.first.dx, points.first.dy);

    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(
        points[i].dx,
        points[i].dy,
      );
    }

    final linePaint = Paint()
      ..color = gSecondaryColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(linePath, linePaint);

    // ------------------------------------------------------------
    // POINTS + LABELS
    // ------------------------------------------------------------

    for (int i = 0; i < points.length; i++) {
      final point = points[i];

      final shadowPaint = Paint()
        ..color = gSecondaryColor.withAlpha(35)
        ..maskFilter = const MaskFilter.blur(
          BlurStyle.normal,
          5,
        );

      canvas.drawCircle(
        point,
        7,
        shadowPaint,
      );

      final outerPaint = Paint()..color = Colors.white;

      canvas.drawCircle(
        point,
        5,
        outerPaint,
      );

      final innerPaint = Paint()..color = gSecondaryColor;

      canvas.drawCircle(
        point,
        3,
        innerPaint,
      );

      // ----------------------------------------------------------
      // DATE LABEL
      // ----------------------------------------------------------

      final date = summaries.reversed.toList()[i].date;

      final datePainter = TextPainter(
        text: TextSpan(
          text: '${date.day}',
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      datePainter.paint(
        canvas,
        Offset(
          point.dx - datePainter.width / 2,
          topPadding + chartHeight + 10,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DayWiseChartPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.summaries != summaries;
  }
}
