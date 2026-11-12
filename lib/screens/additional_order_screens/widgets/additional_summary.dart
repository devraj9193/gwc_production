import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../../controller/providers/additional_orders_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/table_widgets/common_table.dart';
import '../../../widgets/widgets.dart';
import 'summary_calculation.dart';

class AdditionalSummary extends StatefulWidget {
  final List<AdditionalOrders> item;

  const AdditionalSummary({super.key, required this.item});

  @override
  State<AdditionalSummary> createState() => _AdditionalSummaryState();
}

class _AdditionalSummaryState extends State<AdditionalSummary> {
  DateTime? fromDate;
  DateTime? toDate;

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();

    toDate = now;

    /// 🔥 Handle January safely
    int year = now.month == 1 ? now.year - 1 : now.year;
    int month = now.month == 1 ? 12 : now.month - 1;

    fromDate = DateTime(year, month, now.day);
  }

  void _openDateRangePicker() {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: gWhiteColor,
          title: const Text("Select Date Range"),
          content: SizedBox(
            width: 450,
            height: 350,
            child: SfDateRangePicker(
              selectionMode: DateRangePickerSelectionMode.range,
              showActionButtons: true,
              todayHighlightColor: kNumberCircleRed,
              startRangeSelectionColor: kNumberCircleRed,
              endRangeSelectionColor: kNumberCircleRed,
              selectionColor: gSecondaryColor,
              rangeSelectionColor:
                  gSecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
              onSubmit: (value) {
                if (value is PickerDateRange) {
                  setState(() {
                    fromDate = value.startDate;
                    toDate = value.endDate;
                  });
                }
                Navigator.pop(context);
              },
              onCancel: () => Navigator.pop(context),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AdditionalOrdersProvider>(context);

    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 600;

    /// Filter orders by date
    List<AdditionalOrders> filteredList = [];

    if (fromDate != null && toDate != null) {
      filteredList = provider.orders.where((order) {
        if (order.createdAt == null) return false;
        final date = DateTime.parse(order.createdAt!).toLocal();

        return date.isAfter(
                DateTime(fromDate!.year, fromDate!.month, fromDate!.day)
                    .subtract(const Duration(days: 1))) &&
            date.isBefore(DateTime(toDate!.year, toDate!.month, toDate!.day)
                .add(const Duration(days: 1)));
      }).toList();
    }

    final summary = ProductCalculationHelper.mergedItemSummary(filteredList);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: filteredList.isNotEmpty
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.end,
          children: [
            if (filteredList.isNotEmpty)
              SelectableText(
                "Total Orders : ${filteredList.length}",
                style: TextStyle(
                  fontFamily: fontBold,
                  fontSize: fontSize13,
                  color: gBlackColor,
                ),
              ),
            _buildDateRangeButton(isMobile: true),
          ],
        ),
        const SizedBox(height: 8),
        Flexible(
          child: provider.isLoading
              ? Center(child: buildCircularIndicator())
              : (fromDate == null || toDate == null)
                  ? Center(
                      child: SelectableText(
                        "Please select a date range",
                        style: TextStyle(
                          color: gHintTextColor,
                          fontSize: isMobile ? 12 : fontSize16,
                          fontFamily: fontMedium,
                        ),
                      ),
                    )
                  : summary.isEmpty
                      ? Center(
                          child: SelectableText(
                            "No Orders found in selected date range",
                            style: TextStyle(
                              color: gHintTextColor,
                              fontSize: isMobile ? 12 : fontSize16,
                              fontFamily: fontMedium,
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          child: Padding(
                            padding: EdgeInsets.only(top: isMobile ? 4 : 2.h),
                            child: buildItemTable(summary),
                          ),
                        ),
        ),
      ],
    );
  }

  Widget _buildDateRangeButton({required bool isMobile}) {
    return InkWell(
      onTap: _openDateRangePicker,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 8 : 16,
          vertical: isMobile ? 7 : 12,
        ),
        decoration: BoxDecoration(
          color: Colors.blueAccent.withAlpha(
            AlphaHelper.fromOpacity(0.1),
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.date_range,
              color: gHintTextColor,
              size: isMobile ? 16 : 3.h,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                fromDate == null || toDate == null
                    ? 'Select Date Range'
                    : '${DateFormat('dd MMM').format(fromDate!)} - '
                        '${DateFormat('dd MMM').format(toDate!)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: fontMedium,
                  color: gBlackColor,
                  fontSize: isMobile ? 10 : fontSize13,
                ),
              ),
            ),
            if (fromDate != null) ...[
              const SizedBox(width: 4),
              GestureDetector(
                onTap: () {
                  setState(() {
                    fromDate = null;
                    toDate = null;
                  });
                },
                child: Icon(
                  Icons.close,
                  color: gHintTextColor,
                  size: isMobile ? 15 : 3.h,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget buildItemTable(Map<String, Map<String, dynamic>> summary) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 600;

    final rows = summary.entries.map((e) {
      final data = e.value;

      final weight = data['weight']?.toString().trim() ?? '';
      final unit = data['unit']?.toString().trim() ?? '';
      final servings = data['servings']?.toString().trim() ?? '';

      final weightText = [
        if (weight.isNotEmpty && weight != '-') weight,
        if (unit.isNotEmpty &&
            unit != '-' &&
            !weight.toLowerCase().contains(unit.toLowerCase()))
          unit,
      ].join(' ');

      final displayWeight = [
        weightText.isNotEmpty ? weightText : '-',
        if (servings.isNotEmpty && servings != '-')
          servings.toLowerCase().contains('serv')
              ? servings
              : '$servings Servings',
      ].join(' | ');

      return <Widget>[
        Text(
          e.key,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: fontBook,
            fontSize: isMobile ? 10 : fontSize12,
            color: gBlackColor,
          ),
        ),
        Center(
          child: Text(
            (data['qty'] as num).toInt().toString(),
            style: TextStyle(
              fontFamily: fontMedium,
              fontSize: isMobile ? 10 : fontSize12,
              color: gBlackColor,
            ),
          ),
        ),
        Text(
          displayWeight,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: fontBook,
            fontSize: isMobile ? 9 : fontSize12,
            height: 1.2,
            color: gBlackColor,
          ),
        ),
      ];
    }).toList();

    final rowHeight = isMobile ? 48.0 : 56.0;
    final tableHeight = (56 + rows.length * rowHeight)
        .clamp(56.0, isMobile ? 340.0 : 450.0);

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: isMobile ? 4 : 1.h),
      child: SizedBox(
        height: tableHeight,
        child: CommonTable(
          headers: const [
            'Item Name',
            'Qty',
            'Weight',
          ],
          rows: rows,
          columnWidths: isMobile
              ? const [170, 70, 150]
              : const [300, 100, 250],
          rowHeight: rowHeight,
          headerColor: gBgColor,
          border: false,
          hasBottomRadius: true,
        ),
      ),
    );
  }
}
