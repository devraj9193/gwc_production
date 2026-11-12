import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controller/model/stock_out_logs_model/stock_out_logs_model.dart';
import '../../controller/providers/stock_out_log_provider.dart';
import '../../utils/common_utils.dart';
import '../../utils/constants.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/common_empty_state.dart';
import '../../widgets/list_widgets/common_header_filter.dart';
import '../../widgets/loading_indicator.dart';
import '../../widgets/table_widgets/cell_widget.dart';
import '../../widgets/table_widgets/common_table.dart';

class StockOutLogScreen extends StatefulWidget {
  const StockOutLogScreen({super.key});

  @override
  State<StockOutLogScreen> createState() => _StockOutLogScreenState();
}

class _StockOutLogScreenState extends State<StockOutLogScreen> {
  final TextEditingController searchCtrl = TextEditingController();

  int selectedIndex = 0;
  final double rowHeight = 56;

  DateTime? fromDate;
  DateTime? toDate;
  bool isCustomDateSelected = false;

  List<StockOutLogs> filteredList = [];

  @override
  void initState() {
    super.initState();

    final today = DateTime.now();
    fromDate = DateTime(today.year, today.month, today.day - 7);
    toDate = DateTime(today.year, today.month, today.day);

    searchCtrl.addListener(_applySearch);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<StockOutLogProvider>(context, listen: false);

      await provider.fetchStockOutLog(
        context,
        fromDate: fromDate!,
        toDate: toDate!,
      );

      _applySearch();
    });
  }

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  List<StockOutLogs> _getCurrentList(StockOutLogProvider provider) {
    switch (selectedIndex) {
      case 0:
        return provider.stockLogs;
      default:
        return [];
    }
  }

  void _applySearch() {
    if (!mounted) return;

    final provider = Provider.of<StockOutLogProvider>(
      context,
      listen: false,
    );

    final baseList = _getCurrentList(provider);
    final query = searchCtrl.text.trim().toLowerCase();

    setState(() {
      filteredList = query.isEmpty
          ? List<StockOutLogs>.from(baseList)
          : baseList.where((e) {
        return (e.items?.mealItemName ?? '')
            .toLowerCase()
            .contains(query);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<StockOutLogProvider>(context);

    if (provider.isLoading(LoadingType.stockOutLog)) {
      return const LoadingIndicator();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonFilterHeader(
          segments: provider.stockLogsStatus,
          segmentCounts: [provider.stockLogs.length],
          selectedIndex: selectedIndex,
          onSegmentChanged: (index) {
            setState(() {
              selectedIndex = index;
            });
            _applySearch();
          },
          fromDate: fromDate!,
          toDate: toDate!,
          isCustomDateSelected: isCustomDateSelected,
          onDateChanged: (from, to) async {
            setState(() {
              fromDate = from;
              toDate = to;
              isCustomDateSelected = true;
            });

            await provider.fetchStockOutLog(
              context,
              fromDate: fromDate!,
              toDate: toDate!,
            );

            _applySearch();
          },
          onDateReset: _resetToInitialDate,
          searchController: searchCtrl,
          onSearchClear: () {
            setState(() => searchCtrl.clear());
          },
        ),
        Expanded(
          child: filteredList.isEmpty
              ? CommonEmptyState(
            title: 'No Stock Out Logs Found',
            message: searchCtrl.text.trim().isNotEmpty
                ? 'No stock out records match "${searchCtrl.text.trim()}". Try another search.'
                : 'There are no stock out records available for the selected date range.',
            icon: Icons.inventory_2_outlined,
          )
              : ResponsiveHelper(context).isDesktop
              ? purchaseExpandableTable(provider)
              : _buildMobileStockOutList(),
        ),
      ],
    );
  }

  Future<void> _resetToInitialDate() async {
    final today = DateTime.now();

    setState(() {
      fromDate = DateTime(today.year, today.month - 1, today.day);
      toDate = DateTime(today.year, today.month + 1, today.day);
      isCustomDateSelected = false;
    });

    final provider = Provider.of<StockOutLogProvider>(context, listen: false);

    await provider.fetchStockOutLog(
      context,
      fromDate: fromDate!,
      toDate: toDate!,
    );
  }

  Widget purchaseExpandableTable(StockOutLogProvider provider) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 1.w),
      child: CommonTable(
        headers: const [
          "Name",
          "Category",
          "Order Qty",
          "Deducted Qty",
          "Remaining Stock",
          "Unit",
          "Deduction TimeStamp",
          "Pack Qty",
          "Qty Per Pack",
        ],
        columnWidths: const [
          160,
          140,
          140,
          140,
          140,
          120,
          160,
          140,
          140,
        ],
        rows: filteredList.map((item) {
          return [
            CellWidget(text: item.items?.mealItemName ?? ''),
            CellWidget(text: item.items?.rawMaterialName ?? ''),
            CellWidget(text: item.items?.orderQuantity ?? ''),
            CellWidget(text: item.items?.deductedQty ?? ''),
            CellWidget(text: item.items?.remainingStock ?? ''),
            CellWidget(text: item.items?.unit ?? ''),
            CellWidget(
                text: CommonDateUtils.formatApiDate(
                    item.items?.deductionTimestamp ?? '')),
            CellWidget(text: item.items?.mealItemPackQty ?? ''),
            CellWidget(text: item.items?.rawMaterialQtyPerPack ?? ''),
          ];
        }).toList(),
      ),
    );
  }

  Widget _buildMobileStockOutList() {
    return ListView.separated(
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
      itemCount: filteredList.length,
      separatorBuilder: (_, __) => SizedBox(height: 1.2.h),
      itemBuilder: (context, index) {
        final item = filteredList[index];
        final stock = item.items;

        return TweenAnimationBuilder<double>(
          key: ValueKey(
            '${stock?.mealItemName ?? ''}_${stock?.deductionTimestamp ?? ''}_$index',
          ),
          tween: Tween<double>(begin: 0, end: 1),
          duration: Duration(milliseconds: 250 + (index % 5) * 60),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 12 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.all(3.5.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(8),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ITEM NAME
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(2.5.w),
                      decoration: BoxDecoration(
                        color: gSecondaryColor.withAlpha(20),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        Icons.inventory_2_outlined,
                        color: gSecondaryColor,
                        size: 23,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stock?.mealItemName ?? '-',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: fontSize12,
                              fontFamily: fontBold,
                              color: gBlackColor,
                            ),
                          ),
                          SizedBox(height: 0.4.h),
                          Text(
                            stock?.rawMaterialName ?? '-',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: fontSize10,
                              fontFamily: fontBook,
                              color: gHintTextColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 2.h),
                Divider(color: borderColor, height: 1),
                SizedBox(height: 1.5.h),

                // QUANTITY DETAILS
                Row(
                  children: [
                    Expanded(
                      child: _stockOutMetric(
                        label: 'Order Qty',
                        value: stock?.orderQuantity ?? '-',
                        icon: Icons.shopping_cart_outlined,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: _stockOutMetric(
                        label: 'Deducted Qty',
                        value: stock?.deductedQty ?? '-',
                        icon: Icons.remove_circle_outline,
                        highlight: true,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 1.2.h),

                Row(
                  children: [
                    Expanded(
                      child: _stockOutMetric(
                        label: 'Remaining Stock',
                        value: stock?.remainingStock ?? '-',
                        icon: Icons.inventory_outlined,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: _stockOutMetric(
                        label: 'Unit',
                        value: stock?.unit ?? '-',
                        icon: Icons.straighten_outlined,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 1.5.h),

                // PACK DETAILS
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: gBgColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      _stockOutDetailRow(
                        'Pack Qty',
                        stock?.mealItemPackQty ?? '-',
                      ),
                      SizedBox(height: 1.h),
                      _stockOutDetailRow(
                        'Qty Per Pack',
                        stock?.rawMaterialQtyPerPack ?? '-',
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 1.5.h),

                // TIMESTAMP
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 17,
                      color: gSecondaryColor,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Deduction Timestamp',
                            style: TextStyle(
                              fontSize: fontSize09,
                              fontFamily: fontMedium,
                              color: gHintTextColor,
                            ),
                          ),
                          SizedBox(height: 0.4.h),
                          Text(
                            CommonDateUtils.formatApiDate(
                              stock?.deductionTimestamp ?? '',
                            ),
                            style: TextStyle(
                              fontSize: fontSize10,
                              fontFamily: fontMedium,
                              color: gBlackColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _stockOutMetric({
    required String label,
    required String value,
    required IconData icon,
    bool highlight = false,
  }) {
    final color = highlight ? Colors.orange.shade700 : gSecondaryColor;

    return Container(
      padding: EdgeInsets.all(2.5.w),
      decoration: BoxDecoration(
        color: highlight
            ? Colors.orange.withAlpha(12)
            : gSecondaryColor.withAlpha(10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: color),
              SizedBox(width: 1.w),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontSize09,
                    fontFamily: fontMedium,
                    color: gHintTextColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 0.8.h),
          Text(
            value.isEmpty ? '-' : value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: fontSize12,
              fontFamily: fontBold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _stockOutDetailRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: fontSize10,
              fontFamily: fontBook,
              color: gHintTextColor,
            ),
          ),
        ),
        SizedBox(width: 2.w),
        Flexible(
          child: Text(
            value.isEmpty ? '-' : value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: fontSize10,
              fontFamily: fontMedium,
              color: gBlackColor,
            ),
          ),
        ),
      ],
    );
  }
}
