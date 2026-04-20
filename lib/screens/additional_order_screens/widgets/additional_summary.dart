import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../../controller/providers/additional_orders_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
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
      children: [
        Row(
          mainAxisAlignment: filteredList.isNotEmpty
              ? MainAxisAlignment.spaceBetween
              : MainAxisAlignment.end,
          children: [
            filteredList.isNotEmpty
                ? SelectableText(
                    "Total Orders : ${filteredList.length}",
                    style: TextStyle(
                      fontFamily: fontMedium,
                      fontSize: fontSize15,
                      color: gBlackColor,
                    ),
                  )
                : const SizedBox(),
            InkWell(
              onTap: _openDateRangePicker,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color:
                      Colors.blueAccent.withAlpha(AlphaHelper.fromOpacity(0.1)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.date_range,
                      color: gHintTextColor,
                      size: 3.h,
                    ),
                    SizedBox(width: 0.5.w),
                    Text(
                      (fromDate == null || toDate == null)
                          ? "Select Date Range"
                          : "${DateFormat('dd MMM').format(fromDate!)} → ${DateFormat('dd MMM').format(toDate!)}",
                      style: TextStyle(
                        fontFamily: fontMedium,
                        color: gBlackColor,
                        fontSize: fontSize13,
                      ),
                    ),
                    if (fromDate != null) ...[
                      SizedBox(width: 0.5.w),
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
                          size: 3.h,
                        ),
                      )
                    ]
                  ],
                ),
              ),
            )
          ],
        ),
        Expanded(
          child: provider.isLoading
              ? Center(child: buildCircularIndicator())

              /// No date selected
              : (fromDate == null || toDate == null)
                  ? Center(
                      child: SelectableText(
                        "Please select a date range",
                        style: TextStyle(
                          color: gHintTextColor,
                          fontSize: fontSize16,
                          fontFamily: fontMedium,
                        ),
                      ),
                    )

                  /// No data found
                  : summary.isEmpty
                      ? Center(
                          child: SelectableText(
                            "No Orders found in selected date range",
                            style: TextStyle(
                              color: gHintTextColor,
                              fontSize: fontSize16,
                              fontFamily: fontMedium,
                            ),
                          ),
                        )

                      /// Show filtered data
                      : Builder(
                          builder: (_) {
                            return SingleChildScrollView(
                              child: Column(
                                children: [
                                  SizedBox(height: 2.h),
                                  buildItemTable(summary),
                                ],
                              ),
                            );
                          },
                        ),
        ),
      ],
    );
  }

  /// ✅ TABLE UI (Border + Divider + Radius)
  Widget buildItemTable(Map<String, Map<String, double>> summary) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(gBgColor),
            headingTextStyle: TextStyle(
              fontFamily: fontMedium,
              fontSize: fontSize14,
              color: gBlackColor,
            ),
            dataTextStyle: TextStyle(
              fontFamily: fontBook,
              fontSize: fontSize12,
              color: gBlackColor,
            ),
            columns: const [
              DataColumn(label: SelectableText("Item Name")),
              DataColumn(label: SelectableText("Qty")),
              DataColumn(label: SelectableText("Weight")),
            ],
            rows: summary.entries.map((e) {
              return DataRow(cells: [
                DataCell(SelectableText(e.key)),
                DataCell(SelectableText(e.value['qty']!.toInt().toString())),
                DataCell(SelectableText(
                    ProductCalculationHelper.formatWeight(e.value['weight']!))),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }
}
