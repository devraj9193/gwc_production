import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../common_widget/awb_popup/awb_popup.dart';
import '../../../common_widget/list/awb_copy_row.dart';
import '../../../common_widget/list/group_title_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/providers/additional_orders_provider.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/customers_list_widgets.dart';
import '../../../widgets/location_labels_buttons.dart';
import '../../../widgets/no_data.dart';
import '../../custom_orders_temp/widgets/notes_popup.dart';
import '../../custom_orders_temp/widgets/order_time_line.dart';
import '../../custom_orders_temp/list_tabs/packed_list_view.dart';
import '../../custom_orders_temp/widgets/upload_pdf_popup.dart';
import '../widgets/order_flags_timeline.dart';
import '../widgets/price_widget.dart';

class PackedListItemsView extends StatefulWidget {
  final String? tapIndex;
  final List<AdditionalOrders> item;
  final UserDetails? userDetails;

  final bool isPacked, isDispatched, isDeliveredAndCancelled, isRto;

  const PackedListItemsView({
    Key? key,
    required this.item,
    this.isPacked = false,
    this.isDispatched = false,
    this.isDeliveredAndCancelled = false,
    this.isRto = false,
    this.tapIndex,
    this.userDetails,
  }) : super(key: key);

  @override
  State<PackedListItemsView> createState() => _PackedListItemsViewState();
}

class _PackedListItemsViewState extends State<PackedListItemsView>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  final anitaUser =
      ShippingMemberStorage.isAnitaUser || ShippingMemberStorage.isDivyaUser;

  Map<String, List<AdditionalOrders>>? cachedGrouped;
  GroupType? lastGroupType;

  final Set<String> uniqueCouriers = {};
  final Set<String> uniqueStatus = {};
  final Set<String> uniqueDoctors = {};

  String getDropdownStatus(String? status) {
    if (status == "1") return "NEW";
    return status ?? "-";
  }

  @override
  void initState() {
    super.initState();
    _updateFilterOptions();
  }

  void _updateFilterOptions() {
    uniqueCouriers.clear();
    uniqueStatus.clear();
    uniqueDoctors.clear();

    for (var item in widget.item) {
      String courier =
      (item.additionalOrderDetails?.courierName ?? '').trim();

      if (courier.isEmpty || courier.toLowerCase() == 'null') {
        courier = 'Unassigned';
      }

      final status = getDropdownStatus(
        item.additionalOrderDetails?.status,
      );

      final doctor = (item.doctorName ?? '').trim();

      if (doctor.isNotEmpty && doctor.toLowerCase() != 'null') {
        uniqueDoctors.add(doctor);
      }

      uniqueCouriers.add(courier);
      uniqueStatus.add(status);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider =
      Provider.of<SearchFilterProvider<AdditionalOrders>>(
        context,
        listen: false,
      );

      provider.setCourierNames(uniqueCouriers);
      provider.setStatusNames(uniqueStatus);
      provider.setDoctorNames(uniqueDoctors); // Important!
    });
  }

  String getCourier(AdditionalOrders item) {
    String courier = (item.additionalOrderDetails?.courierName ?? '').trim();

    if (courier.isEmpty || courier.toLowerCase() == 'null') {
      courier = 'Unassigned';
    }
    return courier;
  }

  Map<String, Map<String, List<AdditionalOrders>>> getGroupedDataFromList(
      List<AdditionalOrders> list) {
    final Map<String, Map<String, List<AdditionalOrders>>> grouped = {};

    for (var item in list) {
      final packed = item.additionalOrderDetails?.pickupScheduledDate ?? '';

      String dateKey;
      if (packed.isEmpty || packed == "null") {
        dateKey = "No Packed Date";
      } else {
        final date = DateTime.tryParse(packed);
        dateKey = date != null
            ? DateFormat("d MMM yyyy").format(date)
            : "Invalid Date";
      }

      final courier = getCourier(item);

      grouped.putIfAbsent(dateKey, () => {});
      grouped[dateKey]!.putIfAbsent(courier, () => []);
      grouped[dateKey]![courier]!.add(item);
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final provider =
        Provider.of<SearchFilterProvider<AdditionalOrders>>(context);

    final isDateGrouping = widget.isPacked || widget.isDispatched;

    final searchText = provider.searchText.toLowerCase();

    final selectedCourier = provider.selectedCourier;
    final selectedStatus = provider.selectedStatus;
    final selectedDoctor = provider.selectedDoctor;

    final filteredList = widget.item.where((item) {
      final courier = getCourier(item);
      final status = getDropdownStatus(item.additionalOrderDetails?.status);

      if (selectedCourier != "All Couriers" && courier != selectedCourier) {
        return false;
      }

      if (selectedStatus != "All Status" && status != selectedStatus) {
        return false;
      }

      final doctor = (item.doctorName ?? '').trim();

      if (selectedDoctor != "All Doctors" && doctor != selectedDoctor) {
        return false;
      }

      return true;
    }).toList();

    final searchResults = filteredList.where((e) {
      return (e.name ?? '').toLowerCase().contains(searchText);
    }).toList();

    return Column(
      children: [
        SearchFilterBar<AdditionalOrders>(
          provider: provider,
          showStatusFilter: widget.isDeliveredAndCancelled ? false : true,
          showDoctorFilter: [1, 2].contains(
            ShippingMemberStorage.doctorAdminValue,
          ),
        ),
        Expanded(
          child: widget.item.isEmpty
              ? const NoData()
              : searchText.isNotEmpty
                  ? ListView.builder(
                      padding:
                          EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
                      itemCount: searchResults.length,
                      itemBuilder: (context, i) =>
                          _buildMainView(searchResults[i], isSearch: true),
                    )
                  : isDateGrouping
                      ? dateGroupingUi(filteredList)
                      : courierGroupingUi(filteredList),
        ),
      ],
    );
  }

  Widget dateGroupingUi(List<AdditionalOrders> filteredList) {
    final groupedData = getGroupedDataFromList(filteredList);

    final List<dynamic> flatList = [];

    groupedData.forEach((date, courierMap) {
      /// 📅 TOTAL COUNT PER DATE
      final totalCount =
          courierMap.values.fold<int>(0, (sum, list) => sum + list.length);

      /// 📅 DATE HEADER
      flatList.add({
        "type": "date",
        "date": date,
        "count": totalCount,
      });

      final courierEntries = courierMap.entries.toList();

      for (int i = 0; i < courierEntries.length; i++) {
        final courier = courierEntries[i].key;
        final list = courierEntries[i].value;

        /// ✅ ADD FULL COURIER GROUP (ONE CARD)
        flatList.add({
          "type": "courierGroup",
          "courier": courier,
          "list": list,
        });
      }

      /// 🔴 DATE DIVIDER
      flatList.add({"type": "dateDivider"});
    });

    return ListView.builder(
      itemCount: flatList.length,
      itemBuilder: (context, index) {
        final item = flatList[index];

        /// 📅 DATE HEADER
        if (item["type"] == "date") {
          return DateCountSummaryRow(
            date: item["date"],
            count: item["count"],
            textColor: gSecondaryColor,
            textSize: fontSize14,
            textFamily: fontBold,
          );
        }

        /// 🚚 COURIER GROUP (ONE CARD)
        if (item["type"] == "courierGroup") {
          final courier = item["courier"];
          final list = item["list"];

          final ids = list
              .map((e) =>
                  int.tryParse(e.additionalOrderDetails?.shippingId ?? ''))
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
                  color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.04)),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                /// 🚚 HEADER (RIGHT ALIGNED)
                DateCountSummaryRow(
                  date: courier,
                  count: list.length,
                  child: LocationLabelsButtons(
                    shipmentIds: ids,
                    showAllLabels: true,
                    orderId: courier,
                    courier: courier,
                    from: 'additional',
                    tabIndex: widget.tapIndex.toString(),
                  ),
                ),
                ...list.map((data) => _buildMainView(data)),
              ],
            ),
          );
        }

        /// 🔴 DATE DIVIDER
        if (item["type"] == "dateDivider") {
          return Padding(
            padding: EdgeInsets.only(bottom: 1.h),
            child: const CommonDivider(color: gSecondaryColor, opacity: 0.5),
          );
        }

        return const SizedBox();
      },
    );
  }

  Widget courierGroupingUi(List<AdditionalOrders> filteredList) {
    final Map<String, List<AdditionalOrders>> courierMap = {};

    for (var item in filteredList) {
      final courier = getCourier(item);
      courierMap.putIfAbsent(courier, () => []).add(item);
    }

    final flatList = [];

    courierMap.forEach((courier, list) {
      flatList.add({"type": "courier", "courier": courier, "list": list});

      for (var item in list) {
        flatList.add({"type": "item", "data": item});
      }

      flatList.add({"type": "divider"});
    });

    return ListView.builder(
      itemCount: flatList.length,
      itemBuilder: (context, index) {
        final item = flatList[index];

        if (item["type"] == "courier") {
          final list = item["list"];

          final ids = list
              .map((e) =>
                  int.tryParse(e.additionalOrderDetails?.shippingId ?? ''))
              .where((id) => id != null)
              .cast<int>()
              .toList();

          return DateCountSummaryRow(
            date: item["courier"],
            count: list.length,
            child: LocationLabelsButtons(
              shipmentIds: ids,
              showAllLabels: true,
              orderId: item["courier"],
              courier: item["courier"],
              from: 'additional',
              tabIndex: widget.tapIndex.toString(),
            ),
          );
        }

        if (item["type"] == "item") {
          return _buildMainView(item["data"]);
        }

        if (item["type"] == "divider") {
          return const CommonDivider(color: gSecondaryColor);
        }

        return const SizedBox();
      },
    );
  }

  Widget _buildMainView(AdditionalOrders data, {bool isSearch = false}) {
    final order = data.additionalOrderDetails;
    final isDesktop = ResponsiveHelper(context).isDesktop;

    return GestureDetector(
      onTap: () {
        final provider = context.read<AdditionalOrdersProvider>();
        provider.setSelectedOrder(data);

        final uri = Uri(
          path: '/additional_details',
          queryParameters: {'tapIndex': widget.tapIndex},
        );

        NavigationHelper.goReplace(context, uri.toString());
      },
      child: Card(
        color: gWhiteColor,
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
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText(data.name ?? "",
                            style: AllListText().headingText()),
                        SelectableText(
                            "${data.city ?? ""}, ${data.state ?? ""}.",
                            style: AllListText().subHeadingText()),
                        if (anitaUser) ...[
                          const SizedBox(height: 3),
                          SelectableText(
                              "${data.phone ?? ""} | ${data.email ?? ""}.",
                              style: AllListText().otherText()),
                        ],
                        SelectableText(order?.status ?? '',
                            style: AllListText().otherText()),
                        AwbCopyRow(awb: order?.awbCode),
                        if (isSearch)
                          buildInfoRow(
                              "Courier Name : ", order?.courierName ?? ''),
                        if (data.notes != null &&
                            data.notes!.toLowerCase() != "null" &&
                            data.notes!.trim().isNotEmpty)
                          SelectableText(
                            data.notes!,
                            style: AllListText()
                                .subHeadingText(clr: Colors.orange),
                          ),
                        PriceWidget(
                          price: data.totalAmount,
                          doctorName: data.doctorName,
                        ),
                        if (widget.isDeliveredAndCancelled)
                          OrderTimeline(
                            createdAt: data.updatedAt,
                            approvedDate: "",
                            packedDate: "",
                            dispatchedDate: "",
                          ),
                        if (widget.isPacked)
                          OrderTimeline(
                            createdAt: data.createdAt,
                            approvedDate: "",
                            packedDate: order?.pickupScheduledDate,
                            dispatchedDate: "",
                          ),
                        if (widget.isDispatched)
                          OrderTimeline(
                            createdAt: data.createdAt,
                            approvedDate: "",
                            packedDate: "",
                            dispatchedDate: order?.etd,
                          ),
                      ],
                    ),
                  ),
                  LocationLabelsButtons(
                    shipmentIds: [int.tryParse(order?.shippingId ?? '') ?? 0],
                    orderId: data.id.toString(),
                    courier: order?.courierName,
                    from: 'additional',
                    showSingleLabel: false,
                    onSingleLabel: () async {
                      final shipmentId = order?.shippingId?.toString().trim();
                      final labelUrl = order?.labelUrl?.trim();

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
                          'from': 'additional',
                        },
                      );

                      NavigationHelper.goReplace(context, uri.toString());
                    },
                    // onSingleLabel: () {
                    //   final uri = Uri(
                    //     path: '/all_orders_label',
                    //     queryParameters: {
                    //       'shipmentId': order?.shippingId.toString(),
                    //       'title': data.name.toString(),
                    //       "tabIndex": widget.tapIndex.toString(),
                    //       "from": 'additional',
                    //     },
                    //   );
                    //
                    //   NavigationHelper.goReplace(context, uri.toString());
                    // },
                    showTrackIcon: true,
                    awb: order?.awbCode,
                    tabIndex: widget.tapIndex.toString(),
                    onAwb: (ShippingMemberStorage.isAnitaUser)
                        ? widget.isPacked
                            ? () {
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (_) => AwbPopup(
                                    parentContext: context,
                                    id: data.additionalOrderDetails?.id
                                        .toString(),
                                    additionalId: data.id,
                                    name: data.name ?? '',
                                    type: "additional",
                                    invalidUsers: true,
                                  ),
                                );
                              }
                            : null
                        : null,
                    onNotes: widget.isPacked
                        ? () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (_) => NotesPopup(
                                id: data.id.toString(),
                                name: data.name ?? '',
                                note: data.notes ?? '',
                                tabIndex: 1,
                                from: "additional",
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
                                  awbNumber:
                                      data.additionalOrderDetails?.awbCode ??
                                          '',
                                  tabIndex: widget.tapIndex ?? ''),
                            );
                          }
                        : null,
                  ),
                ],
              ),
              OrderUserFlagsTimeline(
                isProgramUser: data.isProgramUser,
                isOrientationUser: data.isOrientationUser,
                isFeedbackUser: data.isFeedbackUser,
                signupDate: data.signupDate,
                orientationDate: data.orientationDate,
                feedbackCallDate: data.feedbackCallDate,
                grrDate: data.grrDate,type9BookingDate: data.type9BookingDate,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
