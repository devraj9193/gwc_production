import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:gwc_shipping_web/utils/app_config.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/shipping_member_storage.dart';
import '../../../widgets/location_labels_buttons.dart';
import '../../../widgets/no_data.dart';

class PackedListView extends StatefulWidget {
  final List<CustomOrdersTempList> item;
  final UserDetails? userDetails;
  const PackedListView({
    Key? key,
    required this.item,
    this.userDetails,
  }) : super(key: key);

  @override
  State<PackedListView> createState() => _PackedListViewState();
}

class _PackedListViewState extends State<PackedListView> {
  final Map<String, List<CustomOrdersTempList>> groupedData = {};
  final Set<String> uniqueCouriers = {};

  @override
  void initState() {
    super.initState();
    for (var item in widget.item) {
      final courierName = (item.courierPartner ?? '').trim();
      final key = courierName.isNotEmpty ? courierName : 'Unassigned';
      uniqueCouriers.add(key);
      groupedData.putIfAbsent(key, () => []).add(item);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SearchFilterProvider<CustomOrdersTempList>>(context,
              listen: false)
          .setCourierNames(uniqueCouriers);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        Provider.of<SearchFilterProvider<CustomOrdersTempList>>(context);
    final filteredCourier = provider.selectedCourier;
    final searchText = provider.searchText.toLowerCase();

    final filteredData = filteredCourier == "All"
        ? groupedData
        : {filteredCourier: groupedData[filteredCourier] ?? []};

    final isAdmin =
        widget.userDetails?.email == ShippingMemberStorage.adminEmail;

    final searchResults = widget.item.where((e) {
      final nameMatch = (e.name ?? '').toLowerCase().contains(searchText);

      final phoneMatch =
          isAdmin ? (e.phone ?? '').toLowerCase().contains(searchText) : false;

      return nameMatch || phoneMatch;
    }).toList();

    return Column(
      children: [
        SearchFilterBar<CustomOrdersTempList>(provider: provider),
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
                  : ListView(
                      children: filteredData.entries.map((entry) {
                        final ids = entry.value
                            .map((e) =>
                                int.tryParse((e.shipmentId ?? "").trim()))
                            .where((id) => id != null)
                            .cast<int>()
                            .toList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 2.w),
                              child: Row(
                                children: [
                                  Text(entry.key.toUpperCase(),
                                      style: TextStyle(
                                          fontSize: fontSize13,
                                          fontFamily: fontBold,
                                          color: Colors.blue)),
                                  LocationLabelsButtons(
                                    shipmentIds: ids,
                                    showAllLabels: true,
                                    orderId: entry.key,
                                    courier: entry.key,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 1.h),
                            ...entry.value.asMap().entries.map((entryItem) {
                              final index = entryItem.key;
                              final item = entryItem.value;
                              final isLast = index == entry.value.length - 1;

                              return _buildMainView(item,
                                  isLastInGroup: isLast);
                            }),
                            SizedBox(height: 1.5.h),
                          ],
                        );
                      }).toList(),
                    ),
        ),
      ],
    );
  }

  Widget _buildMainView(CustomOrdersTempList data,
      {bool isSearch = false, bool isLastInGroup = false}) {
    final updatedDate = DateTime.tryParse(data.updatedAt ?? '');

    return GestureDetector(
      // onTap: () => Navigator.push(
      //   context,
      //   MaterialPageRoute(
      //     builder: (_) => OrderDetailsScreen(
      //       item: data,
      //       isPacked: widget.isPacked,
      //       isNotPending: widget.isNotPending,
      //     ),
      //   ),
      // ),
      child: Container(
        color: gWhiteColor,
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
                      shape: BoxShape.circle,
                      color: gWhiteColor,
                      border: Border.all(
                          color: gGreyColor
                              .withAlpha(AlphaHelper.fromOpacity(0.5))),
                    ),
                    child: Icon(Icons.person,
                        color:
                            gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                        size: 4.h),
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
                          data.itemName ?? '-',
                          style: AllListText()
                              .subHeadingText(clr: gSecondaryColor),
                        ),
                        Text(
                          "${data.city ?? "-"}, ${data.state ?? "-"}",
                          style: AllListText().subHeadingText(),
                        ),
                        if (widget.userDetails?.email ==
                            ShippingMemberStorage.adminEmail)
                          Text(
                            data.phone ?? "-",
                            style: AllListText().subHeadingText(),
                          ),
                        Row(
                          children: [
                            Text("Status: ", style: AllListText().otherText()),
                            Text(
                              data.status == "1" ? "NEW" : data.status ?? '',
                              style: AllListText().subHeadingText(),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text("Awb Number: ",
                                style: AllListText().otherText()),
                            Text(
                              data.awbNumber ?? '',
                              style: AllListText().subHeadingText(),
                            ),
                            SizedBox(width: 0.5.w),
                            GestureDetector(
                              onTap: () {
                                Clipboard.setData(
                                    ClipboardData(text: data.awbNumber ?? ''));
                                AppConfig()
                                    .showSnackbar(context, "AWB Number Copied");
                              },
                              child: Icon(
                                Icons.copy_sharp,
                                size: 2.h,
                                color: gHintTextColor,
                              ),
                            ),
                          ],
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
                  LocationLabelsButtons(
                    shipmentIds: [int.tryParse(data.shipmentId ?? '') ?? 0],
                    orderId: data.id.toString(),
                    courier: data.courierPartner,
                    showSingleLabel: true,
                    showTrackIcon: true,
                    awb: data.awbNumber,
                  ),
                ],
              ),
            ),
            CustomGroupDivider(isLastInGroup: isLastInGroup),
          ],
        ),
      ),
    );
  }
}
