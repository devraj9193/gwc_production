import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/controller/model/custom_orders_temp_models/RepeatUserModel.dart';
import 'package:gwc_shipping_web/screens/custom_orders_temp/widgets/previous_order_card.dart';
import 'package:horizontal_data_table/horizontal_data_table.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/no_data.dart';
import '../../profile_screens/purchase_list_screens/create_purchase_request/widgets/common_drop_down.dart';

class RepeatUserListView extends StatefulWidget {
  final List<RepeatUser> item;
  final UserDetails? userDetails;
  const RepeatUserListView({super.key, required this.item, this.userDetails});

  @override
  State<RepeatUserListView> createState() => _RepeatUserListViewState();
}

class _RepeatUserListViewState extends State<RepeatUserListView> {
  final double rowHeight = 6.h;
  final double nameWidth = 220;
  final double placeWidth = 220;
  final double timesWidth = 140;
  final double actionWidth = 120;

  String selectedItemName = "All";
  String getPrimaryItemName(String? itemName) {
    if (itemName == null || itemName.trim().isEmpty) return '-';

    // Split by '+'
    final parts = itemName.split('+');

    // Take first part & clean
    return parts.first.replaceAll(RegExp(r'\(.*?\)'), '').trim();
  }

  DateTime _parseDate(String? date) {
    if (date == null) return DateTime.fromMillisecondsSinceEpoch(0);
    return DateTime.tryParse(date) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }

  List<String> getItemNameList(List<RepeatUser> list) {
    final names =
        list.map((e) => getPrimaryItemName(e.itemName)).toSet().toList();

    names.sort();
    return ["All", ...names];
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider =
        Provider.of<SearchFilterProvider<RepeatUser>>(context);

    final isAdmin =
        widget.userDetails?.email == ShippingMemberStorage.adminEmail;

    List<RepeatUser> filteredList = widget.item.where((item) {
      final searchText = searchProvider.searchText.toLowerCase();

      final nameMatch = (item.name ?? '').toLowerCase().contains(searchText);

      final phoneMatch = isAdmin
          ? (item.phone ?? '').toLowerCase().contains(searchText)
          : false;

      final matchesSearch =
          searchText.isEmpty ? true : (nameMatch || phoneMatch);

      final matchesDate = searchProvider.selectedDate == null
          ? true
          : DateFormat('dd/MM/yyyy')
                  .format(DateTime.parse(item.createdAt ?? '')) ==
              DateFormat('dd/MM/yyyy').format(searchProvider.selectedDate!);

      final primaryItemName = getPrimaryItemName(item.itemName);
      final matchesItem = selectedItemName == "All"
          ? true
          : primaryItemName == selectedItemName;

      return matchesSearch && matchesDate && matchesItem;
    }).toList()

      // ✅ SORT BY HIGHEST NUMBER OF REPEATS
      ..sort((a, b) {
        final aCount = a.previousOrders?.length ?? 0;
        final bCount = b.previousOrders?.length ?? 0;
        return bCount.compareTo(aCount);
      });

    return Column(
      children: [
        /// 🔍 SEARCH BAR
        SearchFilterBar<RepeatUser>(
          provider: searchProvider,
          isPending: true,
          // itemNameFilter: SizedBox(
          //   width: 20.w,
          //   child: CommonDropdown(
          //     label: 'Item',
          //     value: selectedItemName,
          //     priority: getItemNameList(widget.item),
          //     showCheckIcon: false,
          //     isFullBorder: true,
          //     onChanged: (v) {
          //       if (v == null) return;
          //       setState(() {
          //         selectedItemName = v;
          //       });
          //     },
          //   ),
          // ),
        ),

        /// 📊 TABLE
        Expanded(
          child: filteredList.isEmpty
              ? const Center(child: NoData())
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final double screenWidth = constraints.maxWidth;

                    // ✅ COLUMN WEIGHTS (BASED ON HEADING)
                    const int nameFlex = 3;
                    const int placeFlex = 3;
                    const int timesFlex = 2;
                    const int actionFlex = 2;

                    const int totalFlex =
                        nameFlex + placeFlex + timesFlex + actionFlex;

                    // ✅ FLEX → WIDTH
                    final double nameWidth =
                        screenWidth * (nameFlex / totalFlex);
                    final double placeWidth =
                        screenWidth * (placeFlex / totalFlex);
                    final double timesWidth =
                        screenWidth * (timesFlex / totalFlex);
                    final double actionWidth =
                        screenWidth * (actionFlex / totalFlex);

                    final double rightWidth =
                        placeWidth + timesWidth + actionWidth;

                    return Container(
                      width: screenWidth,
                      margin: EdgeInsets.only(
                        left: 2.w,
                        right: 2.w,
                        bottom: 1.h,
                      ),
                      decoration: BoxDecoration(
                        color: gWhiteColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: gHintTextColor.withAlpha(
                            AlphaHelper.fromOpacity(0.3),
                          ),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: HorizontalDataTable(
                          leftHandSideColumnWidth: nameWidth,
                          rightHandSideColumnWidth: rightWidth,
                          itemCount: filteredList.length,
                          itemExtent: rowHeight,
                          isFixedHeader: true,
                          headerWidgets: _buildHeaders(
                            nameWidth,
                            placeWidth,
                            timesWidth,
                            actionWidth,
                          ),
                          leftSideItemBuilder: (c, i) =>
                              _buildLeftRow(filteredList[i], nameWidth),
                          rightSideItemBuilder: (c, i) => _buildRightRow(
                            context,
                            filteredList[i],
                            placeWidth,
                            timesWidth,
                            actionWidth,
                          ),
                          leftHandSideColBackgroundColor: gWhiteColor,
                          rightHandSideColBackgroundColor: gWhiteColor,
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  List<Widget> _buildHeaders(
    double name,
    double place,
    double times,
    double action,
  ) {
    return [
      _header('Name', name),
      _header('Place', place),
      _header('No. of times', times),
      _header('Action', action, showDivider: false),
    ];
  }

  Widget _header(
    String text,
    double width, {
    bool showDivider = true,
  }) {
    return Container(
      width: width,
      height: rowHeight,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: gBgColor,
        border: Border(
          bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
          right: showDivider
              ? BorderSide(color: gHintTextColor.withAlpha(40))
              : BorderSide.none,
        ),
      ),
      child: SelectableText(
        text,
        style: TextStyle(
          fontFamily: fontMedium,
          fontSize: fontSize13,
          color: gBlackColor,
        ),
      ),
    );
  }

  Widget _cell(double width, Widget child) {
    return Container(
      width: width,
      height: rowHeight,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
          right: BorderSide(color: gHintTextColor.withAlpha(40)),
        ),
      ),
      child: child,
    );
  }

  Widget _buildLeftRow(RepeatUser data, double width) {
    return Container(
      width: width,
      height: rowHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
          right: BorderSide(color: gHintTextColor.withAlpha(40)),
        ),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: SelectableText(
          data.name ?? '-',
          maxLines: 1,
          style: TextStyle(
            fontSize: fontSize12,
            fontFamily: fontMedium,
            color: gBlackColor,
          ),
        ),
      ),
    );
  }

  Widget _buildRightRow(
    BuildContext context,
    RepeatUser data,
    double place,
    double times,
    double action,
  ) {
    final repeatCount = data.previousOrders?.length ?? 0;

    return Row(
      children: [
        _cell(
          place,
          SelectableText(
            "${data.city ?? '-'}, ${data.state ?? '-'}",
            style: TextStyle(
              fontSize: fontSize10,
              fontFamily: fontBook,
            ),
          ),
        ),
        _cell(
          times,
          buildRepeatBadge(repeatCount),
        ),
        _cell(
          action,
          Tooltip(
            message: 'Previous Orders',
            child: IconButton(
              icon: Icon(
                Icons.history,
                size: 3.h,
                color: gSecondaryColor,
              ),
              onPressed: () {
                showPreviousOrdersPopup(
                  context,
                  title: data.name ?? '',
                  phone: data.phone ?? '',
                  previousOrders: data.previousOrders,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget buildRepeatBadge(int repeatCount) {
    if (repeatCount <= 1) return const SizedBox();

    return Tooltip(
      message: 'Frequent customer',
      waitDuration: const Duration(milliseconds: 300),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.8, end: 1.0),
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: child,
          );
        },
        child: AnimatedOpacity(
          opacity: 1,
          duration: const Duration(milliseconds: 300),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: kNumberCircleRed,
              borderRadius: BorderRadius.circular(20),
            ),
            child: SelectableText(
              repeatCount.toString(),
              style: TextStyle(
                fontSize: fontSize10,
                fontFamily: fontMedium,
                color: gWhiteColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   final searchProvider =
  //       Provider.of<SearchFilterProvider<RepeatUser>>(context);
  //
  //   final isAdmin =
  //       widget.userDetails?.email == ShippingMemberStorage.adminEmail;
  //
  //   List<RepeatUser> filteredList = widget.item.where((item) {
  //     final searchText = searchProvider.searchText.toLowerCase();
  //
  //     final nameMatch = (item.name ?? '').toLowerCase().contains(searchText);
  //
  //     final phoneMatch = isAdmin
  //         ? (item.phone ?? '').toLowerCase().contains(searchText)
  //         : false;
  //
  //     final matchesSearch =
  //         searchText.isEmpty ? true : (nameMatch || phoneMatch);
  //
  //     final matchesDate = searchProvider.selectedDate == null
  //         ? true
  //         : DateFormat('dd/MM/yyyy')
  //                 .format(DateTime.parse(item.createdAt ?? '')) ==
  //             DateFormat('dd/MM/yyyy').format(searchProvider.selectedDate!);
  //
  //     // ✅ ITEM NAME FILTER
  //     final primaryItemName = getPrimaryItemName(item.itemName);
  //     final matchesItem = selectedItemName == "All"
  //         ? true
  //         : primaryItemName == selectedItemName;
  //
  //     return matchesSearch && matchesDate && matchesItem;
  //   }).toList();
  //
  //   // ✅ SORT BY HIGHEST REPEAT COUNT
  //   ..sort((a, b) {
  //   final aCount = a.previousOrders?.length ?? 0;
  //   final bCount = b.previousOrders?.length ?? 0;
  //   return bCount.compareTo(aCount); // DESC
  //   });
  //
  //   return Column(
  //     children: [
  //       SearchFilterBar<RepeatUser>(
  //         provider: searchProvider,
  //         isPending: true,
  //         // itemNameFilter: SizedBox(
  //         //   width: 20.w,
  //         //   child: CommonDropdown(
  //         //     label: 'Item',
  //         //     value: selectedItemName,
  //         //     priority: getItemNameList(widget.item),
  //         //     showCheckIcon: false,
  //         //     isFullBorder: true,
  //         //     onChanged: (v) {
  //         //       if (v == null) return;
  //         //       setState(() {
  //         //         selectedItemName = v;
  //         //       });
  //         //     },
  //         //   ),
  //         // ),
  //       ),
  //       Expanded(
  //         child: SingleChildScrollView(
  //           child: filteredList.isEmpty
  //               ? const NoData()
  //               : ListView.builder(
  //                   itemCount: filteredList.length,
  //                   shrinkWrap: true,
  //                   physics: const NeverScrollableScrollPhysics(),
  //                   itemBuilder: (context, index) {
  //                     return buildMainView(filteredList[index]);
  //                   },
  //                 ),
  //         ),
  //       ),
  //       // Expanded(
  //       //   child: SingleChildScrollView(
  //       //     child: filteredList.isNotEmpty
  //       //         ? buildGroupedList(filteredList)
  //       //         : const NoData(),
  //       //   ),
  //       // ),
  //     ],
  //   );
  // }

  // Widget buildGroupedList(List<RepeatUser> list) {
  //   // Map<String, List<RepeatUser>> groupByMonth(
  //   //     List<RepeatUser> list,
  //   //     ) {
  //   //   final Map<String, List<RepeatUser>> grouped = {};
  //   //
  //   //   for (final item in list) {
  //   //     if (item.createdAt == null) continue;
  //   //
  //   //     final date = DateTime.tryParse(item.createdAt!);
  //   //     if (date == null) continue;
  //   //
  //   //     // 🔹 Month key (Jan 2025)
  //   //     final monthKey = DateFormat('MMM yyyy').format(date);
  //   //
  //   //     grouped.putIfAbsent(monthKey, () => []);
  //   //     grouped[monthKey]!.add(item);
  //   //   }
  //   //
  //   //   return grouped;
  //   // }
  //   //
  //   // final grouped = groupByMonth(list);
  //
  //   Map<String, List<RepeatUser>> groupByItemName(List<RepeatUser> list) {
  //     final Map<String, List<RepeatUser>> grouped = {};
  //
  //     for (final item in list) {
  //       final key = getPrimaryItemName(item.itemName);
  //
  //       grouped.putIfAbsent(key, () => []);
  //       grouped[key]!.add(item);
  //     }
  //
  //     // ✅ SORT EACH GROUP BY HIGHEST PREVIOUS ORDERS
  //     grouped.forEach((key, items) {
  //       items.sort((a, b) {
  //         final aCount = a.previousOrders?.length ?? 0;
  //         final bCount = b.previousOrders?.length ?? 0;
  //         return bCount.compareTo(aCount); // DESC: 3,2,1
  //       });
  //     });
  //
  //     return grouped;
  //   }
  //
  //   final grouped = groupByItemName(list);
  //
  //   final sortedEntries = grouped.entries.toList()
  //     ..sort((a, b) =>
  //         b.value.length.compareTo(a.value.length)); // most orders first
  //
  //   // final sortedEntries = grouped.entries.toList()
  //   //   ..sort((a, b) {
  //   //     final d1 = DateFormat('MMM yyyy').parse(a.key);
  //   //     final d2 = DateFormat('MMM yyyy').parse(b.key);
  //   //     return d2.compareTo(d1); // latest first
  //   //   });
  //
  //   return ListView(
  //     shrinkWrap: true,
  //     physics: const NeverScrollableScrollPhysics(),
  //     children: sortedEntries.map((entry) {
  //       final date = entry.key;
  //       final items = entry.value;
  //       final count = items.length;
  //
  //       return Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           DateCountSummaryRow(
  //             date: entry.key,
  //             count: count,
  //             child: InkWell(
  //               onTap: () {
  //                 final itemCounts = buildItemCount(
  //                   entry.value.map((e) => e.itemName).toList(),
  //                 );
  //                 showItemSummariesPopup(
  //                   context,
  //                   itemCounts,
  //                   date,
  //                   count.toString(),
  //                 );
  //               },
  //               child: Container(
  //                 padding: const EdgeInsets.all(2),
  //                 margin: EdgeInsets.only(left: 0.5.w),
  //                 decoration: BoxDecoration(
  //                   color: gWhiteColor,
  //                   borderRadius: BorderRadius.circular(6),
  //                   border: Border.all(
  //                     color: newLightGreyColor
  //                         .withAlpha(AlphaHelper.fromOpacity(0.5)),
  //                   ),
  //                 ),
  //                 child: const CommonTooltipWidget(
  //                   message: "Summary",
  //                   isIcon: true,
  //                   iconData: Icons.summarize_outlined,
  //                   iconColor: gSecondaryColor,
  //                   size: 20,
  //                 ),
  //               ),
  //             ),
  //           ),
  //           ListView.builder(
  //             itemCount: items.length,
  //             shrinkWrap: true,
  //             physics: const NeverScrollableScrollPhysics(),
  //             itemBuilder: (context, index) {
  //               return buildMainView(items[index]);
  //             },
  //           ),
  //           const CustomGroupDivider(isLastInGroup: true),
  //           SizedBox(height: 1.h),
  //         ],
  //       );
  //     }).toList(),
  //   );
  // }
  //
  // Widget buildMainView(RepeatUser data) {
  //   return GestureDetector(
  //     onTap: () {},
  //     child: Card(
  //       color: gWhiteColor,
  //       elevation: 1,
  //       shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
  //       margin: EdgeInsets.only(left: 1.5.w, right: 1.5.w, bottom: 1.5.h),
  //       shape: RoundedRectangleBorder(
  //         borderRadius: BorderRadius.circular(6),
  //         side: BorderSide(
  //           color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
  //           width: 1,
  //         ),
  //       ),
  //       child: Padding(
  //         padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
  //         child: Column(
  //           children: [
  //             Row(
  //               crossAxisAlignment: CrossAxisAlignment.center,
  //               children: [
  //                 Expanded(
  //                   child: Column(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       Row(
  //                         children: [
  //                           SelectableText(
  //                             "${data.name}",
  //                             style: AllListText().headingText(),
  //                           ),
  //                           SizedBox(width: 0.5.w),
  //                           Text(
  //                             "${data.city ?? "-"}, ${data.state ?? "-"} - ${data.pincode}.",
  //                             style: AllListText().subHeadingText(),
  //                           ),
  //                           SizedBox(width: 0.5.w),
  //                           Tooltip(
  //                             message: "Previous Orders",
  //                             child: GestureDetector(
  //                               onTap: () {
  //                                 showPreviousOrdersPopup(
  //                                   context,
  //                                   title: data.name ?? '',
  //                                   phone: data.phone ?? '',
  //                                   previousOrders: data.previousOrders,
  //                                 );
  //                               },
  //                               child: Icon(
  //                                 Icons.history,
  //                                 size: 2.5.h,
  //                                 color: gSecondaryColor,
  //                               ),
  //                             ),
  //                           ),
  //                           // ✅ Show ONLY if previous orders > 1
  //                           if ((data.previousOrders?.length ?? 0) > 1) ...[
  //                             Container(
  //                               padding: const EdgeInsets.all(6),
  //                               margin: EdgeInsets.only(left: 0.3.w),
  //                               decoration: const BoxDecoration(
  //                                 color: kNumberCircleRed,
  //                                 shape: BoxShape.circle,
  //                               ),
  //                               child: Text(
  //                                 data.previousOrders!.length.toString(),
  //                                 style: TextStyle(
  //                                   fontSize: fontSize09,
  //                                   fontFamily: fontMedium,
  //                                   color: gWhiteColor,
  //                                 ),
  //                               ),
  //                             ),
  //                           ],
  //                         ],
  //                       ),
  //                       // Text(
  //                       //   data.itemName ?? '',
  //                       //   style: AllListText()
  //                       //       .subHeadingText(clr: gSecondaryColor),
  //                       // ),
  //                       // Text(
  //                       //   "${data.city ?? "-"}, ${data.state ?? "-"} - ${data.pincode}.",
  //                       //   style: AllListText().subHeadingText(),
  //                       // ),
  //                       if (widget.userDetails?.email ==
  //                           ShippingMemberStorage.adminEmail)
  //                         Text(
  //                           data.phone ?? "-",
  //                           style: AllListText().subHeadingText(),
  //                         ),
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             ),
  //             // const CommonDivider(),
  //             // OrderTimeline(
  //             //   createdAt: data.createdAt,
  //             //   approvedDate: data.approvedDate,
  //             //   packedDate: data.packedDate,
  //             //   dispatchedDate: data.dispatchedDate,
  //             //   isPendingList: true,
  //             // ),
  //           ],
  //         ),
  //       ),
  //     ),
  //   );
  // }
  //
  // void showDateRangeSummariesPopup(
  //   BuildContext context,
  //   List<CustomOrdersTempList> item,
  // ) {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (_) => CommonDialog(
  //       title: "Date Range Summary",
  //       content: CustomOrderSummaryScreen(item: item),
  //     ),
  //   );
  // }
  //
  // void showItemSummariesPopup(
  //   BuildContext context,
  //   Map<String, int> itemCounts,
  //   String groupedDate,
  //   String count,
  // ) {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (_) => CommonDialog(
  //       title: groupedDate,
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         children: [
  //           /// 🔹 TOTAL COUNT (TOP)
  //           Center(
  //             child: Padding(
  //               padding: EdgeInsets.only(bottom: 1.5.h),
  //               child: Text(
  //                 "Total Orders : $count",
  //                 textAlign: TextAlign.center,
  //                 style: TextStyle(
  //                   fontFamily: fontMedium,
  //                   fontSize: fontSize14,
  //                   color: gBlackColor,
  //                 ),
  //               ),
  //             ),
  //           ),
  //
  //           /// 🔹 TABLE
  //           SingleChildScrollView(
  //             child: Center(
  //               child: Container(
  //                 margin: EdgeInsets.only(bottom: 2.h),
  //                 decoration: BoxDecoration(
  //                   border: Border.all(
  //                     color: Colors.grey.shade300,
  //                     width: 1,
  //                   ),
  //                   borderRadius: BorderRadius.circular(8),
  //                 ),
  //                 child: ClipRRect(
  //                   borderRadius: BorderRadius.circular(8),
  //                   child: DataTable(
  //                     headingRowColor: WidgetStateProperty.all(gBgColor),
  //                     headingTextStyle: TextStyle(
  //                       fontFamily: fontMedium,
  //                       fontSize: fontSize14,
  //                       color: gBlackColor,
  //                     ),
  //                     dataTextStyle: TextStyle(
  //                       fontFamily: fontBook,
  //                       fontSize: fontSize12,
  //                       color: gBlackColor,
  //                     ),
  //                     columns: const [
  //                       DataColumn(label: Text("Item Name")),
  //                       DataColumn(label: Text("Nos")),
  //                     ],
  //                     rows: itemCounts.entries.map((e) {
  //                       return DataRow(
  //                         cells: [
  //                           DataCell(Text(e.key)),
  //                           DataCell(Text(e.value.toString())),
  //                         ],
  //                       );
  //                     }).toList(),
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
}
