import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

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
import '../widgets/upload_pdf_popup.dart';

enum GroupType { courier, date }

class PackedListView extends StatefulWidget {
  final String tapIndex;
  final List<CustomOrdersTempList> item;
  final UserDetails? userDetails;
  final bool isPartnerAssigned;
  final bool isRto;
  final String tabIndex;
  final bool hideButtons;
  const PackedListView({
    super.key,
    required this.item,
    this.userDetails,
    required this.tapIndex,
    this.isPartnerAssigned = false,this.isRto = false,
    required this.tabIndex,
    this.hideButtons = false,
  });

  @override
  State<PackedListView> createState() => _PackedListViewState();
}

class _PackedListViewState extends State<PackedListView> {
  final Set<String> uniqueCouriers = {};
  final Set<String> uniqueStatus = {};
  final anitaUser = ShippingMemberStorage.isAnitaUser || ShippingMemberStorage.isDivyaUser;

  // ✅ Pagination state
  int _currentPage = 1;
  final int _itemsPerPage = 100;
  ScrollController? _scrollController;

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
          listen: false);

      provider.setCourierNames(uniqueCouriers);
      provider.setStatusNames(uniqueStatus);

      _resetPagination();
    });
  }

  @override
  void dispose() {
    _scrollController?.dispose();
    super.dispose();
  }

  void _resetPagination() {
    setState(() {
      _currentPage = 1;
    });
  }

  // ✅ Get paginated list (100 per page, NO duplicates)
  List<CustomOrdersTempList> _getPaginatedList(
      List<CustomOrdersTempList> fullList) {
    if (fullList.isEmpty) return fullList;

    final startIndex = (_currentPage - 1) * _itemsPerPage;
    final endIndex = (_currentPage * _itemsPerPage).clamp(0, fullList.length);

    if (startIndex >= fullList.length) {
      return [];
    }

    return fullList.sublist(startIndex, endIndex);
  }

  // ✅ Calculate total pages
  int _calculateTotalPages(int totalItems) {
    if (totalItems == 0) return 1;
    return (totalItems / _itemsPerPage).ceil();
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

    return name.trim();
  }

  Map<String, Map<String, List<CustomOrdersTempList>>> getGroupedData(
      List<CustomOrdersTempList> list) {
    final Map<String, Map<String, List<CustomOrdersTempList>>> grouped = {};

    final Set<String> seenIds = {};

    for (var item in list) {
      final id = (item.shipmentId ?? "").trim();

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

  @override
  Widget build(BuildContext context) {
    final provider =
        Provider.of<SearchFilterProvider<CustomOrdersTempList>>(context);

    final searchText = provider.searchText.toLowerCase();
    final selectedCourier = provider.selectedCourier;
    final selectedStatus = provider.selectedStatus;

    // ✅ Apply filters to get filtered list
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

    // ✅ Search results
    final isAdmin = (ShippingMemberStorage.isAnitaUser);
    final searchResults = widget.item.where((e) {
      final nameMatch = (e.name ?? '').toLowerCase().contains(searchText);
      final phoneMatch =
          isAdmin ? (e.phone ?? '').toLowerCase().contains(searchText) : false;

      final statusMatch = selectedStatus == "All Status"
          ? true
          : getDropdownStatus(e.status) == selectedStatus;

      return (nameMatch || phoneMatch) && statusMatch;
    }).toList();

    return Column(
      children: [
        SearchFilterBar<CustomOrdersTempList>(
            provider: provider, showStatusFilter: true),
        Expanded(
          child: widget.item.isEmpty
              ? const NoData()
              : Consumer<SearchFilterProvider<CustomOrdersTempList>>(
                  builder: (context, provider, _) {
                    if (searchText.isNotEmpty) {
                      // ✅ Search mode with pagination
                      final paginatedSearchResults =
                          _getPaginatedList(searchResults);

                      return Column(
                        children: [
                          if (paginatedSearchResults.isNotEmpty &&
                              searchResults.length > _itemsPerPage)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 1.5.w,
                                vertical: 0.5.h,
                              ),
                              alignment: Alignment.centerRight,
                              child: Text(
                                'Showing ${paginatedSearchResults.length} of ${searchResults.length} orders',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          Expanded(
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 2.w, vertical: 1.h),
                              itemCount: paginatedSearchResults.length,
                              itemBuilder: (context, i) {
                                return _buildMainView(paginatedSearchResults[i],
                                    isSearch: true);
                              },
                            ),
                          ),
                        ],
                      );
                    } else {
                      // ✅ Normal mode with pagination
                      final paginatedList = _getPaginatedList(filteredList);

                      return widget.isPartnerAssigned
                          ? dateGroupingUI(paginatedList)
                          : courierGroupingUI(paginatedList);
                    }
                  },
                ),
        ),

        // ✅ Show pagination only if > 100 items (more than 1 page)
        if (widget.item.isNotEmpty && searchText.isEmpty)
          Consumer<SearchFilterProvider<CustomOrdersTempList>>(
            builder: (context, provider, _) {
              final totalItems = widget.item.where((item) {
                final courier = normalizeCourier(item.courierPartner);
                if (provider.selectedCourier != "All Couriers" &&
                    courier != provider.selectedCourier) return false;
                if (provider.selectedStatus != "All Status" &&
                    getDropdownStatus(item.status) != provider.selectedStatus)
                  return false;
                return true;
              }).length;

              final totalPages = _calculateTotalPages(totalItems);

              if (totalPages <= 1) {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: EdgeInsets.only(top: 1.h),
                child: PaginationWidget(
                  currentPage: _currentPage,
                  totalPages: totalPages,
                  onPageChanged: (page) {
                    setState(() {
                      _currentPage = page;
                    });
                    _scrollController?.jumpTo(0);
                  },
                ),
              );
            },
          ),
        SizedBox(height: 1.h),
      ],
    );
  }

  Widget dateGroupingUI(List<CustomOrdersTempList> paginatedList) {
    final groupedData = getGroupedData(paginatedList);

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

        return parseDate(a.key).compareTo(parseDate(b.key));
      });

    return ListView(
      controller: _scrollController,
      children: sortedEntries.map((dateEntry) {
        final date = dateEntry.key;
        final courierMap = dateEntry.value;

        final totalCount =
            courierMap.values.fold<int>(0, (sum, list) => sum + list.length);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DateCountSummaryRow(
              date: date,
              count: totalCount,
              textColor: gSecondaryColor,
              textSize: fontSize14,
              textFamily: fontBold,
            ),
            ...courierMap.entries.map((entry) {
              final courier = entry.key;
              final items = entry.value;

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
            Padding(
              padding: EdgeInsets.only(bottom: 1.h),
              child: const CommonDivider(color: gSecondaryColor, opacity: 0.5),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget courierGroupingUI(List<CustomOrdersTempList> paginatedList) {
    final Map<String, List<CustomOrdersTempList>> courierMap = {};

    for (var item in paginatedList) {
      final courier = normalizeCourier(item.courierPartner);
      courierMap.putIfAbsent(courier, () => []).add(item);
    }

    return ListView(
      controller: _scrollController,
      children: courierMap.entries.map((entry) {
        final courier = entry.key;
        final items = entry.value;

        final ids = items
            .map((e) => int.tryParse(e.shipmentId ?? ''))
            .where((id) => id != null)
            .cast<int>()
            .toList();

        return Column(
          children: [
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
            ...items.map((item) {
              return Column(
                children: [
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

    final rawStatus = data.status?.trim();

    final hasStatus = rawStatus != null &&
        rawStatus.isNotEmpty &&
        rawStatus.toLowerCase() != 'null';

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
                      if (anitaUser) ...[
                        const SizedBox(height: 3),
                        SelectableText(
                            "${data.phone ?? ""} | ${data.email ?? ""}.",
                            style: AllListText().otherText()),
                      ],
                      if (data.awbNumber != null &&
                          data.awbNumber != "null" &&
                          data.awbNumber!.trim().isNotEmpty)
                        AwbCopyRow(awb: data.awbNumber),
                      if (hasStatus)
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
                if (!widget.hideButtons)
                  LocationLabelsButtons(
                    orderId: data.id.toString(),
                    courier: data.courierPartner,
                    showSingleLabel: false,
                    showTrackIcon: data.awbNumber != null &&
                        data.awbNumber!.trim().isNotEmpty &&
                        data.awbNumber!.trim().toLowerCase() != 'null',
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
                    onUploadPdf: widget.isRto
                        ? () {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => UploadPdfPopup(
                            name: data.name ?? "Manual Assign",
                            id: data.id.toString(),
                            awbNumber: data.awbNumber ?? '',
                            tabIndex: widget.tabIndex),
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
              dispatchedDate: data.dispatchedDate,
              reassignedDate: data.reassignedDate,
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
        return const Color(0xff4CAF50);
      case "OUT FOR PICKUP":
        return const Color(0xff2196F3);
      case "PICKUP SCHEDULED":
        return const Color(0xff9C27B0);
      case "PICKUP RESCHEDULED":
        return const Color(0xffFFC107);
      case "PICKUP EXCEPTION":
        return const Color(0xffF57C00);
      default:
        return Colors.grey;
    }
  }
}

// ✅ Pagination Widget
class PaginationWidget extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final Function(int) onPageChanged;

  const PaginationWidget({
    Key? key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  }) : super(key: key);

  List<int> _getVisiblePages() {
    final List<int> pages = [];

    if (totalPages <= 1) return pages;

    pages.add(1);

    if (currentPage > 3) {
      pages.add(-1);
    }

    int start = (currentPage - 1).clamp(2, totalPages);
    int end = (currentPage + 1).clamp(2, totalPages);

    for (int i = start; i <= end; i++) {
      if (!pages.contains(i)) {
        pages.add(i);
      }
    }

    if (currentPage < totalPages - 2) {
      pages.add(-1);
    }

    if (totalPages > 1 && !pages.contains(totalPages)) {
      pages.add(totalPages);
    }

    return pages;
  }

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1) {
      return const SizedBox.shrink();
    }

    final pages = _getVisiblePages();

    return Center(
      child: Container(
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.chevron_left, size: 3.h),
              onPressed:
                  currentPage > 1 ? () => onPageChanged(currentPage - 1) : null,
            ),
            ...pages.map((page) {
              if (page == -1) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text("..."),
                );
              }

              return GestureDetector(
                onTap: () => onPageChanged(page),
                child: Container(
                  decoration: const BoxDecoration(color: gWhiteColor),
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    "$page",
                    style: TextStyle(
                      color:
                          page == currentPage ? gSecondaryColor : gBlackColor,
                      fontFamily: page == currentPage ? fontBold : fontBook,
                      fontSize: page == currentPage ? fontSize16 : fontSize14,
                    ),
                  ),
                ),
              );
            }).toList(),
            IconButton(
              icon: Icon(Icons.chevron_right, size: 3.h),
              onPressed: currentPage < totalPages
                  ? () => onPageChanged(currentPage + 1)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
