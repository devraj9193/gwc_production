import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/awb_popup/awb_popup.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/group_title_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../../controller/providers/custom_order_temp_providers.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../utils/app_config.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/location_labels_buttons.dart';
import '../../../widgets/no_data.dart';
import 'group_toggle_widget.dart';
import 'notes_popup.dart';
import 'order_time_line.dart';
import 'previous_order_card.dart';
import 'update_custom_order_popup.dart';

enum GroupType { courier, date }

class PackedListView extends StatefulWidget {
  final String tapIndex;
  final List<CustomOrdersTempList> item;
  final UserDetails? userDetails;
  final bool isPartnerAssigned;
  const PackedListView({
    super.key,
    required this.item,
    this.userDetails,
    required this.tapIndex,
    this.isPartnerAssigned = false,
  });

  @override
  State<PackedListView> createState() => _PackedListViewState();
}

class _PackedListViewState extends State<PackedListView> {
  GroupType selectedGroup = GroupType.courier;

  Map<String, List<CustomOrdersTempList>>? cachedGrouped;
  GroupType? lastGroupType;

  String getDropdownStatus(String? status) {
    if (status == "1") return "NEW";
    return status ?? "-";
  }

  /// 🚀 GROUPING (CACHED)
  Map<String, List<CustomOrdersTempList>> getGroupedData() {
    if (cachedGrouped != null && lastGroupType == selectedGroup) {
      return cachedGrouped!;
    }

    final Map<String, List<CustomOrdersTempList>> map = {};

    for (var item in widget.item) {
      String key;

      if (selectedGroup == GroupType.courier) {
        final courierName = (item.courierPartner ?? '').trim();
        key = courierName.isEmpty || courierName == "null"
            ? 'Unassigned'
            : courierName;
      } else {
        final packed = item.packedDate ?? '';
        if (packed.isEmpty || packed == "null") {
          key = "No Packed Date";
        } else {
          final date = DateTime.tryParse(packed);
          key = date != null
              ? "${date.day}/${date.month}/${date.year}"
              : "Invalid Date";
        }
      }

      map.putIfAbsent(key, () => []).add(item);
    }

    cachedGrouped = map;
    lastGroupType = selectedGroup;

    return map;
  }

  Map<String, List<CustomOrdersTempList>> reorderUnassignedFirst(
      Map<String, List<CustomOrdersTempList>> data) {
    final Map<String, List<CustomOrdersTempList>> ordered = {};

    if (data.containsKey('Unassigned')) {
      ordered['Unassigned'] = data['Unassigned']!;
    }

    data.forEach((key, value) {
      if (key != 'Unassigned') {
        ordered[key] = value;
      }
    });

    return ordered;
  }

  /// 🚀 FLATTEN LIST (KEY FIX FOR PERFORMANCE)
  List<dynamic> buildFlatList(
      Map<String, List<CustomOrdersTempList>> groupedData) {
    final List<dynamic> flatList = [];

    groupedData.forEach((key, list) {
      flatList.add({"type": "header", "key": key, "list": list});

      for (int i = 0; i < list.length; i++) {
        flatList.add(
            {"type": "item", "data": list[i], "isLast": i == list.length - 1});
      }

      flatList.add({"type": "divider"});
    });

    return flatList;
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        Provider.of<SearchFilterProvider<CustomOrdersTempList>>(context);

    final filteredCourier = provider.selectedCourier;
    final filterStatus = provider.selectedStatus;
    final searchText = provider.searchText.toLowerCase();

    final grouped = getGroupedData();

    final Map<String, List<CustomOrdersTempList>> filteredData = {};

    grouped.forEach((groupKey, list) {
      if (selectedGroup == GroupType.courier &&
          filteredCourier != "All Couriers" &&
          groupKey != filteredCourier) return;

      final filteredList = list.where((item) {
        if (filterStatus == "All Status") return true;
        return getDropdownStatus(item.status) == filterStatus;
      }).toList();

      if (filteredList.isNotEmpty) {
        filteredData[groupKey] = filteredList;
      }
    });

    final orderedData = selectedGroup == GroupType.courier
        ? reorderUnassignedFirst(filteredData)
        : filteredData;

    final flatList = buildFlatList(orderedData);

    final isAdmin =
        widget.userDetails?.email == ShippingMemberStorage.adminEmail;

    final searchResults = widget.item.where((e) {
      final nameMatch = (e.name ?? '').toLowerCase().contains(searchText);
      final phoneMatch =
          isAdmin ? (e.phone ?? '').toLowerCase().contains(searchText) : false;

      final statusMatch = filterStatus == "All Status"
          ? true
          : getDropdownStatus(e.status) == filterStatus;

      return (nameMatch || phoneMatch) && statusMatch;
    }).toList();

    return Column(
      children: [
        SearchFilterBar<CustomOrdersTempList>(
          provider: provider,
          showStatusFilter: true,
          child: widget.isPartnerAssigned
              ? GroupToggleWidget(
                  selectedGroup: selectedGroup,
                  onChanged: (index) {
                    setState(() {
                      selectedGroup =
                          index == 0 ? GroupType.courier : GroupType.date;
                      cachedGrouped = null; // 🔥 reset cache
                    });
                  },
                )
              : null,
        ),
        Expanded(
          child: widget.item.isEmpty
              ? const NoData()
              : searchText.isNotEmpty
                  ? ListView.builder(
                      padding:
                          EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                      itemCount: searchResults.length,
                      itemBuilder: (context, i) =>
                          _buildMainView(searchResults[i], isSearch: true),
                    )
                  : ListView.builder(
                      itemCount: flatList.length,
                      itemBuilder: (context, index) {
                        final item = flatList[index];

                        if (item["type"] == "header") {
                          final key = item["key"];
                          final list = item["list"];

                          final ids = list
                              .map((e) =>
                                  int.tryParse((e.shipmentId ?? "").trim()))
                              .where((id) => id != null)
                              .cast<int>()
                              .toList();

                          return DateCountSummaryRow(
                            date: selectedGroup == GroupType.courier
                                ? (key == ''
                                    ? 'Courier Not Assigned'
                                    : key.toUpperCase())
                                : key,
                            count: list.length,
                            child: LocationLabelsButtons(
                              shipmentIds: ids,
                              showAllLabels: true,
                              orderId: key,
                              courier: key,
                              from: 'custom',
                              tabIndex: widget.tapIndex.toString(),
                            ),
                          );
                        }

                        if (item["type"] == "item") {
                          return _buildMainView(
                            item["data"],
                            isLastInGroup: item["isLast"],
                          );
                        }

                        if (item["type"] == "divider") {
                          return Column(
                            children: [
                              SizedBox(height: 1.5.h),
                              const CustomGroupDivider(isLastInGroup: true),
                              SizedBox(height: 1.h),
                            ],
                          );
                        }

                        return const SizedBox();
                      },
                    ),
          // ListView(
          //             children: orderedData.entries.map((entry) {
          //               final ids = entry.value
          //                   .map((e) =>
          //                       int.tryParse((e.shipmentId ?? "").trim()))
          //                   .where((id) => id != null)
          //                   .cast<int>()
          //                   .toList();
          //
          //               return Column(
          //                 crossAxisAlignment: CrossAxisAlignment.start,
          //                 children: [
          //                   DateCountSummaryRow(
          //                     date: selectedGroup == GroupType.courier
          //                         ? (entry.key == '' ? 'Courier Not Assigned' : entry.key.toUpperCase())
          //                         : entry.key,
          //                     count: entry.value.length,
          //                     child: LocationLabelsButtons(
          //                       shipmentIds: ids,
          //                       showAllLabels: true,
          //                       orderId: entry.key,
          //                       courier: entry.key,
          //                       from: 'custom',
          //                       tabIndex: widget.tapIndex.toString(),
          //                     ),
          //                   ),
          //                   ...entry.value.asMap().entries.map((entryItem) {
          //                     final index = entryItem.key;
          //                     final item = entryItem.value;
          //                     final isLast = index == entry.value.length - 1;
          //
          //                     return _buildMainView(item,
          //                         isLastInGroup: isLast);
          //                   }),
          //                   SizedBox(height: 1.5.h),
          //                   const CustomGroupDivider(isLastInGroup: true),
          //                   SizedBox(height: 1.h),
          //                 ],
          //               );
          //             }).toList(),
          //           ),
        ),
      ],
    );
  }

  Widget _buildMainView(CustomOrdersTempList data,
      {bool isSearch = false, bool isLastInGroup = false}) {
    return Card(
      color: (widget.isPartnerAssigned &&
              (data.labelUrl == null ||
                  data.labelUrl == "null" ||
                  data.labelUrl!.trim().isEmpty))
          ? gBgColor
          : gWhiteColor,
      elevation: 1,
      shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
      margin: EdgeInsets.only(left: 1.5.w, right: 1.5.h, bottom: 1.5.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SelectableText(
                            data.name ?? "",
                            style: AllListText().headingText(),
                          ),
                          SizedBox(width: 0.5.w),
                          if (data.isRepeat == "1")
                            GestureDetector(
                              onTap: () {
                                showPreviousOrdersPopup(
                                  context,
                                  phone: data.phone!,
                                  title: data.name ?? '',
                                );
                              },
                              child: Icon(
                                Icons.history,
                                size: 2.5.h,
                                color: gSecondaryColor,
                              ),
                            ),
                        ],
                      ),
                      SelectableText(
                        ItemNameFormatter.format(data.itemName),
                        style:
                            AllListText().subHeadingText(clr: gSecondaryColor),
                      ),
                      SelectableText(
                        "${data.city ?? "-"}, ${data.state ?? "-"}",
                        style: AllListText().subHeadingText(),
                      ),
                      if (widget.userDetails?.email ==
                          ShippingMemberStorage.adminEmail)
                        SelectableText(
                          data.phone ?? "-",
                          style: AllListText().subHeadingText(),
                        ),
                      Row(
                        children: [
                          SelectableText("Status: ",
                              style: AllListText().otherText()),
                          SelectableText(
                            getDropdownStatus(data.status),
                            style: AllListText().subHeadingText(),
                          ),
                        ],
                      ),
                      if (data.awbNumber != null &&
                          data.awbNumber != "null" &&
                          data.awbNumber!.trim().isNotEmpty)
                        Row(
                          children: [
                            SelectableText(
                              "Awb Number: ",
                              style: AllListText().otherText(),
                            ),
                            SelectableText(
                              data.awbNumber!,
                              style: AllListText().subHeadingText(),
                            ),
                            SizedBox(width: 0.5.w),
                            GestureDetector(
                              onTap: () {
                                Clipboard.setData(
                                  ClipboardData(text: data.awbNumber!),
                                );
                                AppConfig().showSnackbar(
                                  context,
                                  "AWB Number Copied",
                                );
                              },
                              child: Icon(
                                Icons.copy_sharp,
                                size: 2.h,
                                color: gHintTextColor,
                              ),
                            ),
                          ],
                        ),
                      if (widget.isPartnerAssigned &&
                          data.notes != null &&
                          data.notes!.toLowerCase() != "null" &&
                          data.notes!.trim().isNotEmpty)
                        SelectableText(
                          data.notes!,
                          style:
                              AllListText().subHeadingText(clr: Colors.orange),
                        ),
                    ],
                  ),
                ),
                LocationLabelsButtons(
                  orderId: data.id.toString(),
                  courier: data.courierPartner,
                  showSingleLabel: false,
                  showTrackIcon: true,
                  from: 'custom',
                  tabIndex: widget.tapIndex.toString(),
                  awb: data.awbNumber,
                  shipmentIds: const [],
                  onPack: (data.courierPartner == null ||
                          data.courierPartner == "" ||
                          data.courierPartner == "null")
                      ? () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) {
                              return Consumer<CustomOrderTempProviders>(
                                builder: (context, provider, _) {
                                  return UpdateCustomOrderPopup(
                                    data: data,
                                    isPacking: provider
                                        .isLoading(LoadingType.updateOrder),
                                    onSubmit: (awb, courier) {
                                      provider.updateOrder(
                                        context,
                                        data.phone ?? '',
                                        awb,
                                        courier,
                                        widget.tapIndex,
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          );
                        }
                      : null,
                  onAwb: (widget.userDetails?.email ==
                          ShippingMemberStorage.adminEmail)
                      ? widget.isPartnerAssigned
                          ? () {
                              showDialog(
                                context: context,
                                barrierDismissible: false,
                                builder: (_) => AwbPopup(
                                  parentContext: context,
                                  id: data.id.toString(),
                                  name: data.name ?? '',
                                  type: "custom",
                                ),
                              );
                            }
                          : null
                      : null,
                  onNotes: widget.isPartnerAssigned
                      ? () {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (_) => NotesPopup(
                              id: data.id.toString(),
                              name: data.name ?? '',
                              note: data.notes ?? '',
                              tabIndex: 1,
                              from: "custom",
                            ),
                          );
                        }
                      : null,
                ),
              ],
            ),
            const CommonDivider(),
            SizedBox(height: 0.5.h),
            OrderTimeline(
              createdAt: data.createdAt,
              approvedDate: data.approvedDate,
              packedDate: data.packedDate,
              dispatchedDate: data.dispatchedDate,
            ),
          ],
        ),
      ),
    );
  }
}
