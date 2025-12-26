import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/navigation_helper.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:gwc_shipping_web/widgets/no_data.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../common_widget/button/pack_action_row.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/providers/custom_order_temp_providers.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/common_dialog.dart';
import '../../ship_rocket_order_list_screens/widget/weight_calculation_data.dart';
import '../../shipping_orders/common_screen/packed_details_dialog.dart';
import '../../summary_screens/custom_order_summary_screen.dart';
import '../../summary_screens/widgets/custom_order_count.dart';

class PendingListView extends StatefulWidget {
  final List<CustomOrdersTempList> item;
  final UserDetails? userDetails;
  const PendingListView({
    Key? key,
    required this.item,
    this.userDetails,
  }) : super(key: key);

  @override
  State<PendingListView> createState() => _PendingListViewState();
}

class _PendingListViewState extends State<PendingListView> {
  String formatItemName(String? name) {
    if (name == null) return '-';

    const replacements = {
      "Acid Healer Combo 1kg":
      "500g Ash gourd Drink Mix + 500g Pomegranate Podi",
      "Gas, Bloat & Indigestion Combo 480g":
      "500g Cumin Podi Drink + 500g Kalonji Mix",
      "Constipation Healer Combo 1kg":
      "500g Dry Fruit blend + 500 g Flax seed podi",
    };

    String result = name;
    replacements.forEach((key, value) {
      result = result.replaceFirst(key, value);
    });

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final searchProvider =
        Provider.of<SearchFilterProvider<CustomOrdersTempList>>(context);

    final isAdmin =
        widget.userDetails?.email == ShippingMemberStorage.adminEmail;

    List<CustomOrdersTempList> filteredList = widget.item.where((item) {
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

      return matchesSearch && matchesDate;
    }).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SearchFilterBar<CustomOrdersTempList>(
            provider: searchProvider,
            isPending: true,
            isOnSummary: (){
              NavigationHelper.push(context, CustomOrderSummaryScreen(item: widget.item));
            },
          ),
          SizedBox(height: 1.h),
          filteredList.isNotEmpty
              ? buildGroupedList(filteredList)
              : const NoData(),

          // filteredList.isNotEmpty ? buildList(filteredList) : const NoData(),
        ],
      ),
    );
  }

  Widget buildGroupedList(List<CustomOrdersTempList> list) {
    Map<String, List<CustomOrdersTempList>> groupByDate(
        List<CustomOrdersTempList> list) {
      final Map<String, List<CustomOrdersTempList>> grouped = {};

      for (var item in list) {
        if (item.createdAt == null) continue;

        DateTime? date = DateTime.tryParse(item.createdAt!);
        if (date == null) continue;

        String dateKey = DateFormat("dd MMM yyyy").format(date);

        if (!grouped.containsKey(dateKey)) {
          grouped[dateKey] = [];
        }

        grouped[dateKey]!.add(item);
      }

      return grouped;
    }

    final grouped = groupByDate(list);

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: grouped.entries.map((entry) {
        final date = entry.key;
        final items = entry.value;
        final count = items.length;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: 1.h, left: 2.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    date,
                    style: TextStyle(
                      fontSize: fontSize14,
                      fontFamily: fontBold,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(width: 0.5.w),
                  count == 0
                      ? const SizedBox()
                      : Container(
                          padding: const EdgeInsets.all(8),
                          margin: EdgeInsets.only(bottom: 0.5.h),
                          decoration: const BoxDecoration(
                            color: kNumberCircleRed,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            count.toString(),
                            style: TextStyle(
                              fontSize: 10.dp,
                              fontFamily: fontMedium,
                              color: gWhiteColor,
                            ),
                          ),
                        ),
                  Tooltip(
                    message: "Summary",
                    triggerMode: TooltipTriggerMode.tap,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 0.8.h, left: 0.5.w),
                      child: InkWell(
                        onTap: () {
                          final itemCounts = buildItemCount(
                            entry.value.map((e) => e.itemName).toList(),
                          );
                          showItemSummariesPopup(context, itemCounts,date);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: gGreyColor
                                    .withAlpha(AlphaHelper.fromOpacity(0.5)),
                                blurRadius: 5,
                                offset: const Offset(1, 2),
                              ),
                            ],
                          ),
                          child: Icon(
                            Icons.summarize_outlined,
                            size: 2.5.h,
                            color: kNumberCircleRed,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // ITEMS UNDER THIS DATE
            ListView.builder(
              itemCount: items.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                final isLastItem = index == items.length - 1;
                return buildMainView(items[index], isLastInGroup: isLastItem);
              },
            ),

            SizedBox(height: 1.h),
          ],
        );
      }).toList(),
    );
  }

  Widget buildList(List<CustomOrdersTempList> pendingList) {
    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 2.h),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: pendingList.length,
      itemBuilder: (context, index) {
        final data = pendingList[index];
        return buildMainView(data);
      },
    );
  }

  Widget buildMainView(CustomOrdersTempList data,
      {bool isLastInGroup = false}) {
    final updatedDate = DateTime.tryParse(data.createdAt ?? '');

    final parsedPrice = double.tryParse(data.price ?? '0') ?? 0.0;
    final matched = subtotalMapping[parsedPrice];
    final isCourier = matched != null;
    final weight = matched?['weight'] ?? 0;

    return GestureDetector(
      onTap: () {
        // Optional: Navigate to details
      },
      child: Container(
        decoration: const BoxDecoration(color: gWhiteColor),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: gWhiteColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: gGreyColor
                              .withAlpha(AlphaHelper.fromOpacity(0.5))),
                    ),
                    child: Icon(
                      Icons.person,
                      color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                      size: 4.h,
                    ),
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.name ?? "",
                          style: AllListText().headingText(),
                        ),
                        Text(
                          formatItemName(data.itemName),
                          style: AllListText()
                              .subHeadingText(clr: gSecondaryColor),
                        ),
                        Text(
                          "${data.city ?? "-"}, ${data.state ?? "-"} - ${data.pincode}.",
                          style: AllListText().subHeadingText(),
                        ),
                        if (widget.userDetails?.email ==
                            ShippingMemberStorage.adminEmail)
                          Text(
                            data.phone ?? "-",
                            style: AllListText().subHeadingText(),
                          ),
                        if (updatedDate != null)
                          Row(
                            children: [
                              Text("Date: ", style: AllListText().otherText()),
                              Text(
                                "${DateFormat('dd MMM yyyy').format(updatedDate)}, "
                                "${DateFormat('hh : mm aa').format(updatedDate)}",
                                style: AllListText().subHeadingText(),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                  PackActionsRow(
                    isPacking: false,
                    isCourier: isCourier,
                    pinCode: data.pincode ?? '',
                    weight: weight.toString(),
                    onPack: () => buildPackedDetails(data),
                  ),
                ],
              ),
            ),
            CustomGroupDivider(
              isLastInGroup: isLastInGroup,
            ),
          ],
        ),
      ),
    );
  }

  // Map<String, int> buildItemCount(List<String?> itemNames) {
  //   final Map<String, int> result = {};
  //
  //   for (final rawName in itemNames) {
  //     if (rawName == null || rawName.trim().isEmpty) continue;
  //
  //     final trimmed = rawName.trim();
  //
  //     // 🔥 Acid Healer Combo → split into 2 items
  //     if (trimmed == "Acid Healer Combo 1kg") {
  //       const items = [
  //         "500g Ash Gourd Drink",
  //         "500g Pomegranate Podi",
  //       ];
  //
  //       for (final item in items) {
  //         result[item] = (result[item] ?? 0) + 1;
  //       }
  //       continue;
  //     }
  //
  //     // 🧹 Normal flow
  //     String cleaned = trimmed
  //         .replaceAll("(", "")
  //         .replaceAll(")", "");
  //
  //     // Split by + or ,
  //     final parts = cleaned.split(RegExp(r"\+|,"));
  //
  //     for (var part in parts) {
  //       final item = part.trim();
  //       if (item.isEmpty) continue;
  //
  //       result[item] = (result[item] ?? 0) + 1;
  //     }
  //   }
  //
  //   return result;
  // }

  void showItemSummariesPopup(
    BuildContext context,
    Map<String, int> itemCounts,
      String groupedDate,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => CommonDialog(
        title: groupedDate,
        content: Center(
          child: SizedBox(
            width: 450,
            child: SingleChildScrollView(
              child: Container(
                margin: EdgeInsets.only(bottom: 2.h),
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.grey.shade300,
                    width: 1,
                  ),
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
                        DataCell(
                          Text(
                            e.value.toString(),
                          ),
                        ),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void buildPackedDetails(CustomOrdersTempList data) {
    final provider =
        Provider.of<CustomOrderTempProviders>(context, listen: false);

    // ✅ Auto-fill fields based on subtotal (if mapped), or clear if not found
    provider.setFieldsBySubtotal(double.tryParse(data.price.toString()) ?? 0);
    showDialog(
      context: context,
      builder: (_) {
        return Consumer<CustomOrderTempProviders>(
          builder: (_, provider, __) => PackedDetailsDialog(
            id: data.id.toString(),
            pinCode: data.pincode ?? '',
            weightController: provider.weightController,
            lengthController: provider.lengthController,
            breadthController: provider.breadthController,
            heightController: provider.heightController,
            isPacking: provider.isCourierPacking,
            onSubmit: () {
              if (provider.weightController.text.isNotEmpty &&
                  provider.lengthController.text.isNotEmpty &&
                  provider.breadthController.text.isNotEmpty &&
                  provider.heightController.text.isNotEmpty) {
                provider.sendStatus(
                  context,
                  data.id.toString(),
                  data.pincode.toString(),
                  isDialog: true,
                );
              } else {
                GwcApi().showSnackBar(
                  context,
                  "Please enter all dimensions",
                  isError: true,
                );
              }
            },
          ),
        );
      },
    );
  }

// Map<String, double> parseItemName(String raw) {
  //   final Map<String, double> result = {};
  //
  //   // Remove brackets
  //   final cleaned = raw.replaceAll('(', '').replaceAll(')', '');
  //
  //   // Split by + and ,
  //   final parts = cleaned.split(RegExp(r'[+,]'));
  //
  //   final beforeRegex =
  //   RegExp(r'(\d+(?:\.\d+)?)\s*(kg|g)\s*(.+)', caseSensitive: false);
  //
  //   final afterRegex =
  //   RegExp(r'(.+?)\s*(\d+(?:\.\d+)?)\s*(kg|g)$', caseSensitive: false);
  //
  //   for (final part in parts) {
  //     final text = part.trim();
  //     if (text.isEmpty) continue;
  //
  //     double weightInGrams = 0;
  //     String name = '';
  //
  //     // Case 1: "500g Item"
  //     final beforeMatch = beforeRegex.firstMatch(text);
  //     if (beforeMatch != null) {
  //       final value = double.tryParse(beforeMatch.group(1)!) ?? 0;
  //       final unit = beforeMatch.group(2)!.toLowerCase();
  //       name = beforeMatch.group(3)!.trim();
  //       weightInGrams = unit == 'kg' ? value * 1000 : value;
  //     }
  //
  //     // Case 2: "Item 1kg"
  //     else {
  //       final afterMatch = afterRegex.firstMatch(text);
  //       if (afterMatch != null) {
  //         name = afterMatch.group(1)!.trim();
  //         final value = double.tryParse(afterMatch.group(2)!) ?? 0;
  //         final unit = afterMatch.group(3)!.toLowerCase();
  //         weightInGrams = unit == 'kg' ? value * 1000 : value;
  //       }
  //     }
  //
  //     if (name.isNotEmpty && weightInGrams > 0) {
  //       result[name] = (result[name] ?? 0) + weightInGrams;
  //     }
  //   }
  //
  //   return result;
  // }
  //
  // Map<String, double> calculateGroupSummary(
  //     List<CustomOrdersTempList> items) {
  //   final Map<String, double> summary = {};
  //
  //   for (final order in items) {
  //     final itemName = order.itemName;
  //     if (itemName == null || itemName.isEmpty) continue;
  //
  //     final parsed = parseItemName(itemName);
  //
  //     parsed.forEach((name, weight) {
  //       summary[name] = (summary[name] ?? 0) + weight;
  //     });
  //   }
  //
  //   return summary;
  // }
  //
  // void showItemSummaryPopup(
  //     BuildContext context,
  //     Map<String, double> summary,
  //     ) {
  //   showDialog(
  //     context: context,
  //     barrierDismissible: false,
  //     builder: (_) => CommonDialog(
  //       title: 'Item Summary',
  //       content: Center(
  //         child: SizedBox(
  //           width: 450,
  //           child: SingleChildScrollView(
  //             child: Container(
  //               margin: EdgeInsets.only(bottom: 2.h),
  //               decoration: BoxDecoration(
  //                 border: Border.all(
  //                   color: Colors.grey.shade300,
  //                   width: 1,
  //                 ),
  //                 borderRadius: BorderRadius.circular(8),
  //               ),
  //               child: ClipRRect(
  //                 borderRadius: BorderRadius.circular(8),
  //                 child: DataTable(
  //                   headingRowColor: MaterialStateProperty.all(
  //                     Colors.grey.shade100,
  //                   ),
  //                   columns: const [
  //                     DataColumn(label: Text("Item Name")),
  //                     DataColumn(label: Text("Weight")),
  //                   ],
  //                   rows: summary.entries.map((e) {
  //                     return DataRow(cells: [
  //                       DataCell(Text(e.key)),
  //                       DataCell(
  //                         Text(
  //                           e.value >= 1000
  //                               ? "${(e.value / 1000).toStringAsFixed(2)} kg"
  //                               : "${e.value.toStringAsFixed(0)} g",
  //                         ),
  //                       ),
  //                     ]);
  //                   }).toList(),
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }
}
