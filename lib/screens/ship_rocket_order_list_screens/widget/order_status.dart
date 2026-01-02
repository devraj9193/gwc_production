import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
// import 'package:go_router/go_router.dart';
import 'package:gwc_shipping_web/controller/model/shiprocket_auth_model/assign_courier_model.dart';
import 'package:gwc_shipping_web/screens/ship_rocket_order_list_screens/widget/product_details.dart';
import 'package:gwc_shipping_web/screens/ship_rocket_order_list_screens/widget/weight_calculation_data.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:http/http.dart' as http;
import '../../../common_widget/button/pack_action_row.dart';
import '../../../common_widget/button/pack_button_visibility.dart';
import '../../../common_widget/tracking/welcome_letter.dart';
import '../../../controller/repository/ship_rocket_repository/ship_track_repo.dart';
import '../../../controller/services/api_services.dart';
import '../../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../../controller/model/error_model.dart';
import '../../../controller/model/send_shipping_model.dart';
import '../../../controller/model/shiprocket_auth_model/pickup_generate_model.dart';
import '../../../controller/model/shiprocket_auth_model/service_ability_model.dart';
import '../../../controller/model/shiprocket_auth_model/ship_rocket_error_model.dart';
import '../../../controller/model/shiprocket_auth_model/ship_rocket_order_list_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../widgets/widgets.dart';
import '../../../dashboard_screen.dart';

class OrderStatus extends StatefulWidget {
  final OrderList item;

  const OrderStatus({
    Key? key,
    required this.item,
  }) : super(key: key);

  @override
  State<OrderStatus> createState() => _OrderStatusState();
}

class _OrderStatusState extends State<OrderStatus>
    with SingleTickerProviderStateMixin {
  TabController? _tabController;
  final formKey = GlobalKey<FormState>();

  TextEditingController weightController = TextEditingController();
  TextEditingController lengthController = TextEditingController();
  TextEditingController breadthController = TextEditingController();
  TextEditingController heightController = TextEditingController();
  TextEditingController otherController = TextEditingController();

  final GlobalKey<FormFieldState> weightFormKey = GlobalKey<FormFieldState>();
  final GlobalKey<FormFieldState> lengthFormKey = GlobalKey<FormFieldState>();
  final GlobalKey<FormFieldState> breadthFormKey = GlobalKey<FormFieldState>();
  final GlobalKey<FormFieldState> heightFormKey = GlobalKey<FormFieldState>();

  bool isLoading = false;
  bool checkStatus = false;
  String selectedValue = "";
  String selectedValue1 = "";
  String packedStatus = "";

  String? weight, length, breadth, height, other;

  int sum = 0;
  double totalWeight = 3;

  @override
  void initState() {
    super.initState();
    weightCalculation();
  }

  weightCalculation() async {
    print("--- Calculation ---");

    OrderList details = widget.item;

    List<Map<String, dynamic>> orderItems =
        details.products!.map<Map<String, dynamic>>((product) {
      return {
        "name": product.name,
        "sku": product.channelSku,
        "units": int.parse(product.quantity.toString()),
        "selling_price": product.sellingPrice,
        "discount": product.discount,
        "tax": product.taxPercentage,
        "hsn": product.hsn,
      };
    }).toList();

// Convert total to double correctly
    double? totalAmount =
        double.tryParse(details.total?.split(".").first ?? "");

    double length = 23, breadth = 21, height = 19;
    totalWeight = 3; // Default values

    // if (totalAmount != null && subtotalMapping.containsKey(totalAmount)) {
    //   final dataList = subtotalMapping[totalAmount];
    //   if (dataList != null && dataList.isNotEmpty) {
    //     final data = dataList.first;
    //     length = data["length"] ?? 23;
    //     breadth = data["breadth"] ?? 21;
    //     height = data["height"] ?? 19;
    //     totalWeight = data["weight"] ?? 3;
    //   }
    // }

    if (totalAmount != null && subtotalMapping.containsKey(totalAmount)) {
      length = subtotalMapping[totalAmount]?["length"] ?? 23;
      breadth = subtotalMapping[totalAmount]?["breadth"] ?? 21;
      height = subtotalMapping[totalAmount]?["height"] ?? 19;
      totalWeight = subtotalMapping[totalAmount]?["weight"] ?? 3;
    }

    final body = jsonEncode({
      "order_id": details.channelOrderId,
      "order_date": formatDate(details.channelCreatedAt.toString()),
      "pickup_location": details.pickupLocation,
      "channel_id": details.channelId,
      "comment": details.comment,
      "billing_customer_name": details.customerName,
      "billing_last_name": "",
      "billing_address": details.customerAddress,
      "billing_address_2": details.customerAddress2,
      "billing_city": details.customerCity,
      "billing_pincode": details.customerPincode,
      "billing_state": details.customerState,
      "billing_country": details.customerCountry,
      "billing_email": details.customerEmail,
      "billing_phone": details.customerPhone,
      "shipping_is_billing": true,
      "shipping_customer_name": "",
      "shipping_last_name": "",
      "shipping_address": "",
      "shipping_address_2": "",
      "shipping_city": "",
      "shipping_pincode": "",
      "shipping_country": "",
      "shipping_state": "",
      "shipping_email": "",
      "shipping_phone": "",
      "is_document": "0",
      "order_items": orderItems,
      "payment_method": details.paymentMethod,
      "shipping_charges": details.shipments?.first.shippingCharges,
      "giftwrap_charges": details.giftWrapCharges,
      "transaction_charges": details.otherCharges,
      "total_discount": details.discount,
      "sub_total": details.total,
      "length": length,
      "breadth": breadth,
      "height": height,
      "weight": weight,
    });

    print('updateOrderApi Request Body: $body');
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicWidth(
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (ct) => WelcomeLetterScreen(
                    userName: widget.item.customerName ?? '',
                  ),
                ),
              );
            },
            child: Container(
              margin: EdgeInsets.only(left: 3.w, top: 1.h),
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.5.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: gSecondaryColor,
              ),
              child: Center(
                child: Row(
                  children: [
                    Image(
                      height: 4.h,
                      image: const AssetImage("assets/images/Group 3009.png"),
                      color: gWhiteColor,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        "Welcome Letter",
                        style: TextStyle(
                          fontFamily: "GothamMedium",
                          color: gWhiteColor,
                          fontSize: fontSize13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        ProductDetails(item: widget.item.products ?? []),
        // buildShoppingItem(),
        Padding(
          padding: EdgeInsets.only(left: 5.w),
          child: IgnorePointer(
            ignoring: false,
            child: Row(
              children: [
                // GestureDetector(
                //   onTap: () {
                //     setState(() {
                //       selectedValue = "paused";
                //     });
                //   },
                //   child: Row(
                //     children: [
                //       Transform.scale(
                //         scale: 1.0,
                //         child: Radio(
                //           value: "paused",
                //           activeColor: gSecondaryColor,
                //           groupValue: selectedValue,
                //           onChanged: (value) {
                //             setState(() {
                //               selectedValue = value as String;
                //             });
                //           },
                //         ),
                //       ),
                //       SizedBox(width: 0.5.w),
                //       Text(
                //         'Paused',
                //         style: TextStyle(
                //           fontFamily: fontMedium,
                //           color: (selectedValue == "paused")
                //               ? gSecondaryColor
                //               : newBlackColor,
                //           fontSize: fontSize15,
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                // SizedBox(width: 5.w),
                GestureDetector(
                  onTap: () async {
                    setState(() {
                      selectedValue = "packed";
                    });
                  },
                  child: Row(
                    children: [
                      Transform.scale(
                        scale: 1.0,
                        child: Radio(
                          value: "packed",
                          activeColor: gSecondaryColor,
                          groupValue: selectedValue,
                          onChanged: (value) async {
                            setState(() {
                              selectedValue = value as String;
                            });
                          },
                        ),
                      ),
                      SizedBox(width: 0.5.w),
                      Text(
                        'Packed',
                        style: TextStyle(
                          fontFamily: fontMedium,
                          color: (selectedValue == "packed")
                              ? gSecondaryColor
                              : newBlackColor,
                          fontSize: fontSize15,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // buildRadioButtons(),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            PackActionsRow(
              isPacking: isLoading,
              onPack: (isLoading)
                  ? (){}
                  : () {
                if (selectedValue.isEmpty) {
                  GwcApi().showSnackBar(context, "Select Packed",
                      isError: true);
                } else {
                  print("IS LOADING : $isLoading");
                  sendStatus();
                }
              },
            ),
          ],
        ),
        SizedBox(height: 2.h),
      ],
    );
  }

  // buildShippingProductWidget() {
  //   return (isDataLoading)
  //       ? buildCircularIndicator()
  //       : (shippingProductList!.isNotEmpty)
  //           ? Column(
  //               children: [
  //                 SizedBox(height: 2.h),
  //                 Container(
  //                   height: 30,
  //                   margin: EdgeInsets.symmetric(horizontal: 3.w),
  //                   child: TabBar(
  //                     isScrollable: true,
  //                     tabAlignment: TabAlignment.start,
  //                     // unselectedLabelColor: Colors.red,
  //                     // labelColor: gWhiteColor,
  //                     controller: _tabController,
  //                     dividerColor: Colors.transparent,
  //                     unselectedLabelStyle: TextStyle(
  //                         fontFamily: fontBook,
  //                         color: gHintTextColor,
  //                         fontSize: 13.dp),
  //                     labelStyle: TextStyle(
  //                         fontFamily: fontMedium,
  //                         color: gWhiteColor,
  //                         fontSize: 15.dp),
  //                     labelPadding: EdgeInsets.only(left: 3.w, right: 3.w),
  //                     indicatorPadding: EdgeInsets.symmetric(horizontal: -2.w),
  //                     indicator: const BoxDecoration(
  //                       color: kNumberCircleGreen,
  //                       borderRadius: BorderRadius.only(
  //                         topRight: Radius.circular(15),
  //                         bottomLeft: Radius.circular(15),
  //                       ),
  //                     ),
  //                     onTap: (index) {
  //                       print("ontap: $index");
  //                       // _buildList(index);
  //                     },
  //                     tabs: shippingProductList!.map((e) {
  //                       return Tab(
  //                         child: Text(e.category ?? ''),
  //                       );
  //                     }).toList(),
  //                   ),
  //                 ),
  //                 SizedBox(
  //                   height: 50.h,
  //                   child: TabBarView(
  //                     controller: _tabController,
  //                     children: [
  //                       ...shippingProductList!.map((e) {
  //                         return buildTable(e.items);
  //                       }).toList(),
  //                     ],
  //                   ),
  //                 ),
  //               ],
  //             )
  //           : Padding(
  //               padding: EdgeInsets.symmetric(vertical: 10.h),
  //               child: Image(
  //                 image: const AssetImage("assets/images/Group 5295.png"),
  //                 height: 40.h,
  //               ),
  //             );
  // }
  //
  // buildTable(List<Item>? shoppingList) {
  //   return Center(
  //     child: SingleChildScrollView(
  //       child: Container(
  //         // width: double.maxFinite,
  //         margin: EdgeInsets.symmetric(vertical: 2.h, horizontal: 0.w),
  //         decoration: BoxDecoration(
  //           borderRadius: BorderRadius.circular(10),
  //           border: Border.all(color: gBlackColor.withOpacity(0.3), width: 1),
  //         ),
  //         child: DataTable(
  //           columnSpacing: 10.w,
  //           headingTextStyle: AllListText().headingText(),
  //           headingRowHeight: 7.h,
  //           horizontalMargin: 7.w,
  //           showCheckboxColumn: false,
  //           border: const TableBorder(
  //             verticalInside: BorderSide(color: Colors.grey, width: 0.5),
  //             horizontalInside: BorderSide(color: Colors.grey, width: 0.5),
  //           ),
  //           columns: const <DataColumn>[
  //             DataColumn(label: Text('Meal Name')),
  //             DataColumn(label: Text('Weight')),
  //             DataColumn(label: Text('QA Check')),
  //           ],
  //           rows: List.generate(shoppingList!.length, (index) {
  //             print("Unit : ${shoppingList[index].unit}");
  //
  //             return DataRow(
  //               selected: selectedShoppingList.contains(shoppingList[index]),
  //               onSelectChanged: (isSelected) {
  //                 setState(() {
  //                   final isAdding = isSelected != null && isSelected;
  //                   isAdding
  //                       ? selectedShoppingList.add(shoppingList[index])
  //                       : selectedShoppingList.remove(shoppingList[index]);
  //                 });
  //               },
  //               color: WidgetStateColor.resolveWith((states) {
  //                 return selectedShoppingList.contains(shoppingList[index])
  //                     ? kNumberCircleGreen
  //                     : Colors.transparent; //make tha magic!
  //               }),
  //               cells: [
  //                 DataCell(
  //                   Text(
  //                     shoppingList[index].name ?? '',
  //                     style: AllListText().otherText(),
  //                   ),
  //                 ),
  //                 DataCell(
  //                   Container(
  //                     alignment: AlignmentDirectional.center,
  //                     child: Text(
  //                       "${shoppingList[index].totalWeight} ${shoppingList[index].unit}",
  //                       maxLines: 3,
  //                       textAlign: TextAlign.start,
  //                       overflow: TextOverflow.ellipsis,
  //                       style: AllListText().otherText(),
  //                     ),
  //                   ),
  //                   placeholder: true,
  //                 ),
  //                 DataCell(
  //                   Row(
  //                     children: [
  //                       Checkbox(
  //                           value: isQaChecked,
  //                           activeColor: gPrimaryColor,
  //                           onChanged: (bool? newValue) {
  //                             setState(() {
  //                               isQaChecked = newValue!;
  //                             });
  //                           }),
  //                       SizedBox(width: 2.w),
  //                       Checkbox(
  //                           value: isQaChecked1,
  //                           activeColor: gPrimaryColor,
  //                           onChanged: (bool? newValue) {
  //                             setState(() {
  //                               isQaChecked1 = newValue!;
  //                             });
  //                           }),
  //                     ],
  //                   ),
  //                   placeholder: true,
  //                 ),
  //               ],
  //             );
  //           }),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  buildRadioButtons() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w),
      child: checkStatus
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 3.h),
                Text(
                  packedStatus,
                  style: TextStyle(
                    height: 1.5,
                    color: newBlackColor,
                    fontFamily: fontMedium,
                    fontSize: fontSize13,
                  ),
                ),
                Center(
                  child: PackButtonVisibility(
                    child: IntrinsicWidth(
                      child: GestureDetector(
                        onTap: (isLoading)
                            ? null
                            : () {
                                print("IS LOADING : $isLoading");
                                sendStatus();
                              },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              vertical: 1.5.h, horizontal: 5.w),
                          margin: EdgeInsets.only(top: 8.h),
                          decoration: BoxDecoration(
                            color: gSecondaryColor,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: gMainColor, width: 1),
                          ),
                          child: (isLoading)
                              ? buildThreeBounceIndicator(color: gMainColor)
                              : Text(
                                  'Submit',
                                  style: LoginScreen().buttonText(gWhiteColor),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          : Center(
              child: IntrinsicWidth(
                child: GestureDetector(
                  onTap: selectedValue == "packed"
                      ? () async {
                          final status = await buildPackedDetails();

                          if (status == null || status.isEmpty) return;

                          setState(() {
                            packedStatus = status;
                          });
                        }
                      : () async {
                          final status = await buildPauseDetails();

                          if (status == null || status.isEmpty) return;

                          setState(() {
                            packedStatus = status;
                          });
                        },
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 5.w),
                    margin: EdgeInsets.only(top: 8.h),
                    decoration: BoxDecoration(
                      color: gSecondaryColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: gMainColor, width: 1),
                    ),
                    child: (isLoading)
                        ? buildThreeBounceIndicator(color: gMainColor)
                        : Text(
                            'Next',
                            style: LoginScreen().buttonText(gWhiteColor),
                          ),
                  ),
                ),
              ),
            ),
    );
  }

  Future<String?> buildPauseDetails() => showDialog<String>(
      barrierDismissible: false,
      barrierColor: gBlackColor.withOpacity(0.1),
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (_, setState) {
          return Material(
            color: gBlackColor.withOpacity(0.1),
            child: Container(
              // height: size.height * 1.2,
              // width: 100.w,
              margin: EdgeInsets.only(
                  left: 20.w, right: 20.w, top: 20.h, bottom: 20.h),
              padding: EdgeInsets.only(left: 5.w, top: 3.h, right: 5.w),
              decoration: BoxDecoration(
                  color: kWhiteColor, borderRadius: BorderRadius.circular(40)),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        "Paused",
                        style: BottomSheetTextStyle().headingText(),
                      ),
                    ),
                    Center(
                      child: Container(
                        height: 1,
                        width: 40.w,
                        margin: EdgeInsets.symmetric(vertical: 0.5.h),
                        color: newLightGreyColor,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedValue1 = "Packets are out of stock";
                            print("selectedValue1 : $selectedValue1");
                            // Get.back();
                          });
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Packets are out of stock',
                              style: TextStyle(
                                fontFamily: (selectedValue1 ==
                                        "Packets are out of stock")
                                    ? fontMedium
                                    : fontBook,
                                color: (selectedValue1 ==
                                        "Packets are out of stock")
                                    ? gSecondaryColor
                                    : newBlackColor,
                                fontSize: fontSize12,
                              ),
                            ),
                            Transform.scale(
                              scale: 1.0,
                              child: Radio(
                                value: "Packets are out of stock",
                                activeColor: gSecondaryColor,
                                groupValue: selectedValue1,
                                onChanged: (value) {
                                  setState(() {
                                    selectedValue1 = value as String;
                                    print("selectedValue1 : $selectedValue1");
                                    // Get.back();
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      height: 1,
                      margin: EdgeInsets.symmetric(vertical: 1.5.h),
                      color: Colors.grey.withOpacity(0.5),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedValue1 = "Items are out of stock";
                            print("selectedValue1 : $selectedValue1");

                            // Get.back();
                          });
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Items are out of stock',
                              style: TextStyle(
                                fontFamily:
                                    (selectedValue1 == "Items are out of stock")
                                        ? fontMedium
                                        : fontBook,
                                color:
                                    (selectedValue1 == "Items are out of stock")
                                        ? gSecondaryColor
                                        : newBlackColor,
                                fontSize: fontSize12,
                              ),
                            ),
                            Transform.scale(
                              scale: 1.0,
                              child: Radio(
                                value: "Items are out of stock",
                                activeColor: gSecondaryColor,
                                groupValue: selectedValue1,
                                onChanged: (value) {
                                  setState(() {
                                    selectedValue1 = value as String;
                                    // Get.back();
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      height: 1,
                      margin: EdgeInsets.symmetric(vertical: 1.5.h),
                      color: Colors.grey.withOpacity(0.5),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedValue1 = "Technical issue";
                            print("selectedValue1 : $selectedValue1");

                            // Get.back();
                          });
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Technical issue',
                              style: TextStyle(
                                fontFamily:
                                    (selectedValue1 == "Technical issue")
                                        ? fontMedium
                                        : fontBook,
                                color: (selectedValue1 == "Technical issue")
                                    ? gSecondaryColor
                                    : newBlackColor,
                                fontSize: fontSize12,
                              ),
                            ),
                            Transform.scale(
                              scale: 1.0,
                              child: Radio(
                                value: "Technical issue",
                                // fillColor:
                                //     MaterialStateProperty.all(gSecondaryColor),
                                groupValue: selectedValue1,
                                activeColor: gSecondaryColor,
                                onChanged: (value) {
                                  setState(() {
                                    selectedValue1 = value as String;
                                    // Get.back();
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      height: 1,
                      margin: EdgeInsets.symmetric(vertical: 1.5.h),
                      color: Colors.grey.withOpacity(0.5),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedValue1 = "Others :";
                            print("selectedValue1 : $selectedValue1");
                          });
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Others :',
                              style: TextStyle(
                                fontFamily: (selectedValue1 == "Others :")
                                    ? fontMedium
                                    : fontBook,
                                color: (selectedValue1 == "Others :")
                                    ? gSecondaryColor
                                    : newBlackColor,
                                fontSize: fontSize12,
                              ),
                            ),
                            Transform.scale(
                              scale: 1.0,
                              child: Radio(
                                value: "Others :",
                                activeColor: gSecondaryColor,
                                groupValue: selectedValue1,
                                onChanged: (value) {
                                  setState(() {
                                    selectedValue1 = value as String;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      height: 1,
                      margin: EdgeInsets.symmetric(vertical: 1.5.h),
                      color: Colors.grey.withOpacity(0.5),
                    ),
                    selectedValue1 == "Others :"
                        ? Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 2.w, vertical: 1.h),
                            margin: EdgeInsets.symmetric(
                                vertical: 2.h, horizontal: 5.w),
                            decoration: BoxDecoration(
                              color: gWhiteColor,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.5),
                                  offset: const Offset(2, 3),
                                  blurRadius: 5,
                                ),
                              ],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: TextField(
                              maxLines: null,
                              controller: otherController,
                              textCapitalization: TextCapitalization.sentences,
                              cursorColor: gSecondaryColor,
                              style: LoginScreen().mainTextField(),
                              textInputAction: TextInputAction.next,
                              textAlign: TextAlign.start,
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: "Enter comments",
                                hintStyle: LoginScreen().hintTextField(),
                                suffixIcon: otherController.text.isEmpty
                                    ? Container(width: 0)
                                    : InkWell(
                                        onTap: () {
                                          otherController.clear();
                                        },
                                        child: Icon(
                                          Icons.close,
                                          color: newBlackColor,
                                          size: 2.h,
                                        ),
                                      ),
                              ),
                            ),
                          )
                        : Container(),
                    SizedBox(height: 3.h),
                    selectedValue1.isEmpty
                        ? const SizedBox()
                        : Center(
                            child: IntrinsicWidth(
                              child: GestureDetector(
                                onTap: () {
                                  if (selectedValue1 == "Others :") {
                                    if (otherController.text.isNotEmpty) {
                                      checkStatus = true;
                                      Navigator.pop(context,
                                          "$selectedValue : $selectedValue1 ${otherController.text}");
                                    } else {
                                      GwcApi().showSnackBar(
                                          context, "Please Enter Your Answer",
                                          isError: true);
                                    }
                                  } else {
                                    checkStatus = true;
                                    Navigator.pop(context,
                                        "$selectedValue : $selectedValue1");
                                  }
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 1.5.h, horizontal: 5.w),
                                  decoration: BoxDecoration(
                                    color: gSecondaryColor,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                        color: gSecondaryColor, width: 1),
                                  ),
                                  child: Text(
                                    'Submit',
                                    style:
                                        LoginScreen().buttonText(gWhiteColor),
                                  ),
                                ),
                              ),
                            ),
                          ),
                    SizedBox(height: 3.h),
                  ],
                ),
              ),
            ),
          );
        });
      });

  Future<String?> buildPackedDetails() => showDialog<String>(
      barrierDismissible: false,
      barrierColor: gBlackColor.withOpacity(0.1),
      context: context,
      builder: (context) {
        return StatefulBuilder(builder: (_, setstate) {
          return Material(
            color: gBlackColor.withOpacity(0.1),
            child: Center(
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 8.w),
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
                decoration: BoxDecoration(
                  color: gWhiteColor,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: lightTextColor, width: 1),
                ),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Center(
                                child: Text(
                                  "Packed",
                                  style: BottomSheetTextStyle().headingText(),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.close,
                                color: gBlackColor,
                                size: 3.h,
                              ),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),
                        Container(
                          height: 1,
                          margin: EdgeInsets.symmetric(
                              vertical: 0.5.h, horizontal: 25.w),
                          color: Colors.grey.withOpacity(0.8),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          "Enter the Total weight of Package",
                          style: BottomSheetTextStyle().subHeadingText(),
                        ),
                        SizedBox(height: 4.h),
                        Container(
                          height: 7.h,
                          decoration: BoxDecoration(
                            color: gWhiteColor,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(0.5),
                                offset: const Offset(2, 3),
                                blurRadius: 5,
                              ),
                            ],
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: TextFormField(
                            controller: weightController,
                            key: weightFormKey,
                            textAlign: TextAlign.start,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: false,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^[0-9]+.?[0-9]*')),
                              // LengthLimitingTextInputFormatter(5),
                            ],
                            onChanged: (value) {
                              setstate(() {
                                weightFormKey.currentState?.validate();
                              });
                            },
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.only(left: 2.w),
                              border: InputBorder.none,
                              hintText: "Enter weight in Kg",
                              hintStyle: LoginScreen().hintTextField(),
                            ),
                            style: LoginScreen().mainTextField(),
                          ),
                        ),
                        SizedBox(height: 6.h),
                        SizedBox(
                          height: 7.8.h,
                          width: double.maxFinite,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children: [
                              buildTextFields(
                                lengthController,
                                "Length",
                                lengthFormKey,
                                (value) {
                                  setstate(() {
                                    lengthFormKey.currentState?.validate();
                                  });
                                },
                              ),
                              SizedBox(width: 3.w),
                              buildTextFields(
                                breadthController,
                                "Breadth",
                                breadthFormKey,
                                (value) {
                                  setstate(() {
                                    breadthFormKey.currentState?.validate();
                                  });
                                },
                              ),
                              SizedBox(width: 3.w),
                              buildTextFields(
                                heightController,
                                "Height",
                                heightFormKey,
                                (value) {
                                  setstate(() {
                                    heightFormKey.currentState?.validate();
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 5.h),
                        Center(
                          child: GestureDetector(
                            onTap: () {
                              print("weight : ${weightController.text}");
                              print("length : ${lengthController.text}");
                              print("breadth : ${breadthController.text}");
                              print("height : ${heightController.text}");

                              if (weightController.text.isNotEmpty &&
                                  lengthController.text.isNotEmpty &&
                                  breadthController.text.isNotEmpty &&
                                  heightController.text.isNotEmpty) {
                                setstate(() {
                                  weight =
                                      "${weightController.text.toString()} kg";
                                  length =
                                      "${lengthController.text.toString()} cm";
                                  breadth =
                                      "${breadthController.text.toString()} cm";
                                  height =
                                      "${heightController.text.toString()} cm";
                                });
                                checkStatus = true;
                                Navigator.pop(context,
                                    "Weight : $weight\nLength : $length\nBreadth : $breadth\nHeight : $height");
                                print("weight kg : $weight");
                                print("length cm : $length");
                                print("breadth cm : $breadth");
                                print("height cm : $height");
                              } else {
                                GwcApi().showSnackBar(
                                    context, "Please Enter Your Answer",
                                    isError: true);
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  vertical: 1.5.h, horizontal: 5.w),
                              decoration: BoxDecoration(
                                color: gSecondaryColor,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Submit',
                                style: LoginScreen().buttonText(gWhiteColor),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        });
      });

  buildTextFields(TextEditingController? controller, String hintText,
      Key formFieldKey, func) {
    return Container(
      height: 7.h,
      width: 23.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            blurRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: controller,
              key: formFieldKey,
              textAlign: TextAlign.start,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: false,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^[0-9]+.?[0-9]*')),
                // LengthLimitingTextInputFormatter(5),
              ],
              onChanged: func,
              decoration: InputDecoration(
                contentPadding: EdgeInsets.only(left: 1.w),
                hintText: hintText,
                hintStyle: LoginScreen().hintTextField(),
                border: InputBorder.none,
              ),
              style: LoginScreen().mainTextField(),
            ),
          ),
          Container(
            height: 8.h,
            padding: EdgeInsets.symmetric(horizontal: 1.w),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
              color: Colors.blueAccent,
            ),
            child: Center(
              child: Text(
                "cm",
                style: TextStyle(
                  fontFamily: "GothamBook",
                  color: gWhiteColor,
                  fontSize: 13.dp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  sendStatus() async {
    setState(() {
      isLoading = true;
    });
    print("---------Send Status---------");

    // Map<String, dynamic> bodyParam = {
    //   "pickup_postcode": 560092,
    //   "delivery_postcode": int.parse(widget.item.customerPincode.toString()),
    //   "weight": totalWeight,
    //   "cod": false
    // };
    try {
      final result = await repository.serviceAvailabilityRepo(
          int.parse(widget.item.customerPincode.toString()), double.parse("${widget.item.shipments?.first.weight}"));

      if (result.runtimeType == GetServiceAbilityModel) {
        GetServiceAbilityModel model = result as GetServiceAbilityModel;

        List<AvailableCourierCompany> availableCouriers =
            model.data?.data?.availableCourierCompanies ?? [];

        List<AvailableCourierCompany> selectedCouriers = [];

        for (var courier in availableCouriers) {
          String name = courier.courierName?.toLowerCase() ?? "";

          if (name.contains("amazon") || name.contains("blue dart")) {
            selectedCouriers.add(courier);
          }
        }

        print("Selected Couriers:");
        for (var courier in selectedCouriers) {
          print("${courier.courierCompanyId} - ${courier.courierName}");
        }

        if (selectedCouriers.isNotEmpty) {
          print("Couriers : $selectedCouriers");
          await assignCourierStatus(selectedCouriers);
        } else {
          setState(() {
            isLoading = false;
          });
          showErrorDialog(
              "Error", "No Amazon and Blue dart courier Found for this order");
        }

        // // Extract courier details
        // AvailableCourierCompany? selectedCourier;
        //
        // for (var courier in availableCouriers) {
        //   if (courier.courierName.toString() == "Amazon Shipping Surface 1kg") {
        //     selectedCourier = courier;
        //     break;
        //   }
        // }
        //
        // if (selectedCourier == null) {
        //   for (var courier in availableCouriers) {
        //     if (courier.courierName.toString() == "Blue Dart Surface") {
        //       selectedCourier = courier;
        //       break;
        //     }
        //   }
        // }

        // if (selectedCourier != null) {
        //   String courierName = selectedCourier.courierName ?? '';
        //   String courierId = selectedCourier.courierCompanyId ??
        //       ''; // Assuming courier_id is an integer
        //
        //   await assignCourierStatus(courierId);
        // } else {
        //   print("No suitable courier found, skipping API call.");
        // }
      } else {
        setState(() {
          isLoading = false;
        });
        ErrorModel response = result as ErrorModel;
        showErrorDialog("Error", response.message!);
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      showErrorDialog("Error", e.toString());
    }
  }

  assignCourierStatus(List<AvailableCourierCompany> courierItems) async {
    print("---------Assign Courier Status---------");

    for (var courier in courierItems) {
      try {
        final result = await repository.assignCourierRepo(
            "${widget.item.shipments?.first.id}",
            courier.courierCompanyId ?? '');

        if (result.runtimeType == AssignCourierModel) {
          print("Courier assigned successfully: ${courier.courierName}");
          await pickupGenerateStatus();
          return; // Stop if successful
        } else {
          print("Assignment failed for: ${courier.courierName}");
          ShipRocketErrorModel response = result as ShipRocketErrorModel;
          setState(() {
            isLoading = false;
          });
          // showErrorDialog("Error", response.message!);
        }
      } catch (e) {
        print("Error assigning ${courier.courierName}: $e");
        // showErrorDialog("Error", e.toString());
      }
    }

    // If none of the couriers worked, show an error popup
    setState(() {
      isLoading = false;
    });
    showErrorDialog(
        "Error", "Both Amazon and Blue Dart courier assignments failed.");
  }

  // assignCourierStatus(List<AvailableCourierCompany> courierItems) async {
  //   print("---------Assign Courier Status---------");
  //
  //   try {
  //     final result = await repository.assignCourierRepo(
  //         "${widget.item.shipments?.first.id}", courierItems.first.courierCompanyId ?? '');
  //
  //     if (result.runtimeType == AssignCourierModel) {
  //       AssignCourierModel model = result as AssignCourierModel;
  //
  //       await pickupGenerateStatus();
  //     } else {
  //       ErrorModel response = result as ErrorModel;
  //       setState(() {
  //         isLoading = false;
  //       });
  //       showErrorDialog("Error", response.message!);
  //       GwcApi().showSnackBar(context, response.message!, isError: true);
  //     }
  //   } catch (e) {
  //     setState(() {
  //       isLoading = false;
  //     });
  //     showErrorDialog("Error", e.toString());
  //   }
  // }

  pickupGenerateStatus() async {
    print("---------Pickup Generate Status---------");

    Map<String, dynamic> bodyParam = {
      "shipment_id": widget.item.shipments?.first.id,
    };
    try {
      final result = await repository
          .pickupGenerateRepo("${widget.item.shipments?.first.id}");

      if (result.runtimeType == PickupGenerateModel) {
        PickupGenerateModel model = result as PickupGenerateModel;
        setState(() {
          isLoading = false;
        });
        showErrorDialog("Success", model.data?.response?.data ?? '');
      } else {
        ShipRocketErrorModel response = result as ShipRocketErrorModel;
        setState(() {
          isLoading = false;
        });
        showErrorDialog("Error", response.message ?? '');
        // GwcApi().showSnackBar(context, response.message!, isError: true);
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      showErrorDialog("Error", e.toString());
    }
  }

  // Function to show error dialog
  void showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: gWhiteColor,
        title: Text(
          title,
          // textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: fontMedium,
            fontSize: 16.dp,
            color: gBlackColor,
          ),
        ),
        content: Text(
          message,
          // textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: fontBook,
            fontSize: 15.dp,
            color: gBlackColor,
          ),
        ),
        actions: [
          ButtonWidget(
            text: "OK",
            onPressed: () {
              if (title == "Success") {
                // context.go('/dash?index=3&tapIndex=1');
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) =>
                    const DashboardScreen(index: 2, tapIndex: 1),
                  ),
                );
              } else {
                Navigator.pop(context);
              }
            },
            isLoading: false,
            // buttonWidth: 15.w,
            radius: 8,
          ),
          // TextButton(
          //   onPressed: () {
          //     if (title == "Success") {
          //       Navigator.of(context).pushReplacement(
          //         MaterialPageRoute(
          //           builder: (context) =>
          //               const DashboardScreen(index: 2, tapIndex: 2),
          //         ),
          //       );
          //     } else {
          //       Navigator.pop(context);
          //     }
          //   },
          //   child: Text(
          //     "OK",
          //     style: TextStyle(
          //       fontFamily: fontBook,
          //       fontSize: 15.dp,
          //       color: gBlackColor,
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }

  final ShipRocketRepository repository = ShipRocketRepository(
    apiClient: ApiClient(
      httpClient: http.Client(),
    ),
  );
}
