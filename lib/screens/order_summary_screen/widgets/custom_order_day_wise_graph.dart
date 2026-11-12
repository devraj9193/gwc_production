import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/providers/custom_order_temp_providers.dart';
import '../../../utils/constants.dart';
import '../../../utils/shipping_member_storage.dart';
import 'empty_year_state.dart';

enum CustomGraphType { amount, orders, items }

enum CustomAnalyticsTab { dayWise, thisYear }

class CustomOrderDayWiseGraph extends StatefulWidget {
  final List<DailyOrderSummary> summaries;
  final List<MonthlyOrderSummary> yearlySummaries;
  final String monthName;
  final int year;

  const CustomOrderDayWiseGraph({
    super.key,
    required this.summaries,
    required this.yearlySummaries,
    required this.monthName,
    required this.year,
  });

  @override
  State<CustomOrderDayWiseGraph> createState() =>
      _CustomOrderDayWiseGraphState();
}

class _CustomOrderDayWiseGraphState extends State<CustomOrderDayWiseGraph>
    with SingleTickerProviderStateMixin {
  final isAnita = ShippingMemberStorage.isAnitaUser;

  CustomGraphType selectedGraph = ShippingMemberStorage.isAnitaUser
      ? CustomGraphType.orders
      : CustomGraphType.amount;

  CustomAnalyticsTab selectedTab = CustomAnalyticsTab.dayWise;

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
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }

  double _value(DailyOrderSummary item) {
    switch (selectedGraph) {
      case CustomGraphType.amount:
        return item.totalAmount;

      case CustomGraphType.orders:
        return item.orderCount.toDouble();

      case CustomGraphType.items:
        return item.totalQuantity.toDouble();
    }
  }

  String _title() {
    switch (selectedGraph) {
      case CustomGraphType.amount:
        return 'Daily Revenue';

      case CustomGraphType.orders:
        return 'Daily Orders';

      case CustomGraphType.items:
        return 'Daily Items';
    }
  }

  String _formattedValue(double value) {
    switch (selectedGraph) {
      case CustomGraphType.amount:
        return '₹${value.toStringAsFixed(0)}';

      case CustomGraphType.orders:
      case CustomGraphType.items:
        return value.toInt().toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 700;

    return Container(
      constraints: BoxConstraints(
        maxWidth: 1100,
        maxHeight: MediaQuery.of(context).size.height * .88,
      ),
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
                  horizontal: isMobile ? 3.w : 2.w,
                  vertical: 2.h,
                ),
                child: Column(
                  children: [
                    _buildAnalyticsTabs(),
                    SizedBox(height: 1.5.h),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      child: selectedTab == CustomAnalyticsTab.dayWise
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
                  'Custom Order Analytics',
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

  Widget _buildAnalyticsTabs() {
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
              tab: CustomAnalyticsTab.dayWise,
            ),
            const SizedBox(width: 5),
            _analyticsTabButton(
              title: 'This Year',
              icon: Icons.calendar_month_rounded,
              tab: CustomAnalyticsTab.thisYear,
            ),
          ],
        ),
      ),
    );
  }

  Widget _analyticsTabButton({
    required String title,
    required IconData icon,
    required CustomAnalyticsTab tab,
  }) {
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
        padding: const EdgeInsets.symmetric(
          vertical: 11,
          horizontal: 20,
        ),
        decoration: BoxDecoration(
          color: selected ? gSecondaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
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

  Widget _buildDayWiseContent(
    bool isMobile,
  ) {
    return Column(
      key: const ValueKey('customDayWise'),
      children: [
        _buildSummaryCards(),
        SizedBox(height: 2.h),
        _buildGraphSelector(),
        SizedBox(height: 2.h),
        _buildGraph(),
        SizedBox(height: 1.h),
        _buildLegend(),
      ],
    );
  }

  Widget _buildSummaryCards() {
    final orders = widget.summaries.fold(
      0,
      (sum, item) => sum + item.orderCount,
    );

    final items = widget.summaries.fold(
      0,
      (sum, item) => sum + item.totalQuantity,
    );

    final amount = widget.summaries.fold(
      0.0,
      (sum, item) => sum + item.totalAmount,
    );

    return Row(
      children: [
        Expanded(
          child: _metricCard(
            Icons.receipt_long_rounded,
            'Orders',
            orders.toString(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _metricCard(
            Icons.inventory_2_rounded,
            'Items',
            items.toString(),
          ),
        ),
        if (!isAnita) ...[
          const SizedBox(width: 10),
          Expanded(
            child: _metricCard(
              Icons.currency_rupee_rounded,
              'Amount',
              '₹${amount.toStringAsFixed(0)}',
            ),
          ),
        ],
      ],
    );
  }

  Widget _metricCard(
    IconData icon,
    String title,
    String value,
  ) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: gSecondaryColor.withAlpha(10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: gSecondaryColor.withAlpha(30),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: gSecondaryColor.withAlpha(50),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Icon(
              icon,
              color: gSecondaryColor,
              size: 14,
            ),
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

  Widget _buildGraphSelector() {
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
                CustomGraphType.amount,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Expanded(
            child: _selectorButton(
              'Orders',
              Icons.shopping_bag_outlined,
              CustomGraphType.orders,
            ),
          ),
          // const SizedBox(width: 5),
          // Expanded(
          //   child: _selectorButton(
          //     'Items',
          //     Icons.inventory_2_outlined,
          //     CustomGraphType.items,
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _selectorButton(
    String title,
    IconData icon,
    CustomGraphType type,
  ) {
    final selected = selectedGraph == type;

    return InkWell(
      onTap: () {
        setState(() {
          selectedGraph = type;
          hoveredIndex = null;
          tooltipPosition = null;
        });

        animationController
          ..reset()
          ..forward();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(
          vertical: 11,
          horizontal: 8,
        ),
        decoration: BoxDecoration(
          color: selected ? gSecondaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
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
                    final index = _nearestIndex(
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
                              painter: _CustomDayChartPainter(
                                // 🔥 IMPORTANT
                                // Same data passed to Additional Orders graph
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
                        _buildTooltip(
                          hoveredIndex!,
                          tooltipPosition!,
                        ),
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

  int? _nearestIndex(Offset position, double width) {
    final values = widget.summaries.reversed.toList();

    if (values.isEmpty) return null;

    const left = 58.0;
    const right = 18.0;

    final chartWidth = width - left - right;

    if (chartWidth <= 0) return null;

    if (values.length == 1) return 0;

    final step = chartWidth / (values.length - 1);

    int index = ((position.dx - left) / step).round();

    index = index.clamp(0, values.length - 1);

    final x = left + step * index;

    if ((position.dx - x).abs() > step * .45) {
      return null;
    }

    return index;
  }

  Widget _buildTooltip(
    int index,
    Offset position,
  ) {
    final data = widget.summaries.reversed.toList()[index];

    final value = _value(data);

    final screenWidth = MediaQuery.of(context).size.width;

    double left = position.dx + 12;

    if (left + 190 > screenWidth) {
      left = position.dx - 200;
    }

    return Positioned(
      left: left.clamp(
        5.0,
        screenWidth - 200,
      ),
      top: (position.dy - 85).clamp(
        5.0,
        260.0,
      ),
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(
            begin: .85,
            end: 1,
          ),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          builder: (
            context,
            scale,
            child,
          ) {
            return Transform.scale(
              scale: scale,
              alignment: Alignment.bottomLeft,
              child: child,
            );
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
                      _formatDate(data.date),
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
                    color: Colors.white.withAlpha(150),
                    fontSize: 10,
                  ),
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
                if (selectedGraph == CustomGraphType.amount)
                  Text(
                    '${data.orderCount} '
                    '${data.orderCount == 1 ? 'order' : 'orders'} • '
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

  String _formatDate(DateTime date) {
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
      'Dec',
    ];

    return '${date.day.toString().padLeft(2, '0')} '
        '${months[date.month - 1]} '
        '${date.year}';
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

  Widget _buildYearWiseContent(bool isMobile) {
    return Column(
      key: const ValueKey('customYearWise'),
      children: [
        _buildYearSummaryCards(),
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

  Widget _buildYearSummaryCards() {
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
          child: _metricCard(
            Icons.receipt_long_rounded,
            'Orders',
            orders.toString(),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _metricCard(
            Icons.inventory_2_rounded,
            'Items',
            items.toString(),
          ),
        ),
        if (!isAnita) ...[
          const SizedBox(width: 10),
          Expanded(
            child: _metricCard(
              Icons.currency_rupee_rounded,
              'Amount',
              '₹${amount.toStringAsFixed(0)}',
            ),
          ),
        ],
        const SizedBox(width: 10),
        _buildYearSelector(),
      ],
    );
  }

  Widget _buildYearSelector() {
    final currentYear = DateTime.now().year;

    final years = List.generate(
      6,
      (index) => currentYear - index,
    );

    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
      ),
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
            return DropdownMenuItem<int>(
              value: year,
              child: Text('$year'),
            );
          }).toList(),
          onChanged: (year) {
            if (year == null) return;

            final provider = context.read<CustomOrderTempProviders>();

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
    );
  }

  Widget _buildYearGraph() {
    return Container(
      width: double.infinity,
      height: 400,
      padding: EdgeInsets.fromLTRB(
        1.w,
        1.5.h,
        1.w,
        1.h,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey.withAlpha(30),
        ),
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
            padding: EdgeInsets.symmetric(
              horizontal: .8.w,
            ),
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
                  isAnita ? 'Monthly Orders' : 'Monthly Revenue',
                  style: TextStyle(
                    fontSize: fontSize12,
                    fontFamily: fontBold,
                    color: gBlackColor,
                  ),
                ),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(
                    milliseconds: 250,
                  ),
                  child: Container(
                    key: ValueKey(selectedYear),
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
                ),
              ],
            ),
          ),
          SizedBox(height: 1.h),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(
                milliseconds: 350,
              ),
              switchInCurve: Curves.easeOutBack,
              child: selectedYearSummaries.isEmpty
                  ? CommonEmptyYearState(
                      year: selectedYear,
                      message:
                          'There are no custom orders recorded for this year.')
                  : AnimatedBuilder(
                      key: const ValueKey('customYearChart'),
                      animation: animationController,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: _CustomYearChartPainter(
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
}

class _CustomDayChartPainter extends CustomPainter {
  final List<DailyOrderSummary> summaries;
  final double progress;
  final double Function(DailyOrderSummary) valueGetter;
  final String Function(double) valueFormatter;

  _CustomDayChartPainter({
    required this.summaries,
    required this.progress,
    required this.valueGetter,
    required this.valueFormatter,
  });

  @override
  void paint(
    Canvas canvas,
    Size size,
  ) {
    if (summaries.isEmpty) return;

    // ==========================================================
    // SAME ORDER AS ADDITIONAL ORDERS GRAPH
    // ==========================================================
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

    // ==========================================================
    // GRID
    // ==========================================================

    final gridPaint = Paint()
      ..color = Colors.grey.withAlpha(35)
      ..strokeWidth = 1;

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

    // ==========================================================
    // POINTS
    // ==========================================================

    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = values.length == 1
          ? leftPadding + chartWidth / 2
          : leftPadding + chartWidth * i / (values.length - 1);

      final normalized = values[i] / chartMax;

      final y =
          topPadding + chartHeight - (chartHeight * normalized * progress);

      points.add(
        Offset(x, y),
      );
    }

    if (points.isEmpty) return;

    // ==========================================================
    // AREA GRADIENT
    // ==========================================================

    final areaPath = Path()
      ..moveTo(
        points.first.dx,
        topPadding + chartHeight,
      );

    for (final point in points) {
      areaPath.lineTo(
        point.dx,
        point.dy,
      );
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

    canvas.drawPath(
      areaPath,
      areaPaint,
    );

    // ==========================================================
    // LINE
    // ==========================================================

    final linePath = Path()
      ..moveTo(
        points.first.dx,
        points.first.dy,
      );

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

    canvas.drawPath(
      linePath,
      linePaint,
    );

    // ==========================================================
    // POINTS + DAY LABELS
    // ==========================================================

    final data = summaries.reversed.toList();

    for (int i = 0; i < points.length; i++) {
      final point = points[i];

      // ------------------------------
      // Glow
      // ------------------------------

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

      // ------------------------------
      // White outer circle
      // ------------------------------

      final outerPaint = Paint()..color = Colors.white;

      canvas.drawCircle(
        point,
        5,
        outerPaint,
      );

      // ------------------------------
      // Red inner circle
      // ------------------------------

      final innerPaint = Paint()..color = gSecondaryColor;

      canvas.drawCircle(
        point,
        3,
        innerPaint,
      );

      // ------------------------------
      // DAY LABEL
      // ------------------------------

      final date = data[i].date;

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
  bool shouldRepaint(
    covariant _CustomDayChartPainter oldDelegate,
  ) {
    return oldDelegate.progress != progress ||
        oldDelegate.summaries != summaries;
  }
}

class _CustomYearChartPainter extends CustomPainter {
  final bool isAnita = ShippingMemberStorage.isAnitaUser;

  final List<MonthlyOrderSummary> summaries;
  final double progress;

  _CustomYearChartPainter({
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
    const left = 58.0;
    const right = 18.0;
    const top = 25.0;
    const bottom = 48.0;

    final width = size.width - left - right;

    final height = size.height - top - bottom;

    final maxValue = summaries.fold<double>(
      0,
          (max, item) {
        final value =
        isAnita ? item.orderCount.toDouble() : item.totalAmount;

        return value > max ? value : max;
      },
    );

    final chartMax = maxValue <= 0 ? 1 : maxValue * 1.2;

    final gridPaint = Paint()
      ..color = Colors.grey.withAlpha(35)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final y = top + height - height * i / 4;

      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );

      final value = chartMax * i / 4;

      final painter = TextPainter(
        text: TextSpan(
          text: isAnita
              ? value.toInt().toString()
              : _formatAmount(value),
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
          left - painter.width - 8,
          y - painter.height / 2,
        ),
      );
    }

    final slotWidth = width / 12;

    final barWidth = slotWidth * .55;

    for (int i = 0; i < 12; i++) {
      final month = i + 1;

      MonthlyOrderSummary? summary;

      for (final item in summaries) {
        if (item.month.month == month) {
          summary = item;
          break;
        }
      }

      final value = isAnita
          ? (summary?.orderCount ?? 0).toDouble()
          : (summary?.totalAmount ?? 0);

      final barHeight = height * (value / chartMax) * progress;

      final x = left + slotWidth * i + (slotWidth - barWidth) / 2;

      final y = top + height - barHeight;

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
          top + height + 10,
        ),
      );

      if (value > 0) {
        final valuePainter = TextPainter(
          text: TextSpan(
            text: isAnita
                ? value.toInt().toString()
                : _formatAmount(value),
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
    covariant _CustomYearChartPainter old,
  ) {
    return old.progress != progress || old.summaries != summaries;
  }
}
