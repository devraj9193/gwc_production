import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../controller/providers/custom_order_temp_providers.dart';
import '../../utils/constants.dart';
import '../../widgets/text_field_widgets/common_drop_down.dart';
import '../../widgets/widgets.dart';
import 'widgets/custom_order_count.dart';

class CustomOrderMonthSummary extends StatefulWidget {
  final List<CustomOrdersTempList> item;

  const CustomOrderMonthSummary({super.key, required this.item});

  @override
  State<CustomOrderMonthSummary> createState() =>
      _CustomOrderMonthSummaryState();
}

class _CustomOrderMonthSummaryState extends State<CustomOrderMonthSummary> {
  int? selectedMonth;
  int? selectedYear;

  final List<String> months = const [
    "January","February","March","April","May","June",
    "July","August","September","October","November","December"
  ];

  @override
  void initState() {
    super.initState();

    /// 🔥 Default = January of current year
    selectedMonth = 1; // January
    selectedYear = DateTime.now().year;
  }

  /// =====================================================
  /// 🔥 FILTER FUNCTION (CLEAN)
  /// =====================================================
  List<CustomOrdersTempList> _filterItems() {
    final provider = context.watch<CustomOrderTempProviders>();

    if (selectedMonth == null || selectedYear == null) return [];

    final list = provider.customData.where((item) {
      final dateStr = item.createdAt;
      if (dateStr == null || dateStr.isEmpty) return false;

      final itemDate = DateTime.parse(dateStr).toLocal();

      return itemDate.month == selectedMonth &&
          itemDate.year == selectedYear;
    }).toList();

    list.sort((a, b) {
      final dateA = DateTime.parse(a.createdAt!).toLocal();
      final dateB = DateTime.parse(b.createdAt!).toLocal();
      return dateB.compareTo(dateA);
    });

    return list;
  }

  /// =====================================================
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomOrderTempProviders>();

    final filteredList = _filterItems();

    return Column(
      children: [
        /// =====================================================
        /// HEADER
        /// =====================================================
        Row(
          children: [

            /// 🔥 MONTH DROPDOWN DIRECT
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
                });
              },
            ),

            SizedBox(width: 1.w),

            /// 🔥 YEAR DROPDOWN DIRECT
            CommonDropdown(
              label: "Choose Year",
              showCheckIcon: false,
              value: selectedYear?.toString(),
              priority: List.generate(
                10,
                    (index) => (DateTime.now().year - index).toString(),
              ),
              isFullBorder: true,
              fullWidth: 12.w,
              onChanged: (val) {
                setState(() {
                  selectedYear = int.tryParse(val ?? '');
                });
              },
            ),

            if (selectedMonth != null) ...[
              SizedBox(width: 1.5.w),
              GestureDetector(
                onTap: () {
                  setState(() {
                    selectedMonth = null;
                    selectedYear = null;
                  });
                },
                child: Icon(Icons.close, size: 2.5.h, color: gHintTextColor),
              )
            ]
          ],
        ),
        SizedBox(height: 2.h),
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
        Expanded(
          child: provider.isLoading(LoadingType.getShippingOrder)
              ? Center(child: buildCircularIndicator())
              : (selectedMonth == null || selectedYear == null)
              ? _buildCenterText("Please select a month and year")
              : filteredList.isEmpty
              ? _buildCenterText(
              "No Orders found in selected month and year")
              : _buildTable(filteredList),
        ),
        SizedBox(height: 1.h),
      ],
    );
  }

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
  Widget _buildTable(List<CustomOrdersTempList> filteredList) {
    final itemNames = filteredList.map((e) => e.itemName).toList();
    final itemCounts = buildItemCount(itemNames);

    return Column(
      children: [
        SizedBox(height: 2.h),
        Expanded(
          child: SingleChildScrollView(
            child:  buildItemSummaryTable(itemCounts),
          ),
        ),
      ],
    );
  }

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
              .map((e) => DataRow(cells: [
            DataCell(Text(e.key)),
            DataCell(Text(e.value.toString())),
          ]))
              .toList(),
        ),
      ),
    );
  }
}