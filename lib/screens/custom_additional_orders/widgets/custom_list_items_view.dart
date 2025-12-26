import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../common_widget/button/pack_action_row.dart';
import '../../../common_widget/list/group_divider.dart';
import '../../../common_widget/list/initial_circle_avatar.dart';
import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/providers/custom_additional_order_provider.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../controller/model/custom_order_model/get_custom_order_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../widgets/no_data.dart';
import '../../shipping_orders/common_screen/packed_details_dialog.dart';
import '../custom_order_detils.dart';

class CustomListItemsView extends StatefulWidget {
  final List<CustomOrder> item;
  final bool isPacked;
  const CustomListItemsView({
    Key? key,
    required this.item,
    this.isPacked = false,
  }) : super(key: key);

  @override
  State<CustomListItemsView> createState() => _CustomListItemsViewState();
}

class _CustomListItemsViewState extends State<CustomListItemsView> {

  @override
  Widget build(BuildContext context) {
    final searchProvider =
        Provider.of<SearchFilterProvider<CustomOrder>>(context);
    List<CustomOrder> filteredList = widget.item.where((item) {
      final matchesSearch = item.name
              ?.toLowerCase()
              .contains(searchProvider.searchText.toLowerCase()) ??
          false;

      final matchesDate = searchProvider.selectedDate == null
          ? true
          : DateFormat('dd/MM/yyyy')
                  .format(DateTime.parse(item.updatedAt.toString())) ==
              DateFormat('dd/MM/yyyy').format(searchProvider.selectedDate!);

      return matchesSearch && matchesDate;
    }).toList();

    return filteredList.isEmpty
        ? const NoData()
        : SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          SearchFilterBar<CustomOrder>(
            provider: searchProvider,
            isPending: true,
          ),
          ListView.builder(
            scrollDirection: Axis.vertical,
            physics: const ScrollPhysics(),
            padding: EdgeInsets.only(top: 2.h),
            shrinkWrap: true,
            itemCount: filteredList.length,
            itemBuilder: ((context, index) {
              var data = filteredList[index];
              return buildMainView(data);
            }),
          )        ],
      ),
    );
  }

  buildMainView(CustomOrder data) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (ct) => CustomOrderDetails(
              item: data,
              isPacked: widget.isPacked,
            ),
          ),
        );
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
                  InitialCircleAvatar(name: data.name),
                  SizedBox(width: 2.w),
                  Expanded(child: buildDetailsColumn(data)),
                  // Expanded(
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.start,
                  //     children: [
                  //       Text(
                  //         data.name ?? "",
                  //         style: AllListText().headingText(),
                  //       ),
                  //       Text(
                  //         "${data.city ?? " "},${data.state ?? " "}.",
                  //         style: AllListText().subHeadingText(),
                  //       ),
                  //       Row(
                  //         children: [
                  //           Text(
                  //             "Date : ",
                  //             style: AllListText().otherText(),
                  //           ),
                  //           Text(
                  //             "${DateFormat('dd MMM yyyy').format(DateTime.parse((data.updatedAt.toString()))).toString()}, ${DateFormat('hh : mm aa').format(DateTime.parse((data.updatedAt.toString()))).toString()}",
                  //             style: AllListText().subHeadingText(),
                  //           ),
                  //         ],
                  //       ),
                  //       widget.isPacked
                  //           ? Column(
                  //               crossAxisAlignment: CrossAxisAlignment.start,
                  //               children: [
                  //                 Row(
                  //                   children: [
                  //                     Text(
                  //                       "Pickup Scheduled Date : ",
                  //                       style: AllListText().otherText(),
                  //                     ),
                  //                     Text(
                  //                       data.additionalOrderDetails
                  //                                   ?.pickupScheduledDate ==
                  //                               "null"
                  //                           ? "Courier not assigned"
                  //                           : DateFormat('dd/MM/yyyy').format(
                  //                               DateFormat("yyyy-MM-dd hh:mm:ss")
                  //                                   .parse(data
                  //                                           .additionalOrderDetails
                  //                                           ?.pickupScheduledDate ??
                  //                                       '')),
                  //                       style: AllListText().subHeadingText(),
                  //                     ),
                  //                   ],
                  //                 ),
                  //                 data.additionalOrderDetails?.etd == null
                  //                     ? const SizedBox()
                  //                     : Row(
                  //                         children: [
                  //                           Text(
                  //                             "Shipping Delivery Date : ",
                  //                             style: AllListText().otherText(),
                  //                           ),
                  //                           Text(
                  //                             data.additionalOrderDetails?.etd ??
                  //                                 '',
                  //                             style:
                  //                                 AllListText().subHeadingText(),
                  //                           ),
                  //                         ],
                  //                       ),
                  //               ],
                  //             )
                  //           : const SizedBox(),
                  //     ],
                  //   ),
                  // ),
                  Row(
                    children: [
                      PackActionsRow(
                        isPacking: false,
                        isCourier: false,
                        pinCode: data.pincode.toString(),
                        onPack: () {
                          debugPrint("Pack");
                          buildPackedDetails(data);
                        },
                      ),
                      // PackButtonVisibility(
                      //   child: ButtonWidget(
                      //     text: "Pack",
                      //     onPressed: () async {
                      //       buildPackedDetails(data);
                      //     },
                      //     isLoading: false,
                      //     buttonWidth: MediaQuery.of(context).size.shortestSide < 600
                      //         ? 15.w
                      //         : 7.w,
                      //     radius: 8,
                      //   ),
                      // ),
                    ],
                  ),
                ],
              ),
            ),
            const CustomGroupDivider(isLastInGroup: false),
          ],
        ),
      ),
    );
  }

  Widget buildDetailsColumn(CustomOrder data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(data.name ?? "", style: AllListText().headingText()),
        Text("${data.city ?? ""}, ${data.state ?? ""}.",
            style: AllListText().subHeadingText()),
        buildDateRow(data),
        if (widget.isPacked) buildPackedInfo(data),
      ],
    );
  }

  Widget buildDateRow(CustomOrder data) {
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

  Widget buildPackedInfo(CustomOrder data) {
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

  buildPackedDetails(CustomOrder data) {
    showDialog(
      context: context,
      builder: (_) {
        return Consumer<CustomAdditionalOrdersProvider>(
          builder: (_, provider, __) => PackedDetailsDialog(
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
                GwcApi().showSnackBar(context, "Please Enter Valid Input", isError: true);
              }
            },
          ),
        );
      },
    );
  }

  // buildPackedDetails(CustomOrder data) => showDialog<String>(
  //     barrierDismissible: false,
  //     barrierColor: gBlackColor.withOpacity(0.1),
  //     context: context,
  //     builder: (context) {
  //       return StatefulBuilder(builder: (_, setstate) {
  //         return Material(
  //           color: gBlackColor.withOpacity(0.1),
  //           child: Center(
  //             child: Container(
  //               margin: EdgeInsets.symmetric(horizontal: 8.w),
  //               padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
  //               decoration: BoxDecoration(
  //                 color: gWhiteColor,
  //                 borderRadius: BorderRadius.circular(30),
  //                 border: Border.all(color: lightTextColor, width: 1),
  //               ),
  //               child: SingleChildScrollView(
  //                 physics: const BouncingScrollPhysics(),
  //                 child: Padding(
  //                   padding:
  //                       EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
  //                   child: Column(
  //                     crossAxisAlignment: CrossAxisAlignment.start,
  //                     children: [
  //                       Row(
  //                         mainAxisAlignment: MainAxisAlignment.center,
  //                         mainAxisSize: MainAxisSize.min,
  //                         children: [
  //                           // SizedBox(width: 26.w),
  //                           Expanded(
  //                             child: Center(
  //                               child: Text(
  //                                 'Packed',
  //                                 style: TextStyle(
  //                                   fontFamily: fontBold,
  //                                   color: gBlackColor,
  //                                   fontSize: fontSize15,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                           // SizedBox(width: 26.w),
  //                           InkWell(
  //                             onTap: () {
  //                               Navigator.pop(context);
  //                             },
  //                             child: Container(
  //                               padding: const EdgeInsets.all(1),
  //                               decoration: BoxDecoration(
  //                                 borderRadius: BorderRadius.circular(30),
  //                                 border:
  //                                     Border.all(color: gBlackColor, width: 1),
  //                               ),
  //                               child: Icon(
  //                                 Icons.clear,
  //                                 color: gBlackColor,
  //                                 size: 2.5.h,
  //                               ),
  //                             ),
  //                           ),
  //                           const SizedBox(width: 5)
  //                         ],
  //                       ),
  //                       Container(
  //                         height: 1,
  //                         margin: EdgeInsets.symmetric(
  //                             vertical: 0.5.h, horizontal: 25.w),
  //                         color: Colors.grey.withOpacity(0.8),
  //                       ),
  //                       SizedBox(height: 4.h),
  //                       Text(
  //                         "Enter the Total weight of Package",
  //                         style: BottomSheetTextStyle().subHeadingText(),
  //                       ),
  //                       SizedBox(height: 4.h),
  //                       Container(
  //                         height: 7.h,
  //                         decoration: BoxDecoration(
  //                           color: gWhiteColor,
  //                           boxShadow: [
  //                             BoxShadow(
  //                               color: Colors.grey.withOpacity(0.5),
  //                               offset: const Offset(2, 3),
  //                               blurRadius: 5,
  //                             ),
  //                           ],
  //                           borderRadius: BorderRadius.circular(10),
  //                         ),
  //                         child: TextFormField(
  //                           controller: weightController,
  //                           key: weightFormKey,
  //                           textAlign: TextAlign.start,
  //                           keyboardType: const TextInputType.numberWithOptions(
  //                             decimal: true,
  //                             signed: false,
  //                           ),
  //                           inputFormatters: [
  //                             FilteringTextInputFormatter.allow(
  //                                 RegExp(r'^[0-9]+.?[0-9]*')),
  //                             // LengthLimitingTextInputFormatter(5),
  //                           ],
  //                           onChanged: (value) {
  //                             setstate(() {
  //                               weightFormKey.currentState?.validate();
  //                             });
  //                           },
  //                           decoration: InputDecoration(
  //                             contentPadding: EdgeInsets.only(left: 2.w),
  //                             border: InputBorder.none,
  //                             hintText: "Enter weight in Kg",
  //                             hintStyle: LoginScreen().hintTextField(),
  //                           ),
  //                           style: LoginScreen().mainTextField(),
  //                         ),
  //                       ),
  //                       SizedBox(height: 6.h),
  //                       SizedBox(
  //                         height: 7.8.h,
  //                         width: double.maxFinite,
  //                         child: ListView(
  //                           scrollDirection: Axis.horizontal,
  //                           children: [
  //                             buildTextFields(
  //                               lengthController,
  //                               "Length",
  //                               lengthFormKey,
  //                               (value) {
  //                                 setstate(() {
  //                                   lengthFormKey.currentState?.validate();
  //                                 });
  //                               },
  //                             ),
  //                             SizedBox(width: 3.w),
  //                             buildTextFields(
  //                               breadthController,
  //                               "Breadth",
  //                               breadthFormKey,
  //                               (value) {
  //                                 setstate(() {
  //                                   breadthFormKey.currentState?.validate();
  //                                 });
  //                               },
  //                             ),
  //                             SizedBox(width: 3.w),
  //                             buildTextFields(
  //                               heightController,
  //                               "Height",
  //                               heightFormKey,
  //                               (value) {
  //                                 setstate(() {
  //                                   heightFormKey.currentState?.validate();
  //                                 });
  //                               },
  //                             ),
  //                           ],
  //                         ),
  //                       ),
  //                       SizedBox(height: 5.h),
  //                       Center(
  //                         child: (showPackedProgress)
  //                             ? Center(child: buildCircularIndicator())
  //                             : GestureDetector(
  //                                 onTap: () {
  //                                   if (weightController.text.isNotEmpty &&
  //                                       lengthController.text.isNotEmpty &&
  //                                       breadthController.text.isNotEmpty &&
  //                                       heightController.text.isNotEmpty) {
  //                                     setstate(() {
  //                                       showPackedProgress = true;
  //                                     });
  //
  //                                     sendStatus(data.id.toString(),
  //                                         data.pincode.toString(), setstate);
  //                                   } else {
  //                                     GwcApi().showSnackBar(
  //                                         context, "Please Enter Your Answer",
  //                                         isError: true);
  //                                   }
  //                                 },
  //                                 child: Container(
  //                                   padding: EdgeInsets.symmetric(
  //                                       vertical: 1.5.h, horizontal: 5.w),
  //                                   decoration: BoxDecoration(
  //                                     color: gSecondaryColor,
  //                                     borderRadius: BorderRadius.circular(10),
  //                                   ),
  //                                   child: Text(
  //                                     'Submit',
  //                                     style:
  //                                         LoginScreen().buttonText(gWhiteColor),
  //                                   ),
  //                                 ),
  //                               ),
  //                       ),
  //                     ],
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ),
  //         );
  //       });
  //     });
  //
  // bool showPackedProgress = false;
  //
  // sendStatus(String id, String pinCode, Function setstate) async {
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
  //         print("Couriers Availability : ${courier.courierCompanyId} - ${courier.courierName}");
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
  //       GwcApi().showSnackBar(context, model.data ?? '', isError: false);
  //       // ✅ Remove packed item from pending list
  //       final provider = Provider.of<CustomAdditionalOrdersProvider>(context, listen: false);
  //       provider.removeFromPending(int.parse(id));
  //
  //       Navigator.pop(context); // Close the dialog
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
