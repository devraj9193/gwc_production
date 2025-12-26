import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:gwc_shipping_web/controller/model/shipping_orders_model/order_lists_model.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../common_widget/button/pack_action_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/providers/shipping_orders_provider.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../widgets/no_data.dart';
import '../../../widgets/shipping_grid_view_data.dart';
import '../../summary_screens/summary_screen.dart';
import '../common_screen/fixed_column_widget.dart';
import '../common_screen/packed_details_dialog.dart';
import '../common_screen/scrollable_column_widget.dart';
import '../shipping_details_screen.dart';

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
  List headingList = [
    "Approved Date",
    "Expected Delivery",
    "Location",
    "Action"
  ];

  @override
  Widget build(BuildContext context) {
    final searchProvider =
        Provider.of<SearchFilterProvider<PendingList>>(context);
    List<PendingList> filteredList = widget.pendingList.where((item) {
      final matchesSearch = item.patient?.user?.name
              ?.toLowerCase()
              .contains(searchProvider.searchText.toLowerCase()) ??
          false;

      final matchesDate = searchProvider.selectedDate == null
          ? true
          : DateFormat('dd/MM/yyyy')
                  .format(DateTime.parse("${item.patient?.updatedAt}")) ==
              DateFormat('dd/MM/yyyy').format(searchProvider.selectedDate!);

      return matchesSearch && matchesDate;
    }).toList();

// 🔹 Sort by shippingDeliveryDate (ascending)
    filteredList.sort((a, b) {
      final dateA = a.patient?.shippingDeliveryDate;
      final dateB = b.patient?.shippingDeliveryDate;

      if (dateA == null || dateA.isEmpty) return 1;
      if (dateB == null || dateB.isEmpty) return -1;

      final parsedA = DateFormat("dd/MM/yyyy").parse(dateA);
      final parsedB = DateFormat("dd/MM/yyyy").parse(dateB);

      return parsedA.compareTo(parsedB); // ascending
    });

    return filteredList.isEmpty
        ? const NoData()
        : Column(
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      FixedColumnWidget(
                        rowList: filteredList.map((data) {
                          return DataRow(
                              onSelectChanged: (isSelected) {
                                final uri = Uri(
                                  path: '/shipping-details',
                                  queryParameters: {
                                    "tapIndex":widget.tapIndex,
                                    "userName": data.patient?.user?.name ?? '',
                                    "id": data.id.toString(),
                                    "address": data.patient?.address2 ?? '',
                                    "addressNo": data.patient?.user?.address ?? '',
                                    "city": data.patient?.city ?? '',
                                    "state": data.patient?.state ?? '',
                                    "country": data.patient?.country ?? '',
                                    "pinCode": data.patient?.user?.pincode ?? '',
                                    "userId": data.patient?.user?.id.toString() ?? '',
                                    "status": data.status ?? '',
                                    "finalDiagnosis": data.csDetails!.isEmpty
                                        ? ''
                                        : data.csDetails![0].finalDiagnosis ?? '',
                                    "notes": '',
                                  },
                                );

                                NavigationHelper.goReplace(
                                  context,
                                  uri.toString(),
                                  extra: {
                                    "isJain": data.isJain == "1",
                                    "isPriority": data.userLabelId != "null",
                                  },
                                );

                                // Navigator.of(context).push(
                                //   MaterialPageRoute(
                                //     builder: (ct) => ShippingDetailsScreen(
                                //       userName: data.patient?.user?.name ?? '',
                                //       id: data.id.toString(),
                                //       address: data.patient?.address2 ?? '',
                                //       addressNo:
                                //           data.patient?.user?.address ?? '',
                                //       city: data.patient?.city ?? '',
                                //       state: data.patient?.state ?? '',
                                //       country: data.patient?.country ?? '',
                                //       pinCode:
                                //           data.patient?.user?.pincode ?? '',
                                //       userId:
                                //           data.patient?.user?.id.toString() ??
                                //               '',
                                //       status: data.status ?? '',
                                //       finalDiagnosis: data.csDetails!.isEmpty
                                //           ? ""
                                //           : data.csDetails?[0].finalDiagnosis ??
                                //               '',
                                //       notes: '',
                                //       isJain: data.isJain == "1" ? true : false,
                                //       isPriority: data.userLabelId != "null"
                                //           ? true
                                //           : false,
                                //     ),
                                //   ),
                                // );
                              },
                              cells: [
                                DataCell(Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          data.patient?.user?.name ?? "",
                                          style: AllListText().headingText(),
                                        ),
                                        SizedBox(width: 1.w),
                                        data.isRepeat == "1"
                                            ? isRepeatIcon()
                                            : const SizedBox(),
                                      ],
                                    ),
                                    data.isJain == "1"
                                        ? isJainTest()
                                        : const SizedBox(),
                                    data.userLabelId != "null"
                                        ? isPriorityText()
                                        : const SizedBox()
                                  ],
                                )),
                              ]);
                        }).toList(),
                        title: 'Name',
                      ),
                      ScrollableColumnWidget(
                        rowList: filteredList.map((data) {
                          return DataRow(
                            onSelectChanged: (isSelected) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (ct) => ShippingDetailsScreen(
                                    userName: data.patient?.user?.name ?? '',
                                    address: data.patient?.address2 ?? '',
                                    id: data.id.toString(),
                                    addressNo:
                                        data.patient?.user?.address ?? '',
                                    city: data.patient?.city ?? '',
                                    state: data.patient?.state ?? '',
                                    country: data.patient?.country ?? '',
                                    pinCode: data.patient?.user?.pincode ?? '',
                                    userId:
                                        data.patient?.user?.id.toString() ?? '',
                                    status: data.status ?? '',
                                    finalDiagnosis: data.csDetails!.isEmpty
                                        ? ""
                                        : data.csDetails?[0].finalDiagnosis ??
                                            '',
                                    notes: '',
                                    isJain: data.isJain == "1" ? true : false,
                                    isPriority: data.userLabelId != "null"
                                        ? true
                                        : false,
                                  ),
                                ),
                              );
                            },
                            cells: [
                              DataCell(
                                Text(
                                  data.patient?.updatedAt != null
                                      ? DateFormat("dd MMM yyyy").format(
                                          DateTime.parse(
                                              data.patient!.updatedAt!),
                                        )
                                      : '',
                                ),
                              ),
                              DataCell(Text(DateFormat("dd MMM yyyy").format(
                                  DateFormat("dd/MM/yyyy").parse(
                                      data.patient?.shippingDeliveryDate ??
                                          '')))),
                              // DataCell(Text(data.patient?.shippingDeliveryDate ?? "")),
                              DataCell(Text(
                                  "${data.patient?.city}, ${data.patient?.state}")),
                              buildCell(data),
                            ],
                          );
                        }).toList(),
                        columnList: headingList.map((e) {
                          return DataColumn(
                              label: Text(e,
                                  style: TextStyle(
                                    fontFamily: fontMedium,
                                    fontSize: fontSize13,
                                    color: gBlackColor,
                                  )));
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
  }

  DataCell buildCell(PendingList data) {
    final provider = Provider.of<ShippingOrdersProvider>(context);
    return DataCell(
      SizedBox(
        height: 5.h,
        child: PackActionsRow(
          isPacking: provider.isPacking &&
              provider.packingItemId == data.id.toString(),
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
        ),
      ),
    );
  }

  buildPackedDetails(String userId, String pinCode, String id) {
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
