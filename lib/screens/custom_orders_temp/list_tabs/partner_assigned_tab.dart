import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common_widget/button/common_circle_icon_button.dart';
import '../../../common_widget/list/awb_copy_row.dart';
import '../../../common_widget/list/group_title_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../../controller/providers/custom_order_temp_providers.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/location_labels_buttons.dart';
import '../../../widgets/no_data.dart';
import '../widgets/notes_popup.dart';
import '../widgets/order_time_line.dart';
import '../widgets/previous_order_card.dart';
import '../widgets/update_custom_order_popup.dart';

enum GroupType { courier, date }

class PartnerAssignedTab extends StatefulWidget {
  final String tapIndex;
  final List<CustomOrdersTempList> item;
  final UserDetails? userDetails;
  final bool isPartnerAssigned;
  final String tabIndex;
  final bool isManuallyAssigned;
  const PartnerAssignedTab({
    super.key,
    required this.item,
    this.userDetails,
    required this.tapIndex,
    this.isManuallyAssigned = false,
    this.isPartnerAssigned = false,
    required this.tabIndex,
  });

  @override
  State<PartnerAssignedTab> createState() => _PartnerAssignedTabState();
}

class _PartnerAssignedTabState extends State<PartnerAssignedTab> {
  final Set<String> uniqueCouriers = {};
  final Set<String> uniqueStatus = {};

  @override
  void initState() {
    super.initState();

    for (var item in widget.item) {
      String courier = normalizeCourier(item.courierPartner);

      if (courier.isEmpty || courier.toLowerCase() == 'null') {
        courier = 'Unassigned';
      }

      final status = getDropdownStatus(item.status);

      uniqueCouriers.add(courier);
      uniqueStatus.add(status);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<SearchFilterProvider<CustomOrdersTempList>>(
        context,
        listen: false,
      );

      provider.setCourierNames(uniqueCouriers);
      provider.setStatusNames(uniqueStatus);
    });
  }

  String getDropdownStatus(String? status) {
    if (status == "1") return "NEW";
    return status ?? "-";
  }

  String normalizeCourier(String? name) {
    if (name == null || name.trim().isEmpty || name == "null") {
      return "Unassigned";
    }

    final n = name.toLowerCase();

    if (n.contains("delhivery")) return "Delhivery";
    if (n.contains("blue dart")) return "Blue Dart";
    if (n.contains("amazon")) return "Amazon";

    /// ✅ IMPORTANT: keep original name for others
    return name.trim();
  }

  String getCourier(CustomOrdersTempList item) {
    final courier = (item.courierPartner ?? '').trim();
    return courier.isEmpty || courier == "null" ? "Unassigned" : courier;
  }

  Map<String, Map<String, List<CustomOrdersTempList>>> getGroupedData(
      List<CustomOrdersTempList> list) {
    final Map<String, Map<String, List<CustomOrdersTempList>>> grouped = {};

    /// 🔥 Track duplicates using shipmentId
    final Set<String> seenIds = {};

    for (var item in list) {
      final id = (item.shipmentId ?? "").trim();

      /// 🚫 skip duplicate
      if (seenIds.contains(id)) continue;
      seenIds.add(id);

      final packed = item.packedDate ?? '';

      String dateKey;
      if (packed.isEmpty || packed == "null") {
        dateKey = "No Packed Date";
      } else {
        final date = DateTime.tryParse(packed);
        dateKey = date != null
            ? DateFormat("d MMM yyyy").format(date)
            : "Invalid Date";
      }

      final courier = normalizeCourier(item.courierPartner);

      grouped.putIfAbsent(dateKey, () => {});
      grouped[dateKey]!.putIfAbsent(courier, () => []);
      grouped[dateKey]![courier]!.add(item);
    }

    return grouped;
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

    final filterStatus = provider.selectedStatus;
    final searchText = provider.searchText.toLowerCase();

    final selectedCourier = provider.selectedCourier;
    final selectedStatus = provider.selectedStatus;

    final filteredList = widget.item.where((item) {
      final courier = normalizeCourier(item.courierPartner);

      if (selectedCourier != "All Couriers" && courier != selectedCourier) {
        return false;
      }

      if (selectedStatus != "All Status" &&
          getDropdownStatus(item.status) != selectedStatus) {
        return false;
      }

      return true;
    }).toList();

    final isAdmin = (ShippingMemberStorage.isAnitaUser);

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
            provider: provider, showStatusFilter: true),
        Expanded(
            child: widget.item.isEmpty
                ? const NoData()
                : searchText.isNotEmpty
                    ? ListView.builder(
                        padding: EdgeInsets.symmetric(
                            horizontal: 2.w, vertical: 1.h),
                        itemCount: searchResults.length,
                        itemBuilder: (context, i) =>
                            _buildMainView(searchResults[i], isSearch: true),
                      )
                    : widget.isPartnerAssigned
                        ? dateGroupingUI(filteredList)
                        : courierGroupingUI(filteredList)),
      ],
    );
  }

  List<dynamic> cachedFlatList = [];
  List<CustomOrdersTempList>? lastList;

  Widget dateGroupingUI(List<CustomOrdersTempList> list) {
    final groupedData = getGroupedData(list);

    /// 🔥 SORT DATE KEYS ASCENDING
    final sortedEntries = groupedData.entries.toList()
      ..sort((a, b) {
        DateTime parseDate(String key) {
          if (key == "No Packed Date") return DateTime(1900);
          if (key == "Invalid Date") return DateTime(1900);

          try {
            return DateFormat("d MMM yyyy").parse(key);
          } catch (_) {
            return DateTime(1900);
          }
        }

        return parseDate(a.key).compareTo(parseDate(b.key)); // ASC
      });
    return ListView(
      children: sortedEntries.map((dateEntry) {
        final date = dateEntry.key;
        final courierMap = dateEntry.value;

        final totalCount =
            courierMap.values.fold<int>(0, (sum, list) => sum + list.length);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 📅 DATE
            /// 📅 DATE HEADER WITH COUNT
            DateCountSummaryRow(
              date: date,
              count: totalCount,
              textColor: gSecondaryColor,
              textSize: fontSize14,
              textFamily: fontBold,
            ),

            /// 🚚 COURIERS
            ...courierMap.entries.toList().asMap().entries.map((entry) {
              final courier = entry.value.key;
              final items = entry.value.value;

              final ids = items
                  .map((e) => int.tryParse((e.shipmentId ?? "").trim()))
                  .where((id) => id != null)
                  .cast<int>()
                  .toList();

              return Container(
                margin: EdgeInsets.only(bottom: 2.h, left: 2.w, right: 2.w),
                padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 0.w),
                decoration: BoxDecoration(
                  color: gWhiteColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.grey.shade300),
                  boxShadow: [
                    BoxShadow(
                      color:
                          gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.04)),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    /// 🚚 HEADER
                    DateCountSummaryRow(
                      date: courier,
                      count: items.length,
                      child: LocationLabelsButtons(
                        shipmentIds: ids,
                        showAllLabels: true,
                        orderId: courier,
                        courier: courier,
                        from: 'custom',
                        tabIndex: widget.tapIndex.toString(),
                      ),
                    ),
                    ...items.map((item) => _buildMainView(item)),
                  ],
                ),
              );
            }),

            /// 🔴 DATE DIVIDER
            Padding(
              padding: EdgeInsets.only(bottom: 1.h),
              child: const CommonDivider(color: gSecondaryColor, opacity: 0.5),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget courierGroupingUI(List<CustomOrdersTempList> list) {
    final Map<String, List<CustomOrdersTempList>> courierMap = {};

    for (var item in list) {
      final courier = normalizeCourier(item.courierPartner);
      courierMap.putIfAbsent(courier, () => []).add(item);
    }

    return ListView(
      children: courierMap.entries.map((entry) {
        final courier = entry.key;
        final items = entry.value;

        final ids = list
            .map((e) => int.tryParse(e.shipmentId ?? ''))
            .where((id) => id != null)
            .cast<int>()
            .toList();

        return Column(
          children: [
            DateCountSummaryRow(
              date: courier,
              count: list.length,
              child: LocationLabelsButtons(
                shipmentIds: ids,
                showAllLabels: true,
                orderId: courier,
                courier: courier,
                from: 'custom',
                tabIndex: widget.tapIndex.toString(),
              ),
            ),
            ...items.map((item) {
              return Column(
                children: [
                  /// 🔹 SINGLE ITEM UI (NO CARD INSIDE)
                  _buildMainView(item),

                  if (item == items.last)
                    const CommonDivider(color: gBlueColor, opacity: 0.3),
                ],
              );
            }).toList(),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildMainView(CustomOrdersTempList data, {bool isSearch = false}) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    return Card(
      color: (widget.isPartnerAssigned &&
              (data.labelUrl == null ||
                  data.labelUrl == "null" ||
                  data.labelUrl!.trim().isEmpty))
          ? gBgColor
          : gWhiteColor,
      elevation: 1,
      margin: EdgeInsets.only(
          left: isDesktop ? 1.5.w : 3.w,
          right: isDesktop ? 1.5.w : 3.w,
          bottom: 1.5.h),
      shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 1.5.w : 2.w, vertical: 1.5.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// 🔝 TOP ROW
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                      if (ShippingMemberStorage.isAnitaUser)
                        SelectableText(
                          data.phone ?? "-",
                          style: AllListText().subHeadingText(),
                        ),
                      if (data.awbNumber != null &&
                          data.awbNumber != "null" &&
                          data.awbNumber!.trim().isNotEmpty)
                        AwbCopyRow(awb: data.awbNumber),
                      Row(
                        children: [
                          SelectableText("Status: ",
                              style: AllListText().otherText()),
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 1.w, vertical: 0.5.h),
                            decoration: BoxDecoration(
                              color: _getStatusColor(data)
                                  .withAlpha(AlphaHelper.fromOpacity(0.15)),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              getDropdownStatus(data.status),
                              style: TextStyle(
                                color: _getStatusColor(data),
                                fontSize: fontSize09,
                              ),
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
                  onSingleLabel: () async {
                    final shipmentId = data.shipmentId?.toString().trim();
                    final labelUrl = data.labelUrl?.trim();

                    if (shipmentId == null ||
                        shipmentId.isEmpty ||
                        shipmentId == 'null') {
                      if (labelUrl != null &&
                          labelUrl.isNotEmpty &&
                          labelUrl != 'null') {
                        final uri = Uri.tryParse(labelUrl);

                        if (uri != null &&
                            (uri.scheme == 'http' || uri.scheme == 'https')) {
                          await launchUrl(
                            uri,
                            mode: LaunchMode.externalApplication,
                          );
                        }
                      }
                      return;
                    }

                    final uri = Uri(
                      path: '/all_orders_label',
                      queryParameters: {
                        'shipmentId': shipmentId,
                        'title': data.name.toString(),
                        'tabIndex': widget.tapIndex.toString(),
                        'from': 'custom',
                      },
                    );

                    NavigationHelper.goReplace(context, uri.toString());
                  },
                  from: 'custom',
                  tabIndex: widget.tapIndex.toString(),
                  awb: data.awbNumber,
                  shipmentIds: const [],
                  // onUploadPhotos: () {
                  //   final uri = Uri(
                  //     path: '/custom_details',
                  //     queryParameters: {
                  //       'orderId': data.id.toString(),
                  //       'tapIndex': widget.tabIndex.toString(),
                  //     },
                  //   );
                  //
                  //   NavigationHelper.goReplace(context, uri.toString());
                  // },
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
                  // onAwb: (widget.userDetails?.email ==
                  //         ShippingMemberStorage.adminEmail)
                  //     ? widget.isPartnerAssigned
                  //         ? () {
                  //             showDialog(
                  //               context: context,
                  //               barrierDismissible: false,
                  //               builder: (_) => AwbPopup(
                  //                 parentContext: context,
                  //                 id: data.id.toString(),
                  //                 name: data.name ?? '',
                  //                 type: "custom",invalidUsers: true,
                  //               ),
                  //             );
                  //           }
                  //         : null
                  //     : null,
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
            Padding(
              padding: EdgeInsets.only(bottom: 0.5.h),
              child: const CommonDivider(opacity: 0.2),
            ),
            OrderTimeline(
              createdAt: data.createdAt,
              approvedDate: data.approvedDate,
              packedDate: data.packedDate,
              dispatchedDate: data.dispatchedDate,reassignedDate: data.reassignedDate,
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(CustomOrdersTempList data) {
    final status = getDropdownStatus(data.status).toUpperCase();

    switch (status) {
      case "NEW":
        return const Color(0xff4CAF50); // green

      case "OUT FOR PICKUP":
        return const Color(0xff2196F3); // blue

      case "PICKUP SCHEDULED":
        return const Color(0xff9C27B0); // purple

      case "PICKUP RESCHEDULED":
        return const Color(0xffFFC107); // amber

      case "PICKUP EXCEPTION":
        return const Color(0xffF57C00); // orange

      default:
        return Colors.grey;
    }
  }
}
