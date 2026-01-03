import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/widgets/no_data.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/initial_circle_avatar.dart';
import '../../../common_widget/button/pack_action_row.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/providers/additional_orders_provider.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../custom_orders_temp/widgets/order_time_line.dart';
import '../../shipping_orders/common_screen/packed_details_dialog.dart';
import '../order_detils_screen.dart';

class ListItemsView extends StatefulWidget {
  final String? tapIndex;
  final List<AdditionalOrders> item;
  final bool isPacked;
  const ListItemsView({
    Key? key,
    required this.item,
    this.isPacked = false,
    this.tapIndex,
  }) : super(key: key);

  @override
  State<ListItemsView> createState() => _ListItemsViewState();
}

class _ListItemsViewState extends State<ListItemsView> {
  @override
  Widget build(BuildContext context) {
    final searchProvider =
        Provider.of<SearchFilterProvider<AdditionalOrders>>(context);

    final filteredList = widget.item.where((order) {
      final searchMatch = order.name
              ?.toLowerCase()
              .contains(searchProvider.searchText.toLowerCase()) ??
          false;
      final dateMatch = searchProvider.selectedDate == null ||
          DateFormat('dd/MM/yyyy')
                  .format(DateTime.parse(order.updatedAt.toString())) ==
              DateFormat('dd/MM/yyyy').format(searchProvider.selectedDate!);

      return searchMatch && dateMatch;
    }).toList();

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SearchFilterBar<AdditionalOrders>(
            provider: searchProvider,
            isPending: true,
          ),
          filteredList.isEmpty
              ? const NoData()
              : buildGroupedList(filteredList),
        ],
      ),
    );
  }

  Widget buildGroupedList(List<AdditionalOrders> list) {
    Map<String, List<AdditionalOrders>> groupByDate(
        List<AdditionalOrders> list) {
      final Map<String, List<AdditionalOrders>> grouped = {};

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
                      fontFamily: fontMedium,
                      color: Colors.blue,
                    ),
                  ),
                  SizedBox(width: 0.5.w),
                  count == 0
                      ? const SizedBox()
                      : Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: kNumberCircleRed,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      count.toString(),
                      style: TextStyle(
                        fontSize: fontSize09,
                        fontFamily: fontMedium,
                        color: gWhiteColor,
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
                return buildMainView(items[index]);
              },
            ),

            const CustomGroupDivider(isLastInGroup: true),
            SizedBox(height: 1.h),
          ],
        );
      }).toList(),
    );
  }


  Widget buildMainView(AdditionalOrders data) {
    return GestureDetector(
      onTap: () {
        final provider = context.read<AdditionalOrdersProvider>();
        provider.setSelectedOrder(data);

        final uri = Uri(
          path: '/additional_details',
          queryParameters: {
            'tapIndex': widget.tapIndex,
          },
        );

        NavigationHelper.goReplace(context, uri.toString());

        // Navigator.of(context).push(MaterialPageRoute(
        //   builder: (_) =>
        //       OrderDetailsScreen(item: data, isPacked: widget.isPacked),
        // ));
      },
      child: Card(
        color: gWhiteColor,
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
          child:Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: buildDetailsColumn(data)),
                PackActionsRow(
                  isPacking: false,
                  isCourier: true,
                  pinCode: data.pincode.toString(),
                  weight: getTotalWeightInKg(data.productDetails ?? [])
                      .toString(),
                  onPack: () {
                    debugPrint("Pack");
                    buildPackedDetails(data);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    ),);
  }

  Widget buildDetailsColumn(AdditionalOrders data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(data.name ?? "", style: AllListText().headingText()),
        Text("${data.city ?? ""}, ${data.state ?? ""}.",
            style: AllListText().subHeadingText()),
        SizedBox(height: 0.5.h),
        OrderTimeline(
          createdAt: data.createdAt,
          approvedDate: "",
          packedDate: "",
          dispatchedDate: "",
          isPendingList: true,
        ),
        if (widget.isPacked) buildPackedInfo(data),
      ],
    );
  }

  Widget buildDateRow(AdditionalOrders data) {
    final updatedAt = DateTime.parse(data.updatedAt.toString());
    return Row(
      children: [
        Text("Date : ", style: AllListText().otherText()),
        Text(
          "${DateFormat('dd MMM yyyy').format(updatedAt)}, ${DateFormat('hh : mm aa').format(updatedAt)}",
          style: AllListText().subHeadingText(),
        ),
      ],
    );
  }

  Widget buildPackedInfo(AdditionalOrders data) {
    final details = data.additionalOrderDetails;
    if (details == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text("Pickup Scheduled Date : ", style: AllListText().otherText()),
            Text(
              details.pickupScheduledDate == "null"
                  ? "Courier not assigned"
                  : DateFormat('dd/MM/yyyy').format(
                      DateFormat("yyyy-MM-dd hh:mm:ss")
                          .parse(details.pickupScheduledDate ?? ''),
                    ),
              style: AllListText().subHeadingText(),
            ),
          ],
        ),
        if (details.etd != null)
          Row(
            children: [
              Text("Shipping Delivery Date : ",
                  style: AllListText().otherText()),
              Text(details.etd ?? '', style: AllListText().subHeadingText()),
            ],
          ),
      ],
    );
  }

  double getTotalWeightInKg(List<ProductDetail> products) {
    double totalGrams = 0.0;
    for (var item in products) {
      final match =
          RegExp(r'(\d+(?:\.\d+)?)\s*g').firstMatch(item.itemWeight ?? '');
      if (match != null) {
        totalGrams += double.tryParse(match.group(1) ?? '0') ?? 0.0;
      }
    }
    return totalGrams / 1000;
  }

  buildPackedDetails(AdditionalOrders data) {
    showDialog(
      context: context,
      builder: (_) {
        return Consumer<AdditionalOrdersProvider>(builder: (_, provider, __) {
          // Auto-fill weight controller
          final weight = calculateWeightFromProducts(data.productDetails);
          provider.weightController.text = weight.toStringAsFixed(2);

          return PackedDetailsDialog(
            id: data.id.toString(),
            pinCode: data.pincode ?? '',
            weightController: provider.weightController,
            lengthController: provider.lengthController,
            breadthController: provider.breadthController,
            heightController: provider.heightController,
            isPacking: provider.isPacking,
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
                GwcApi().showSnackBar(context, "Please Enter Valid Input",
                    isError: true);
              }
            },
          );
        });
      },
    );
  }

  double calculateWeightFromProducts(List<ProductDetail>? products) {
    double totalKg = 0.0;

    if (products == null) return 0.0;

    for (var item in products) {
      final text = item.itemWeight?.toLowerCase() ?? '';

      // Match grams: 100g or 100 g
      final gramMatch = RegExp(r'(\d+(?:\.\d+)?)\s*g').firstMatch(text);

      // Match kilograms: 1kg or 1 kg
      final kgMatch = RegExp(r'(\d+(?:\.\d+)?)\s*kg').firstMatch(text);

      if (gramMatch != null) {
        double grams = double.tryParse(gramMatch.group(1) ?? '0') ?? 0;
        totalKg += grams / 1000; // convert g → kg
      } else if (kgMatch != null) {
        double kg = double.tryParse(kgMatch.group(1) ?? '0') ?? 0;
        totalKg += kg; // already in kg
      }
    }

    // 🔥 Add extra 100g = 0.1kg
    totalKg += 0.1;

    return totalKg;
  }

  // bool showPackedProgress = false;
  //
  // sendStatus(String id, String pinCode) async {
  //   setState(() {
  //     showPackedProgress = true;
  //   });
  //   print("---------Send Status---------");
  //
  //   try {
  //     final result = await repository.serviceAvailabilityRepo(
  //         int.parse(pinCode), double.parse(weightController.text.toString()));
  //
  //     if (result.runtimeType == GetServiceAbilityModel) {
  //       GetServiceAbilityModel model = result as GetServiceAbilityModel;
  //
  //       List<AvailableCourierCompany> availableCouriers =
  //           model.data?.data?.availableCourierCompanies ?? [];
  //
  //       List<AvailableCourierCompany> selectedCouriers = [];
  //
  //       for (var courier in availableCouriers) {
  //         String name = courier.courierName?.toLowerCase() ?? "";
  //
  //         if (name.contains("amazon") || name.contains("blue dart")) {
  //           selectedCouriers.add(courier);
  //         }
  //       }
  //
  //       print("Selected Couriers:");
  //       for (var courier in selectedCouriers) {
  //         print("${courier.courierCompanyId} - ${courier.courierName}");
  //       }
  //
  //       if (selectedCouriers.isNotEmpty) {
  //         print("Couriers : $selectedCouriers");
  //         await pickupGenerateStatus(selectedCouriers, id);
  //       } else {
  //         setState(() {
  //           showPackedProgress = false;
  //         });
  //         showErrorDialog(
  //             "Error", "No Amazon and Blue dart courier Found for this order");
  //       }
  //
  //       // // Extract courier details
  //       // AvailableCourierCompany? selectedCourier;
  //       //
  //       // for (var courier in availableCouriers) {
  //       //   if (courier.courierName.toString() == "Amazon Shipping Surface 1kg") {
  //       //     selectedCourier = courier;
  //       //     break;
  //       //   }
  //       // }
  //       //
  //       // if (selectedCourier == null) {
  //       //   for (var courier in availableCouriers) {
  //       //     if (courier.courierName.toString() == "Blue Dart Surface") {
  //       //       selectedCourier = courier;
  //       //       break;
  //       //     }
  //       //   }
  //       // }
  //
  //       // if (selectedCourier != null) {
  //       //   String courierName = selectedCourier.courierName ?? '';
  //       //   String courierId = selectedCourier.courierCompanyId ??
  //       //       ''; // Assuming courier_id is an integer
  //       //
  //       //   await assignCourierStatus(courierId);
  //       // } else {
  //       //   print("No suitable courier found, skipping API call.");
  //       // }
  //     } else {
  //       setState(() {
  //         showPackedProgress = false;
  //       });
  //       ErrorModel response = result as ErrorModel;
  //       showErrorDialog("Error", response.message!);
  //     }
  //   } catch (e) {
  //     setState(() {
  //       showPackedProgress = false;
  //     });
  //     showErrorDialog("Error", e.toString());
  //   }
  // }
  //
  // pickupGenerateStatus(
  //     List<AvailableCourierCompany> courierItems, String id) async {
  //   setState(() {
  //     showPackedProgress = true;
  //   });
  //   print("---------Send Shipping Status---------");
  //   for (var courier in courierItems) {
  //     Map<String, dynamic> bodyParam = {
  //       // 'phone': widget.item.phone,
  //       // 'status': selectedValue,
  //       // 'reason': selectedValue1,
  //       'weight': weightController.text.toString(),
  //       'length': lengthController.text.toString(),
  //       'breadth': breadthController.text.toString(),
  //       'height': heightController.text.toString(),
  //       'courier_id': courier.courierCompanyId ?? '',
  //       'cashfree_custom_id': id,
  //     };
  //
  //     final result = await custRepository.sendCustomPackedStatusRepo(bodyParam);
  //
  //     if (result.runtimeType == SendShippingStatusModel) {
  //       SendShippingStatusModel model = result as SendShippingStatusModel;
  //       setState(() {
  //         showPackedProgress = false;
  //       });
  //       final provider =
  //           Provider.of<AdditionalOrdersProvider>(context, listen: false);
  //       provider.removeFromPending(int.parse(id));
  //
  //       Navigator.pop(context); // Close the dialog
  //
  //       GwcApi().showSnackBar(context, model.data ?? '', isError: false);
  //       // context.go('/dash?index=2&tapIndex=1');
  //       // Navigator.of(context).pushReplacement(
  //       //   MaterialPageRoute(
  //       //     builder: (context) => const DashboardScreen(index: 2, tapIndex: 1),
  //       //   ),
  //       // );
  //     } else {
  //       setState(() {
  //         showPackedProgress = false;
  //       });
  //       ErrorModel response = result as ErrorModel;
  //       GwcApi().showSnackBar(context, response.message!, isError: true);
  //     }
  //   }
  // }
  //
  // void showErrorDialog(String title, String message) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       backgroundColor: gWhiteColor,
  //       title: Text(
  //         title,
  //         // textAlign: TextAlign.center,
  //         style: TextStyle(
  //           fontFamily: fontMedium,
  //           fontSize: 16.dp,
  //           color: gBlackColor,
  //         ),
  //       ),
  //       content: Text(
  //         message,
  //         // textAlign: TextAlign.center,
  //         style: TextStyle(
  //           fontFamily: fontBook,
  //           fontSize: 15.dp,
  //           color: gBlackColor,
  //         ),
  //       ),
  //       actions: [
  //         ButtonWidget(
  //           text: "OK",
  //           onPressed: () {
  //             if (title == "Success") {
  //               // context.go('/dash?index=2&tapIndex=1');
  //               Navigator.of(context).pushReplacement(
  //                 MaterialPageRoute(
  //                   builder: (context) =>
  //                       const DashboardScreen(index: 2, tapIndex: 1),
  //                 ),
  //               );
  //             } else {
  //               Navigator.pop(context);
  //             }
  //           },
  //           isLoading: false,
  //           buttonWidth: 15.w,
  //           radius: 8,
  //         ),
  //         // TextButton(
  //         //   onPressed: () {
  //         //     if (title == "Success") {
  //         //       Navigator.of(context).pushReplacement(
  //         //         MaterialPageRoute(
  //         //           builder: (context) =>
  //         //               const DashboardScreen(index: 2, tapIndex: 2),
  //         //         ),
  //         //       );
  //         //     } else {
  //         //       Navigator.pop(context);
  //         //     }
  //         //   },
  //         //   child: Text(
  //         //     "OK",
  //         //     style: TextStyle(
  //         //       fontFamily: fontBook,
  //         //       fontSize: 15.dp,
  //         //       color: gBlackColor,
  //         //     ),
  //         //   ),
  //         // ),
  //       ],
  //     ),
  //   );
  // }
  //
  // final ShipRocketRepository repository = ShipRocketRepository(
  //   apiClient: ApiClient(
  //     httpClient: http.Client(),
  //   ),
  // );
  //
  // final CustomAdditionalOrdersRepo custRepository = CustomAdditionalOrdersRepo(
  //   apiClient: ApiClient(
  //     httpClient: http.Client(),
  //   ),
  // );
}
