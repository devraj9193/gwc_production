import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:gwc_shipping_web/controller/providers/summary_provider.dart';
import 'package:gwc_shipping_web/utils/navigation_helper.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:gwc_shipping_web/widgets/loading_indicator.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../controller/model/shipping_orders_model/order_lists_model.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../common_widget/list/group_divider.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/widgets.dart';
import '../../widgets/customers_list_widgets.dart';
import 'items_screen.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  DateTime? fromDate;
  DateTime? toDate;

  @override
  void initState() {
    super.initState();

    /// 🔥 Default = Today → Previous 1 Month
    final now = DateTime.now();

    toDate = now;

    /// Handle January edge case properly
    int year = now.month == 1 ? now.year - 1 : now.year;
    int month = now.month == 1 ? 12 : now.month - 1;

    fromDate = DateTime(year, month, now.day);

    Future.microtask(() {
      Provider.of<SummaryProvider>(context, listen: false)
          .getShipmentList(1);
    });
  }

  void _openDateRangePicker() {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: gWhiteColor,
          title: const SelectableText("Select Date Range"),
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

    final provider = Provider.of<SummaryProvider>(context);

    /// Filter list by date range
    List<PendingList> filteredList = [];

    if (fromDate != null && toDate != null) {
      filteredList = provider.pending.where((item) {
        String dateStr = item.patient?.shippingDeliveryDate ?? "";
        if (dateStr.isEmpty) return false;

        // Convert string (dd/MM/yyyy) to DateTime
        DateTime itemDate = DateFormat("dd/MM/yyyy").parse(dateStr);

        return itemDate.isAfter(fromDate!.subtract(const Duration(days: 1))) &&
            itemDate.isBefore(toDate!.add(const Duration(days: 1)));
      }).toList();

      /// ✅ SORT inside the range (Latest → Oldest)
      filteredList.sort((a, b) {
        DateTime dateA =
            DateFormat("dd/MM/yyyy").parse(a.patient!.shippingDeliveryDate!);
        DateTime dateB =
            DateFormat("dd/MM/yyyy").parse(b.patient!.shippingDeliveryDate!);

        return dateA.compareTo(dateB);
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
                  /// 🔥 Syncfusion Range Picker Trigger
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
                          SelectableText(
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
              child: provider.isListLoading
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
                      : filteredList.isEmpty
                          ? Center(
                              child: SelectableText(
                                "No shipments found in selected date range",
                                style: TextStyle(
                                  color: gHintTextColor,
                                  fontSize: fontSize16,
                                  fontFamily: fontMedium,
                                ),
                              ),
                            )

                          /// Show filtered data
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 3.w, vertical: 1.h),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      InkWell(
                                        onTap: () async {
                                          if (provider.selectedUserIds.length ==
                                              filteredList.length) {
                                            // All selected → unselect all
                                            provider.unselectAll();
                                          } else {
                                            // Not all selected → select all
                                            await provider
                                                .selectAll(filteredList);
                                          }
                                        },
                                        child: Row(
                                          children: [
                                            Icon(
                                              provider.selectedUserIds.length ==
                                                      filteredList.length
                                                  ? Icons.check_box
                                                  : Icons
                                                      .check_box_outline_blank,
                                              color: kNumberCircleRed,
                                              size: 3.5.h,
                                            ),
                                            SizedBox(width: 0.5.w),
                                            SelectableText(
                                              provider.selectedUserIds.length ==
                                                      filteredList.length
                                                  ? "Unselect All"
                                                  : "Select All",
                                              style: TextStyle(
                                                color: gHintTextColor,
                                                fontSize: fontSize15,
                                                fontFamily: fontMedium,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Expanded(
                                  child: ListView.builder(
                                    padding: EdgeInsets.only(top: 2.h),
                                    itemCount: filteredList.length,
                                    itemBuilder: (_, i) =>
                                        buildItem(provider, filteredList[i]),
                                  ),
                                ),
                              ],
                            ),
            ),
            if (provider.selectedUserIds.isNotEmpty)
              ButtonWidget(
                text: "Calculate Products",
                onPressed: () {
                  NavigationHelper.push(
                    context,
                    const CombinedProductScreen(),
                  );
                },
                isLoading: false,
                radius: 8,
                // buttonWidth: responsive.isMobile ? 30.w : 15.w,
              ),
            SizedBox(height: 1.h),
          ],
        ),
      ),
    );
  }

  // ---------------- Item Builder ----------------
  Widget buildItem(SummaryProvider provider, PendingList data,
      {bool isLastInGroup = false}) {
    final patient = data.patient;
    final user = patient?.user;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(user?.name ?? '', style: AllListText().headingText()),
                    if ((patient?.updatedAt ?? '').isNotEmpty)
                      buildInfoRow(
                        "Approved Date : ",
                        DateFormat("dd MMM yyyy").format(
                          DateTime.parse(patient!.updatedAt!),
                        ),
                        isDate: true,
                      ),
                    if ((patient?.shippingDeliveryDate ?? '').isNotEmpty)
                      buildInfoRow(
                        "Expected Date : ",
                        DateFormat("dd MMM yyyy").format(
                          DateFormat("dd/MM/yyyy")
                              .parse(patient!.shippingDeliveryDate!),
                        ),
                        isDate: true,
                      ),
                    buildInfoRow(
                        "Location : ", "${patient?.city}, ${patient?.state}"),
                  ],
                ),
              ),
              provider.loadingUserIds.contains(user?.id)
                  ? const LoadingIndicator()
                  : InkWell(
                      onTap: provider.loadingUserIds.contains(user!.id!)
                          ? null
                          : () => provider.toggleSelectUser(user.id!),
                      child: Container(
                        width: 25,
                        height: 25,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                              color: provider.selectedUserIds.contains(user.id)
                                  ? kNumberCircleRed
                                  : gHintTextColor
                                      .withAlpha(AlphaHelper.fromOpacity(0.5))),
                          color: provider.selectedUserIds.contains(user.id)
                              ? kNumberCircleRed
                              : Colors.transparent,
                        ),
                        child: Center(
                          child: provider.selectedUserIds.contains(user.id)
                              ? Icon(
                                  Icons.check,
                                  color: gWhiteColor,
                                  size: 2.5.h,
                                )
                              : null,
                        ),
                      ),
                    ),
            ],
          ),
        ),
        CustomGroupDivider(isLastInGroup: isLastInGroup),
      ],
    );
  }
}
