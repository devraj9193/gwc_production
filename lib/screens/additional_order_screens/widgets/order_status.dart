import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/additional_order_screens/widgets/product_details.dart';
import 'package:provider/provider.dart';
import '../../../common_widget/button/pack_action_row.dart';
import '../../../common_widget/button/pack_button_visibility.dart';
import '../../../common_widget/tracking/welcome_letter.dart';
import '../../../controller/providers/additional_orders_provider.dart';
import '../../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../common_widget/button/button_widget.dart';
import '../../../widgets/shipping_grid_view_data.dart';
import '../../shipping_orders/common_screen/packed_details_dialog.dart';
import '../../shipping_orders/common_screen/shipping_grid_view_widget.dart';

class OrderStatus extends StatefulWidget {
  final AdditionalOrders item;

  const OrderStatus({
    Key? key,
    required this.item,
  }) : super(key: key);

  @override
  State<OrderStatus> createState() => _OrderStatusState();
}

class _OrderStatusState extends State<OrderStatus> {
  // TextEditingController weightController = TextEditingController();
  // TextEditingController lengthController = TextEditingController();
  // TextEditingController breadthController = TextEditingController();
  // TextEditingController heightController = TextEditingController();
  // TextEditingController otherController = TextEditingController();
  //
  // final GlobalKey<FormFieldState> weightFormKey = GlobalKey<FormFieldState>();
  // final GlobalKey<FormFieldState> lengthFormKey = GlobalKey<FormFieldState>();
  // final GlobalKey<FormFieldState> breadthFormKey = GlobalKey<FormFieldState>();
  // final GlobalKey<FormFieldState> heightFormKey = GlobalKey<FormFieldState>();
  //
  // bool isLoading = false;
  // int sum = 0;
  // double totalWeight = 0;
  //
  // @override
  // void initState() {
  //   super.initState();
  //   weightCalculation();
  // }
  //
  // weightCalculation() async {
  //
  //   print("--- Calculation ---");
  //
  //   for (var e in widget.item.productDetails!) {
  //     String weightStr = e.itemWeight!.split(" | ").first.toString().replaceAll("g", "");
  //
  //     print("Weight : $weightStr");
  //
  //     int weight = int.tryParse(weightStr) ?? 0;
  //     sum += ((int.tryParse(e.itemQty ?? "1") ?? 1) * weight);
  //
  //   }
  //
  //   var total = sum + 70;
  //
  //   totalWeight = total / 1000; // Convert grams to kg
  //
  //   print("calc total weight : $totalWeight kg");
  //
  //   weightController = TextEditingController(text: totalWeight.toString());
  //   lengthController = TextEditingController(text: "21");
  //   breadthController = TextEditingController(text: "21");
  //   heightController = TextEditingController(text: "21");
  //
  //   print("--- Calculation ---");
  //
  // }

  bool checkStatus = false;
  String selectedValue = "", packedStatus = "";
  String? weight, length, breadth, height;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AdditionalOrdersProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 1.h),
        ShippingGrid(
          items: shippingDetails,
          onItemTap: (id) {
            if (id == "3") {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WelcomeLetterScreen(userName: widget.item.name ?? ''),
                ),
              );
            }
          },
          backgroundColor: gSecondaryColor,
          iconColor: gWhiteColor,
          showOnlyThirdItem: true,
        ),
        ProductDetails(item: widget.item),
        buildRadioOption("packed"),
        buildActionButtons(provider),
        SizedBox(height: 2.h),
      ],
    );
  }

  Widget buildRadioOption(String value) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 3.w),
      child: GestureDetector(
        onTap: () => setState(() => selectedValue = value),
        child: Row(
          children: [
            Radio(
              value: value,
              groupValue: selectedValue,
              activeColor: gSecondaryColor,
              onChanged: (val) => setState(() => selectedValue = val as String),
            ),
            SizedBox(width: 0.5.w),
            Text(
              'Packed',
              style: TextStyle(
                fontFamily: fontMedium,
                color: selectedValue == value ? gSecondaryColor : newBlackColor,
                fontSize: fontSize15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildActionButtons(AdditionalOrdersProvider provider) {
    if (checkStatus) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 3.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 3.h),
            Text(
              packedStatus,
              style: TextStyle(height: 1.5, color: newBlackColor, fontFamily: fontMedium, fontSize: fontSize13),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PackActionsRow(
                  isPacking: provider.isPacking,
                  onPack: provider.isPacking
                      ? () {}
                      : () => provider.sendStatus(
                    context,
                    widget.item.id.toString(),
                    widget.item.pincode.toString(),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    } else if (selectedValue == "packed") {
      return Center(
        child: ButtonWidget(
          text: "Next",
          onPressed: () async {
            final status = await showPackedDialog(widget.item, context);
            if (status?.isNotEmpty == true) {
              setState(() => packedStatus = status!);
            }
          },
          // buttonWidth: MediaQuery.of(context).size.shortestSide < 600 ? 15.w : 7.w,
          radius: 8, isLoading: false,
        ),
      );
    }
    return const SizedBox();
  }

  Future<String?> showPackedDialog(AdditionalOrders data, BuildContext context) {
    return showDialog<String>(
      context: context,
      builder: (_) => Consumer<AdditionalOrdersProvider>(
        builder: (_, provider, __) => PackedDetailsDialog(
          id: data.id.toString(),
          pinCode: data.pincode ?? '',
          weightController: provider.weightController,
          lengthController: provider.lengthController,
          breadthController: provider.breadthController,
          heightController: provider.heightController,
          isPacking: provider.isPacking,
          onSubmit: () {
            final wc = provider.weightController.text;
            final lc = provider.lengthController.text;
            final bc = provider.breadthController.text;
            final hc = provider.heightController.text;

            if ([wc, lc, bc, hc].every((e) => e.isNotEmpty)) {
              weight = "$wc kg";
              length = "$lc cm";
              breadth = "$bc cm";
              height = "$hc cm";
              checkStatus = true;
              Navigator.pop(context, "Weight: $weight\nLength: $length\nBreadth: $breadth\nHeight: $height");
            } else {
              GwcApi().showSnackBar(context, "Please Enter Valid Input", isError: true);
            }
          },
        ),
      ),
    );
  }

  // Future<String?> buildPackedDetails() => showDialog<String>(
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
  //                         children: [
  //                           Expanded(
  //                             child: Center(
  //                               child: Text(
  //                                 "Packed",
  //                                 style: BottomSheetTextStyle().headingText(),
  //                               ),
  //                             ),
  //                           ),
  //                           IconButton(
  //                             icon: Icon(
  //                               Icons.close,
  //                               color: gBlackColor,
  //                               size: 3.h,
  //                             ),
  //                             onPressed: () => Navigator.pop(context),
  //                           ),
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
  //                         child: GestureDetector(
  //                           onTap: () {
  //                             print("weight : ${weightController.text}");
  //                             print("length : ${lengthController.text}");
  //                             print("breadth : ${breadthController.text}");
  //                             print("height : ${heightController.text}");
  //
  //                             if (weightController.text.isNotEmpty &&
  //                                 lengthController.text.isNotEmpty &&
  //                                 breadthController.text.isNotEmpty &&
  //                                 heightController.text.isNotEmpty) {
  //                               setstate(() {
  //                                 weight =
  //                                     "${weightController.text.toString()} kg";
  //                                 length =
  //                                     "${lengthController.text.toString()} cm";
  //                                 breadth =
  //                                     "${breadthController.text.toString()} cm";
  //                                 height =
  //                                     "${heightController.text.toString()} cm";
  //                               });
  //                               checkStatus = true;
  //                               Navigator.pop(context,
  //                                   "Weight : $weight\nLength : $length\nBreadth : $breadth\nHeight : $height");
  //                               print("weight kg : $weight");
  //                               print("length cm : $length");
  //                               print("breadth cm : $breadth");
  //                               print("height cm : $height");
  //                             } else {
  //                               GwcApi().showSnackBar(
  //                                   context, "Please Enter Your Answer",
  //                                   isError: true);
  //                             }
  //                           },
  //                           child: Container(
  //                             padding: EdgeInsets.symmetric(
  //                                 vertical: 1.5.h, horizontal: 5.w),
  //                             decoration: BoxDecoration(
  //                               color: gSecondaryColor,
  //                               borderRadius: BorderRadius.circular(10),
  //                             ),
  //                             child: Text(
  //                               'Submit',
  //                               style: LoginScreen().buttonText(gWhiteColor),
  //                             ),
  //                           ),
  //                         ),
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
  // buildTextFields(TextEditingController? controller, String hintText,
  //     Key formFieldKey, func) {
  //   return Container(
  //     height: 7.h,
  //     width: 23.w,
  //     decoration: BoxDecoration(
  //       borderRadius: BorderRadius.circular(10),
  //       color: Colors.white,
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.grey.withOpacity(0.5),
  //           blurRadius: 2,
  //         ),
  //       ],
  //     ),
  //     child: Row(
  //       children: [
  //         Expanded(
  //           child: TextFormField(
  //             controller: controller,
  //             key: formFieldKey,
  //             textAlign: TextAlign.start,
  //             keyboardType: const TextInputType.numberWithOptions(
  //               decimal: true,
  //               signed: false,
  //             ),
  //             inputFormatters: [
  //               FilteringTextInputFormatter.allow(RegExp(r'^[0-9]+.?[0-9]*')),
  //               // LengthLimitingTextInputFormatter(5),
  //             ],
  //             onChanged: func,
  //             decoration: InputDecoration(
  //               contentPadding: EdgeInsets.only(left: 1.w),
  //               hintText: hintText,
  //               hintStyle: LoginScreen().hintTextField(),
  //               border: InputBorder.none,
  //             ),
  //             style: LoginScreen().mainTextField(),
  //           ),
  //         ),
  //         Container(
  //           height: 8.h,
  //           padding: EdgeInsets.symmetric(horizontal: 1.w),
  //           decoration: const BoxDecoration(
  //             borderRadius: BorderRadius.only(
  //               topRight: Radius.circular(10),
  //               bottomRight: Radius.circular(10),
  //             ),
  //             color: Colors.blueAccent,
  //           ),
  //           child: Center(
  //             child: Text(
  //               "cm",
  //               style: TextStyle(
  //                 fontFamily: "GothamBook",
  //                 color: gWhiteColor,
  //                 fontSize: 13.dp,
  //               ),
  //             ),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // sendStatus() async {
  //   setState(() {
  //     isLoading = true;
  //   });
  //   print("---------Send Shipping Status---------");
  //
  //   Map<String, dynamic> bodyParam = {
  //     // 'phone': widget.item.phone,
  //     // 'status': selectedValue,
  //     // 'reason': selectedValue1,
  //     'weight': weightController.text.toString(),
  //     'length': lengthController.text,
  //     'breadth': breadthController.text,
  //     'height': heightController.text,
  //     'additional_razorpay_id': widget.item.id.toString(),
  //   };
  //
  //   final result = await repository.sendPackedStatusRepo(bodyParam);
  //
  //   if (result.runtimeType == SendShippingStatusModel) {
  //     SendShippingStatusModel model = result as SendShippingStatusModel;
  //     setState(() {
  //       isLoading = false;
  //     });
  //     GwcApi().showSnackBar(context, model.data ?? '', isError: false);
  //     // context.go('/dash?index=1&tapIndex=1');
  //     Navigator.of(context).pushReplacement(
  //       MaterialPageRoute(
  //         builder: (context) => const DashboardScreen(index: 1, tapIndex: 1),
  //       ),
  //     );
  //   } else {
  //     setState(() {
  //       isLoading = false;
  //     });
  //     ErrorModel response = result as ErrorModel;
  //     GwcApi().showSnackBar(context, response.message!, isError: true);
  //   }
  // }
  //
  // final AdditionalOrdersRepo repository = AdditionalOrdersRepo(
  //   apiClient: ApiClient(
  //     httpClient: http.Client(),
  //   ),
  // );
}
