import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/controller/model/shipping_orders_model/order_lists_model.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/button/pack_action_row.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/group_title_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/providers/order_lists_provider.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/providers/shipping_orders_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/custom_tag_icon.dart';
import '../../../widgets/no_data.dart';
import '../../custom_orders_temp/widgets/order_time_line.dart';
import '../../summary_screens/summary_screen.dart';
import '../common_screen/packed_details_dialog.dart';

class ApprovedList extends StatefulWidget {
  final String? tapIndex;
  final List<PendingList> pendingList;
  const ApprovedList({
    Key? key,
    required this.pendingList,
    this.tapIndex,
  }) : super(key: key);

  @override
  State<ApprovedList> createState() => _ApprovedListState();
}

class _ApprovedListState extends State<ApprovedList> {
  DateTime? getToBePackedDate(PendingList item) {
    final deliveryDateStr = item.patient?.shippingDeliveryDate;
    final updatedAtStr = item.patient?.updatedAt;

    if (deliveryDateStr == null || deliveryDateStr.isEmpty) return null;

    try {
      final deliveryDate = DateFormat("dd/MM/yyyy").parse(deliveryDateStr);

      final etd = int.tryParse(item.patient?.estimatedDeliveryDays ?? '0') ?? 0;

      DateTime packedDate = deliveryDate.subtract(Duration(days: etd));

      /// 🔥 FIX 1: If updatedAt is TODAY → move packed date +1
      if (updatedAtStr != null && updatedAtStr.isNotEmpty) {
        final updatedAt = DateTime.parse(updatedAtStr);
        final today = DateTime.now();

        final isToday = updatedAt.year == today.year &&
            updatedAt.month == today.month &&
            updatedAt.day == today.day;

        if (isToday) {
          packedDate = packedDate.add(const Duration(days: 1));
        }
      }

      /// 🔥 FIX 2: If Sunday → move to Saturday
      if (packedDate.weekday == DateTime.sunday) {
        packedDate = packedDate.subtract(const Duration(days: 1));
      }

      return packedDate;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // final responsive = ResponsiveHelper(context);

    final searchProvider =
        Provider.of<SearchFilterProvider<PendingList>>(context);

    List<PendingList> filteredList = widget.pendingList.where((item) {
      final matchesSearch = item.patient?.user?.name
              ?.toLowerCase()
              .contains(searchProvider.searchText.toLowerCase()) ??
          false;

      final packedDate = getToBePackedDate(item);

      final matchesDate = searchProvider.selectedDate == null
          ? true
          : packedDate != null &&
              DateFormat('dd/MM/yyyy').format(packedDate) ==
                  DateFormat('dd/MM/yyyy').format(searchProvider.selectedDate!);

      return matchesSearch && matchesDate;
    }).toList();

    // ---------- SORT ----------
    filteredList.sort((a, b) {
      final dateA = a.patient?.shippingDeliveryDate;
      final dateB = b.patient?.shippingDeliveryDate;

      if (dateA == null || dateA.isEmpty) return 1;
      if (dateB == null || dateB.isEmpty) return -1;

      return DateFormat("dd/MM/yyyy")
          .parse(dateA)
          .compareTo(DateFormat("dd/MM/yyyy").parse(dateB));
    });

    // // ---------- WIDTH SETUP ----------
    // final screenWidth = MediaQuery.of(context).size.width;
    //
    // final double nameWidth = screenWidth * 0.23;
    // final double approvedWidth = screenWidth * 0.14;
    // final double expectedWidth = screenWidth * 0.14;
    // final double locationWidth = screenWidth * 0.20;
    // final double actionWidth = screenWidth * 0.20;
    //
    // final double rightWidth =
    //     approvedWidth + expectedWidth + locationWidth + actionWidth;

    return Column(
      children: [
        SearchFilterBar<PendingList>(
          provider: searchProvider,
          isPending: true,
          isOnSummary: () {
            NavigationHelper.push(context, const SummaryScreen());
          },
        ),
        Expanded(
          child: SingleChildScrollView(
            child: filteredList.isNotEmpty
                ? buildGroupedList(filteredList)
                : const NoData(),
          ),
        ),
        // Expanded(
        //   child: filteredList.isEmpty
        //       ? const Center(child: NoData())
        //       : Container(
        //           margin: EdgeInsets.only(left: 2.1.w, bottom: 1.h, right: 2.w),
        //           decoration: BoxDecoration(
        //             color: gWhiteColor,
        //             borderRadius: BorderRadius.circular(8),
        //             border: Border.all(
        //               color: gHintTextColor
        //                   .withAlpha(AlphaHelper.fromOpacity(0.3)),
        //             ),
        //           ),
        //           child: ClipRRect(
        //             borderRadius: BorderRadius.circular(8),
        //             child: HorizontalDataTable(
        //               leftHandSideColumnWidth: nameWidth,
        //               rightHandSideColumnWidth: rightWidth,
        //               itemCount: filteredList.length,
        //               itemExtent: rowHeight,
        //               isFixedHeader: true,
        //               headerWidgets: _buildHeaders(
        //                 nameWidth,
        //                 approvedWidth,
        //                 expectedWidth,
        //                 locationWidth,
        //                 actionWidth,
        //               ),
        //               leftSideItemBuilder: (c, i) =>
        //                   _buildLeftRow(filteredList[i], nameWidth),
        //               rightSideItemBuilder: (c, i) => _buildRightRow(
        //                 context,
        //                 filteredList[i],
        //                 approvedWidth,
        //                 expectedWidth,
        //                 locationWidth,
        //                 actionWidth,
        //               ),
        //               leftHandSideColBackgroundColor: Colors.white,
        //               rightHandSideColBackgroundColor: Colors.white,
        //             ),
        //           ),
        //         ),
        // ),
      ],
    );
  }

  Widget buildGroupedList(List<PendingList> list) {
    Map<String, List<PendingList>> groupByPackedDate(List<PendingList> list) {
      final Map<String, List<PendingList>> grouped = {};

      for (var item in list) {
        final packedDate = getToBePackedDate(item);
        if (packedDate == null) continue;

        final dateKey = DateFormat("dd MMM yyyy").format(packedDate);

        grouped.putIfAbsent(dateKey, () => []).add(item);
      }

      return grouped;
    }

    final grouped = groupByPackedDate(list);

    final sortedEntries = grouped.entries.toList()
      ..sort((a, b) {
        final d1 = DateFormat("dd MMM yyyy").parse(a.key);
        final d2 = DateFormat("dd MMM yyyy").parse(b.key);
        return d1.compareTo(d2);
      });

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: sortedEntries.map((entry) {
        final date = entry.key;
        final items = entry.value;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DateCountSummaryRow(
              date: date, // 🔥 TO BE PACKED DATE
              count: items.length,
            ),
            ListView.builder(
              itemCount: items.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                return buildMainView(
                  items[index],
                  isLastInGroup: index == items.length - 1,
                );
              },
            ),
            const CustomGroupDivider(isLastInGroup: true),
            SizedBox(height: 1.h),
          ],
        );
      }).toList(),
    );
  }

  Widget buildMainView(PendingList data, {bool isLastInGroup = false}) {
    return GestureDetector(
      onTap: () {
        context.read<OrderListsProvider>().setSelectedItem(
              id: data.id.toString(),
              tabIndex: widget.tapIndex.toString(),
            );

        NavigationHelper.goReplace(
          context,
          '/shipping-details?id=${data.id}&tab=${widget.tapIndex}',
        );
      },
      child: Card(
        color: gWhiteColor,
        elevation: 1,
        shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
        margin: EdgeInsets.only(left: 1.5.w, right: 1.5.w, bottom: 1.5.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(
            color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
            width: 1,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SelectableText(
                          data.patient?.user?.name ?? '',
                          style: TextStyle(
                            fontSize: fontSize13,
                            color: gBlackColor,
                            fontFamily: fontMedium,
                          ),
                        ),
                        SizedBox(width: 0.5.w),
                        if (data.isJain == "1")
                          const CustomerTagIcon(
                            icon: Icons.eco_outlined,
                            tooltip: "Jain Customer",
                          ),
                        if (data.isJain == "1" && data.userLabelId != "null")
                          SizedBox(width: 0.5.w),
                        if (data.userLabelId != "null")
                          const CustomerTagIcon(
                            icon: Icons.priority_high,
                            tooltip: "Priority",
                          ),
                      ],
                    ),
                    SelectableText(
                      "${data.patient?.city ?? ''}, ${data.patient?.state ?? ''}",
                      style: TextStyle(
                        fontSize: fontSize12,
                        color: gBlackColor,
                        fontFamily: fontBook,
                      ),
                    ),
                    SizedBox(height: 0.4.h),
                    OrderTimeline(
                      createdAt: data.patient?.updatedAt,
                      shippingDeliveryDate: data.patient?.shippingDeliveryDate,
                      approvedDate: "",
                      packedDate: "",
                      dispatchedDate: "",
                      isPendingList: true,
                    ),
                  ],
                ),
              ),
              buildCell(data),
            ],
          ),
        ),
      ),
    );
  }

  // // ================= HEADERS =================
  // List<Widget> _buildHeaders(
  //   double name,
  //   double approved,
  //   double expected,
  //   double location,
  //   double action,
  // ) {
  //   return [
  //     _header('Name', name, true),
  //     _header('Approved Date', approved, true),
  //     _header('Expected Delivery', expected, true),
  //     _header('Location', location, true),
  //     _header('Action', action, false),
  //   ];
  // }
  //
  // Widget _header(String text, double width, bool divider) {
  //   return Container(
  //     width: width,
  //     height: 6.h,
  //     alignment: Alignment.centerLeft,
  //     padding: const EdgeInsets.symmetric(horizontal: 10),
  //     decoration: BoxDecoration(
  //       color: gBgColor,
  //       border: Border(
  //         bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
  //         right: divider
  //             ? BorderSide(color: gHintTextColor.withAlpha(40))
  //             : BorderSide.none,
  //       ),
  //     ),
  //     child: SelectableText(
  //       text,
  //       style: TextStyle(
  //         fontFamily: fontMedium,
  //         fontSize: fontSize13,
  //         color: gHintTextColor,
  //       ),
  //     ),
  //   );
  // }
  //
  // Widget _cell(double width, dynamic child) {
  //   return Container(
  //     width: width,
  //     height: rowHeight,
  //     alignment: Alignment.centerLeft, // ✅ LEFT ALIGN
  //     padding: const EdgeInsets.symmetric(horizontal: 10),
  //     decoration: BoxDecoration(
  //       border: Border(
  //         bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
  //         right: BorderSide(color: gHintTextColor.withAlpha(40)),
  //       ),
  //     ),
  //     child: child is Widget
  //         ? child // ✅ ensure widget also centered
  //         : SelectableText(
  //             child.toString(),
  //             // textAlign: TextAlign.center,
  //             style: TextStyle(
  //               fontSize: fontSize10,
  //               color: gBlackColor,
  //               fontFamily: fontBook,
  //             ),
  //           ),
  //   );
  // }
  //
  // // ================= LEFT COLUMN =================
  // Widget _buildLeftRow(PendingList data, double width) {
  //   return InkWell(
  //     onTap: () => _openDetails(context, data),
  //     child: Container(
  //       width: width,
  //       height: rowHeight,
  //       padding: const EdgeInsets.symmetric(horizontal: 10),
  //       decoration: BoxDecoration(
  //         border: Border(
  //           bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
  //           right: BorderSide(color: gHintTextColor.withAlpha(40)),
  //         ),
  //       ),
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           SelectableText(
  //             data.patient?.user?.name ?? '',
  //             maxLines: 1,
  //             overflow: TextOverflow.ellipsis,
  //             style: TextStyle(
  //               fontSize: fontSize12,
  //               color: gBlackColor,
  //               fontFamily: fontMedium,
  //             ),
  //           ),
  //           if (data.isJain == "1") isJainTest(),
  //           if (data.userLabelId != "null") isPriorityText(),
  //         ],
  //       ),
  //     ),
  //   );
  // }
  //
  // // ================= RIGHT COLUMN =================
  // Widget _buildRightRow(
  //   BuildContext context,
  //   PendingList data,
  //   double approved,
  //   double expected,
  //   double location,
  //   double action,
  // ) {
  //   return InkWell(
  //     onTap: () => _openDetails(context, data),
  //     child: SingleChildScrollView(
  //       scrollDirection: Axis.horizontal,
  //       child: Row(
  //         children: [
  //           _cell(
  //             approved,
  //             data.patient?.updatedAt != null
  //                 ? DateFormat("dd MMM yyyy").format(
  //                     DateTime.parse(data.patient!.updatedAt!),
  //                   )
  //                 : '',
  //           ),
  //           _cell(
  //             expected,
  //             data.patient?.shippingDeliveryDate != null
  //                 ? DateFormat("dd MMM yyyy").format(
  //                     DateFormat("dd/MM/yyyy")
  //                         .parse(data.patient!.shippingDeliveryDate!),
  //                   )
  //                 : '',
  //           ),
  //           _cell(
  //             location,
  //             "${data.patient?.city ?? ''}, ${data.patient?.state ?? ''}",
  //           ),
  //           _cell(
  //             action,
  //             buildCell(data),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // ================= ACTION =================
  Widget buildCell(PendingList data) {
    final provider = Provider.of<ShippingOrdersProvider>(context);

    return PackActionsRow(
      isPacking:
          provider.isPacking && provider.packingItemId == data.id.toString(),
      isCourier: true,
      pinCode: data.patient?.user?.pincode ?? '',
      weight: provider.weightController.text,
      onPack: provider.isPacking
          ? () {}
          : () async {
              provider.packOrder(
                context: context,
                id: data.id.toString(),
                status: "packed",
                reason: "",
                userId: data.patient?.user?.id.toString() ?? '',
                pinCode: data.patient?.user?.pincode ?? '',
                weight: double.parse(provider.weightController.text),
                length: provider.lengthController.text,
                breadth: provider.breadthController.text,
                height: provider.heightController.text,
              );
            },
      onEditAndPack: () async {
        buildPackedDetails(
          data.patient?.user?.id.toString() ?? '',
          data.patient?.user?.pincode ?? '',
          data.id.toString(),
        );
      },
    );
  }

  // ================= PACK DIALOG =================
  void buildPackedDetails(String userId, String pinCode, String id) {
    showDialog(
      context: context,
      builder: (_) {
        return Consumer<ShippingOrdersProvider>(
          builder: (_, provider, __) => PackedDetailsDialog(
            id: id,
            pinCode: pinCode,
            weightController: provider.weightController,
            lengthController: provider.lengthController,
            breadthController: provider.breadthController,
            heightController: provider.heightController,
            isPacking: provider.isPacking,
            onSubmit: () {
              provider.packOrder(
                context: context,
                id: id,
                status: "packed",
                reason: "",
                userId: userId,
                pinCode: pinCode,
                weight: double.parse(provider.weightController.text),
                length: provider.lengthController.text,
                breadth: provider.breadthController.text,
                height: provider.heightController.text,
                isDialog: true,
              );
            },
          ),
        );
      },
    );
  }
}
