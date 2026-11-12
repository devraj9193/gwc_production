import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../controller/providers/custom_order_temp_providers.dart';
import '../../utils/constants.dart';
import '../../widgets/text_field_widgets/common_drop_down.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../widgets/widgets.dart';
import 'widgets/custom_order_count.dart';

class CustomOrderMonthSummary extends StatefulWidget {
  final List<CustomOrdersTempList> item;

  const CustomOrderMonthSummary({
    super.key,
    required this.item,
  });

  @override
  State<CustomOrderMonthSummary> createState() =>
      _CustomOrderMonthSummaryState();
}

class _CustomOrderMonthSummaryState extends State<CustomOrderMonthSummary> {
  int? selectedMonth;
  int? selectedYear;

  /// Selected date for week filtering
  DateTime? selectedWeekDate;

  final List<String> months = const [
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December",
  ];

  @override
  void initState() {
    super.initState();

    /// Default = January of current year
    selectedMonth = 1;
    selectedYear = DateTime.now().year;
  }

  /// =====================================================
  /// GET WEEK START DATE
  /// Monday = first day of week
  /// =====================================================
  DateTime _getWeekStart(DateTime date) {
    final dateOnly = DateTime(
      date.year,
      date.month,
      date.day,
    );

    return dateOnly.subtract(
      Duration(days: dateOnly.weekday - DateTime.monday),
    );
  }

  /// =====================================================
  /// GET WEEK END DATE
  /// =====================================================
  DateTime _getWeekEnd(DateTime date) {
    final start = _getWeekStart(date);

    return start.add(const Duration(days: 6));
  }

  /// =====================================================
  /// FORMAT DATE
  /// =====================================================
  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year}";
  }

  /// =====================================================
  /// WEEK RANGE TEXT
  /// =====================================================
  String get _weekRangeText {
    if (selectedWeekDate == null) {
      return "Choose Week Date";
    }

    final start = _getWeekStart(selectedWeekDate!);
    final end = _getWeekEnd(selectedWeekDate!);

    return "${_formatDate(start)} - ${_formatDate(end)}";
  }

  /// =====================================================
  /// FILTER FUNCTION
  /// =====================================================
  List<CustomOrdersTempList> _filterItems() {
    final provider = context.watch<CustomOrderTempProviders>();

    if (selectedMonth == null || selectedYear == null) {
      return [];
    }

    final list = provider.customData.where((item) {
      final dateStr = item.createdAt;

      if (dateStr == null || dateStr.isEmpty) {
        return false;
      }

      final itemDate = DateTime.parse(dateStr).toLocal();

      /// First filter by Month + Year
      final monthYearMatch =
          itemDate.month == selectedMonth && itemDate.year == selectedYear;

      if (!monthYearMatch) {
        return false;
      }

      /// If no week selected,
      /// show complete selected month
      if (selectedWeekDate == null) {
        return true;
      }

      /// Week filtering
      final weekStart = _getWeekStart(selectedWeekDate!);

      /// End is exclusive
      final weekEndExclusive = _getWeekEnd(selectedWeekDate!).add(
        const Duration(days: 1),
      );

      return !itemDate.isBefore(weekStart) &&
          itemDate.isBefore(weekEndExclusive);
    }).toList();

    /// Latest orders first
    list.sort((a, b) {
      final dateA = DateTime.parse(a.createdAt!).toLocal();
      final dateB = DateTime.parse(b.createdAt!).toLocal();

      return dateB.compareTo(dateA);
    });

    return list;
  }

  /// =====================================================
  /// SELECT WEEK DATE
  /// =====================================================
  Future<void> _selectWeekDate() async {
    if (selectedMonth == null || selectedYear == null) {
      return;
    }

    final initialDate =
        selectedWeekDate ?? DateTime(selectedYear!, selectedMonth!, 1);

    final firstDateOfMonth = DateTime(selectedYear!, selectedMonth!, 1);

    final lastDateOfMonth = DateTime(selectedYear!, selectedMonth! + 1, 0);

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(firstDateOfMonth)
          ? firstDateOfMonth
          : initialDate.isAfter(lastDateOfMonth)
              ? lastDateOfMonth
              : initialDate,
      firstDate: firstDateOfMonth,
      lastDate: lastDateOfMonth,
      helpText: "Select a date",
      cancelText: "CANCEL",
      confirmText: "SELECT",
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(primary: gPrimaryColor)),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        selectedWeekDate = pickedDate;
      });
    }
  }

  /// =====================================================
  /// BUILD
  /// =====================================================
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomOrderTempProviders>();
    final filteredList = _filterItems();
    final itemNames = filteredList.map((e) => e.itemName).toList();
    final itemCounts = buildItemCount(itemNames);
    return Column(
      children: [
        /// =====================================================
        /// HEADER
        /// =====================================================
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            /// =================================================
            /// MONTH DROPDOWN
            /// =================================================
            CommonDropdown(
              label: "Choose Month",
              showCheckIcon: false,
              value: selectedMonth != null ? months[selectedMonth! - 1] : null,
              priority: months,
              isFullBorder: true,
              fullWidth: 14.w,
              onChanged: (val) {
                setState(() {
                  selectedMonth = months.indexOf(val!) + 1;

                  /// Reset week when month changes
                  selectedWeekDate = null;
                });
              },
            ),
            SizedBox(width: 1.w),

            /// =================================================
            /// YEAR DROPDOWN
            /// =================================================
            CommonDropdown(
              label: "Choose Year",
              showCheckIcon: false,
              value: selectedYear?.toString(),
              priority: List.generate(
                  10, (index) => (DateTime.now().year - index).toString()),
              isFullBorder: true,
              fullWidth: 12.w,
              onChanged: (val) {
                setState(() {
                  selectedYear = int.tryParse(val ?? '');

                  /// Reset week when year changes
                  selectedWeekDate = null;
                });
              },
            ),
            SizedBox(width: 1.w),

            /// =====================================================
            /// WEEK DATE SELECTOR
            /// =====================================================
            SizedBox(
              width: 20.w,
              child: CustomTextField(
                controller: TextEditingController(
                    text: selectedWeekDate == null ? '' : _weekRangeText),
                hintText: "Choose Week Date",
                readOnly: true,
                borderType: TextFieldBorderType.full,
                borderClr: Colors.grey.shade400,
                radius: 6,
                contentPadding: 10,
                contentPaddingHeight: 1.6,
                suffixWidget: selectedWeekDate != null
                    ? GestureDetector(
                        onTap: () {
                          setState(() {
                            /// Only remove week selection
                            selectedWeekDate = null;
                          });
                        },
                        child: Icon(
                          Icons.close,
                          size: 2.2.h,
                          color: gHintTextColor,
                        ),
                      )
                    : Icon(
                        Icons.calendar_month_outlined,
                        size: 2.2.h,
                        color: gHintTextColor,
                      ),
                onTap: _selectWeekDate,
              ),
            ),

            /// =================================================
            /// CLEAR
            /// =================================================
            // if (selectedMonth != null ||
            //     selectedYear != null ||
            //     selectedWeekDate != null) ...[
            //   SizedBox(width: 1.5.w),
            //   GestureDetector(
            //     onTap: () {
            //       setState(() {
            //         selectedMonth = null;
            //         selectedYear = null;
            //         selectedWeekDate = null;
            //       });
            //     },
            //     child: Icon(
            //       Icons.close,
            //       size: 2.5.h,
            //       color: gHintTextColor,
            //     ),
            //   ),
            // ],
          ],
        ),
        SizedBox(height: 2.h),

        /// =====================================================
        /// TOTAL ORDERS
        /// =====================================================
        if (filteredList.isNotEmpty)
          SelectableText(
            "Total Orders : ${filteredList.length}",
            style: TextStyle(
              fontFamily: fontMedium,
              fontSize: fontSize12,
              color: gBlackColor,
            ),
          ),

        /// =====================================================
        /// BODY
        /// =====================================================
        provider.isLoading(LoadingType.getShippingOrder)
            ? Center(child: buildCircularIndicator())
            : (selectedMonth == null || selectedYear == null)
                ? _buildCenterText("Please select a month and year")
                : filteredList.isEmpty
                    ? _buildCenterText(
                        selectedWeekDate != null
                            ? "No Orders found in selected week"
                            : "No Orders found in selected month and year",
                      )
                    : SingleChildScrollView(
                        child: buildItemSummaryTable(itemCounts)),
        SizedBox(height: 1.h),
      ],
    );
  }

  /// =====================================================
  /// CENTER TEXT
  /// =====================================================
  Widget _buildCenterText(String text) {
    return Center(
      child: SelectableText(
        text,
        style: TextStyle(
          color: gHintTextColor,
          fontSize: fontSize12,
          fontFamily: fontMedium,
        ),
      ),
    );
  }

  /// =====================================================
  /// ITEM SUMMARY TABLE
  /// =====================================================
  Widget buildItemSummaryTable(Map<String, int> itemCounts) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(8),
        ),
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
          rows: itemCounts.entries
              .map(
                (e) => DataRow(
                  cells: [
                    DataCell(Text(e.key)),
                    DataCell(Text(e.value.toString())),
                  ],
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_sizer/flutter_sizer.dart';
// import 'package:provider/provider.dart';
//
// import '../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
// import '../../controller/providers/custom_order_temp_providers.dart';
// import '../../utils/constants.dart';
// import '../../widgets/text_field_widgets/common_drop_down.dart';
// import '../../widgets/widgets.dart';
// import 'widgets/custom_order_count.dart';
//
// class CustomOrderMonthSummary extends StatefulWidget {
//   final List<CustomOrdersTempList> item;
//
//   const CustomOrderMonthSummary({super.key, required this.item});
//
//   @override
//   State<CustomOrderMonthSummary> createState() =>
//       _CustomOrderMonthSummaryState();
// }
//
// class _CustomOrderMonthSummaryState extends State<CustomOrderMonthSummary> {
//   int? selectedMonth;
//   int? selectedYear;
//
//   final List<String> months = const [
//     "January","February","March","April","May","June",
//     "July","August","September","October","November","December"
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//
//     /// 🔥 Default = January of current year
//     selectedMonth = 1; // January
//     selectedYear = DateTime.now().year;
//   }
//
//   /// =====================================================
//   /// 🔥 FILTER FUNCTION (CLEAN)
//   /// =====================================================
//   List<CustomOrdersTempList> _filterItems() {
//     final provider = context.watch<CustomOrderTempProviders>();
//
//     if (selectedMonth == null || selectedYear == null) return [];
//
//     final list = provider.customData.where((item) {
//       final dateStr = item.createdAt;
//       if (dateStr == null || dateStr.isEmpty) return false;
//
//       final itemDate = DateTime.parse(dateStr).toLocal();
//
//       return itemDate.month == selectedMonth &&
//           itemDate.year == selectedYear;
//     }).toList();
//
//     list.sort((a, b) {
//       final dateA = DateTime.parse(a.createdAt!).toLocal();
//       final dateB = DateTime.parse(b.createdAt!).toLocal();
//       return dateB.compareTo(dateA);
//     });
//
//     return list;
//   }
//
//   /// =====================================================
//   @override
//   Widget build(BuildContext context) {
//     final provider = context.watch<CustomOrderTempProviders>();
//
//     final filteredList = _filterItems();
//
//     return Column(
//       children: [
//         /// =====================================================
//         /// HEADER
//         /// =====================================================
//         Row(
//           children: [
//
//             /// 🔥 MONTH DROPDOWN DIRECT
//             CommonDropdown(
//               label: "Choose Month",
//               showCheckIcon: false,
//               value: selectedMonth != null ? months[selectedMonth! - 1] : null,
//               priority: months,
//               isFullBorder: true,
//               fullWidth: 14.w,
//               onChanged: (val) {
//                 setState(() {
//                   selectedMonth = months.indexOf(val!) + 1;
//                 });
//               },
//             ),
//
//             SizedBox(width: 1.w),
//
//             /// 🔥 YEAR DROPDOWN DIRECT
//             CommonDropdown(
//               label: "Choose Year",
//               showCheckIcon: false,
//               value: selectedYear?.toString(),
//               priority: List.generate(
//                 10,
//                     (index) => (DateTime.now().year - index).toString(),
//               ),
//               isFullBorder: true,
//               fullWidth: 12.w,
//               onChanged: (val) {
//                 setState(() {
//                   selectedYear = int.tryParse(val ?? '');
//                 });
//               },
//             ),
//
//             if (selectedMonth != null) ...[
//               SizedBox(width: 1.5.w),
//               GestureDetector(
//                 onTap: () {
//                   setState(() {
//                     selectedMonth = null;
//                     selectedYear = null;
//                   });
//                 },
//                 child: Icon(Icons.close, size: 2.5.h, color: gHintTextColor),
//               )
//             ]
//           ],
//         ),
//         SizedBox(height: 2.h),
//         if (filteredList.isNotEmpty)
//           SelectableText(
//             "Total Orders : ${filteredList.length}",
//             style: TextStyle(
//               fontFamily: fontMedium,
//               fontSize: fontSize12,
//               color: gBlackColor,
//             ),
//           ),
//         /// =====================================================
//         /// BODY
//         /// =====================================================
//         provider.isLoading(LoadingType.getShippingOrder)
//             ? Center(child: buildCircularIndicator())
//             : (selectedMonth == null || selectedYear == null)
//             ? _buildCenterText("Please select a month and year")
//             : filteredList.isEmpty
//             ? _buildCenterText(
//             "No Orders found in selected month and year")
//             : _buildTable(filteredList),
//         SizedBox(height: 1.h),
//       ],
//     );
//   }
//
//   /// =====================================================
//   Widget _buildCenterText(String text) {
//     return Center(
//       child: SelectableText(
//         text,
//         style: TextStyle(
//           color: gHintTextColor,
//           fontSize: fontSize12,
//           fontFamily: fontMedium,
//         ),
//       ),
//     );
//   }
//
//   /// =====================================================
//   Widget _buildTable(List<CustomOrdersTempList> filteredList) {
//     final itemNames = filteredList.map((e) => e.itemName).toList();
//     final itemCounts = buildItemCount(itemNames);
//
//     return Column(
//       children: [
//         SizedBox(height: 2.h),
//         SingleChildScrollView(
//           child:  buildItemSummaryTable(itemCounts),
//         ),
//       ],
//     );
//   }
//
//   /// =====================================================
//   Widget buildItemSummaryTable(Map<String, int> itemCounts) {
//     return Center(
//       child: Container(
//         margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
//         decoration: BoxDecoration(
//           border: Border.all(color: Colors.grey.shade300),
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: DataTable(
//           headingRowColor: WidgetStateProperty.all(gBgColor),
//           headingTextStyle: TextStyle(
//             fontFamily: fontMedium,
//             fontSize: fontSize14,
//             color: gBlackColor,
//           ),
//           dataTextStyle: TextStyle(
//             fontFamily: fontBook,
//             fontSize: fontSize12,
//             color: gBlackColor,
//           ),
//           columns: const [
//             DataColumn(label: Text("Item Name")),
//             DataColumn(label: Text("Nos")),
//           ],
//           rows: itemCounts.entries
//               .map((e) => DataRow(cells: [
//             DataCell(Text(e.key)),
//             DataCell(Text(e.value.toString())),
//           ]))
//               .toList(),
//         ),
//       ),
//     );
//   }
// }
