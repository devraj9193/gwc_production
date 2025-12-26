import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../controller/providers/custom_order_temp_providers.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/widgets.dart';
import 'widgets/custom_order_count.dart';

class CustomOrderSummaryScreen extends StatefulWidget {
  final List<CustomOrdersTempList> item;

  const CustomOrderSummaryScreen({super.key, required this.item});

  @override
  State<CustomOrderSummaryScreen> createState() =>
      _CustomOrderSummaryScreenState();
}

class _CustomOrderSummaryScreenState extends State<CustomOrderSummaryScreen> {
  DateTime? fromDate;
  DateTime? toDate;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<CustomOrderTempProviders>(context, listen: false)
          .fetchOrdersList();
    });
  }

  void _openDateRangePicker() {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: gWhiteColor,
          title: const Text("Select Date Range"),
          titleTextStyle: TextStyle(
            color: gHintTextColor,
            fontSize: fontSize16,
            fontFamily: fontMedium,
          ),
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
              showTodayButton: true,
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
    final responsive = ResponsiveHelper(context);

    final provider = Provider.of<CustomOrderTempProviders>(context);

    /// Filter CustomOrdersTempList by date range
    List<CustomOrdersTempList> filteredList = [];

    if (fromDate != null && toDate != null) {
      filteredList = widget.item.where((item) {
        final dateStr = item.createdAt;
        if (dateStr == null || dateStr.isEmpty) return false;

        final itemDate = DateTime.parse(dateStr).toLocal();

        return itemDate.isAfter(
                DateTime(fromDate!.year, fromDate!.month, fromDate!.day)
                    .subtract(const Duration(days: 1))) &&
            itemDate.isBefore(DateTime(toDate!.year, toDate!.month, toDate!.day)
                .add(const Duration(days: 1)));
      }).toList();

      /// ✅ SORT (Latest → Oldest)
      filteredList.sort((a, b) {
        final dateA = DateTime.parse(a.createdAt!).toLocal();
        final dateB = DateTime.parse(b.createdAt!).toLocal();
        return dateB.compareTo(dateA);
      });
    }

    return Scaffold(
      backgroundColor: gWhiteColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(left: 2.w, right: 2.w, top: 1.h),
              child: buildAppBar(
                () => Navigator.pop(context),
                customAction: true,
                actions: [
                  InkWell(
                    onTap: _openDateRangePicker,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.blueAccent
                            .withAlpha(AlphaHelper.fromOpacity(0.1)),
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
            ),
            Expanded(
              child: provider.isShippingLoading
                  ? Center(child: buildCircularIndicator())

                  /// No date selected
                  : (fromDate == null || toDate == null)
                      ? Center(
                          child: Text(
                            "Please select a date range",
                            style: TextStyle(
                              color: gHintTextColor,
                              fontSize: fontSize16,
                              fontFamily: fontMedium,
                            ),
                          ),
                        )

                      /// No data found
                      : filteredList.isEmpty
                          ? Center(
                              child: Text(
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
                                // 🔥 Extract item names from filtered list
                                final itemNames = filteredList
                                    .map((e) => e.itemName)
                                    .toList();

                                final itemCounts = buildItemCount(itemNames);

                                return Column(
                                  children: [
                                    SizedBox(height: 2.h),
                                    Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                                      child: Text(
                                        "Total Orders : ${filteredList.length}",
                                        style: TextStyle(
                                          fontFamily: fontMedium,
                                          fontSize: fontSize15,
                                          color: gBlackColor,
                                        ),
                                      ),
                                    ),
                                    buildItemSummaryTable(itemCounts),
                                  ],
                                );
                              },
                            ),
            ),
            SizedBox(height: 1.h),
          ],
        ),
      ),
    );
  }

  Widget buildItemSummaryTable(Map<String, int> itemCounts) {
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
              DataColumn(label: Text("Item Name")),
              DataColumn(label: Text("Nos")),
            ],
            rows: itemCounts.entries.map((e) {
              return DataRow(cells: [
                DataCell(Text(e.key)),
                DataCell(Text(e.value.toString())),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }
}
