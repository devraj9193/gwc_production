import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/button/button_widget.dart';
import '../../../common_widget/button/pack_button_visibility.dart';
import '../../../controller/providers/shipping_orders_provider.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../widgets/common_divider.dart';
import '../common_screen/packed_details_dialog.dart';

class PausedPackedDetails extends StatefulWidget {
  final String userId;
  final String id;
  final String userName;
  final String note;
  final String pinCode;
  const PausedPackedDetails({
    Key? key,
    required this.userId,
    required this.userName,
    required this.note,
    required this.pinCode,
    required this.id,
  }) : super(key: key);

  @override
  State<PausedPackedDetails> createState() => _PausedPackedDetailsState();
}

class _PausedPackedDetailsState extends State<PausedPackedDetails> {
  final otherController = TextEditingController();
  bool checkStatus = false;
  String selectedValue = "", selectedValue1 = "", packedStatus = "";
  String? weight, length, breadth, height;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ShippingOrdersProvider>(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildStatusSelection(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.h),
          child: checkStatus
              ? buildConfirmationText(provider)
              : selectedValue.isNotEmpty
                  ? buildNextButton(provider)
                  : const SizedBox(),
        ),
        SizedBox(height: 2.h),
      ],
    );
  }

  Widget buildStatusSelection() {
    return Padding(
      padding: EdgeInsets.only(left: 5.w),
      child: Row(
        children: ["paused", "packed"].map((value) {
          return Padding(
            padding: EdgeInsets.only(right: 5.w),
            child: IgnorePointer(
              ignoring: checkStatus,
              child: GestureDetector(
                onTap: () => setState(() => selectedValue = value),
                child: Row(
                  children: [
                    Radio<String>(
                      value: value,
                      groupValue: selectedValue,
                      activeColor: gSecondaryColor,
                      onChanged: (val) => setState(() => selectedValue = val!),
                    ),
                    Text(
                      value,
                      style: TextStyle(
                        fontFamily: fontMedium,
                        color: selectedValue == value
                            ? gSecondaryColor
                            : newBlackColor,
                        fontSize: fontSize15,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget buildConfirmationText(ShippingOrdersProvider provider) {
    return Column(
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
            child: ButtonWidget(
              text: "Submit",
              onPressed: provider.isPacking
                  ? () {}
                  : () => provider.packOrder(
                        context: context,
                        status: selectedValue,
                        id: widget.id,
                        reason: selectedValue1,
                        userId: widget.userId.toString(),
                        pinCode: widget.pinCode,
                        weight: double.parse(provider.weightController.text),
                        length: provider.lengthController.text,
                        breadth: provider.breadthController.text,
                        height: provider.heightController.text,
                      ),
              isLoading: provider.isPacking,
              // buttonWidth:
              //     MediaQuery.of(context).size.shortestSide < 600 ? 16.w : 8.w,
              radius: 8,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildNextButton(ShippingOrdersProvider provider) {
    return Center(
      child: ButtonWidget(
        text: "Next",
        onPressed: () async {
          final result = selectedValue == "packed"
              ? await showPackedDialog(provider)
              : await showPauseDialog();
          if (result?.isNotEmpty == true)
            setState(() => packedStatus = result!);
        },
        // buttonWidth:
        //     MediaQuery.of(context).size.shortestSide < 600 ? 16.w : 8.w,
        radius: 8,
        isLoading: false,
      ),
    );
  }

  Future<String?> showPackedDialog(ShippingOrdersProvider provider) {
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PackedDetailsDialog(
        id: widget.id,
        pinCode: widget.pinCode,
        weightController: provider.weightController,
        lengthController: provider.lengthController,
        breadthController: provider.breadthController,
        heightController: provider.heightController,
        onSubmit: () {
          weight = "${provider.weightController.text} kg";
          length = "${provider.lengthController.text} cm";
          breadth = "${provider.breadthController.text} cm";
          height = "${provider.heightController.text} cm";
          checkStatus = true;
          Navigator.pop(context,
              "Weight: $weight\nLength: $length\nBreadth: $breadth\nHeight: $height");
        },
      ),
    );
  }

  Future<String?> showPauseDialog() {
    final reasons = [
      "Packets are out of stock",
      "Items are out of stock",
      "Technical issue",
      "Others :"
    ];

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (_, setState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              child: Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: kWhiteColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Center(
                            child: Text(
                              'Paused',
                              style: TextStyle(
                                fontFamily: fontBold,
                                color: gBlackColor,
                                fontSize: fontSize15,
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(1),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: gBlackColor, width: 1),
                            ),
                            child: Icon(
                              Icons.clear,
                              color: gBlackColor,
                              size: 2.5.h,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                      ],
                    ),
                    const CommonDivider(horizontalMargin: 25),
                    SizedBox(height: 4.h),
                    ...reasons.map((reason) => PauseReasonOption(
                          reason: reason,
                          selected: selectedValue1,
                          onSelect: (val) =>
                              setState(() => selectedValue1 = val),
                        )),
                    if (selectedValue1 == "Others :")
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        child: TextField(
                          controller: otherController,
                          decoration: InputDecoration(
                            hintText: "Enter comments",
                            suffixIcon: otherController.text.isEmpty
                                ? null
                                : IconButton(
                                    icon: Icon(Icons.close, size: 2.h),
                                    onPressed: () => otherController.clear(),
                                  ),
                          ),
                        ),
                      ),
                    SizedBox(height: 2.h),
                    if (selectedValue1.isNotEmpty)
                      ElevatedButton(
                        onPressed: () {
                          if (selectedValue1 == "Others :" &&
                              otherController.text.isEmpty) {
                            GwcApi().showSnackBar(
                                context, "Please Enter Your Answer",
                                isError: true);
                            return;
                          }
                          checkStatus = true;
                          Navigator.pop(
                            context,
                            selectedValue1 == "Others :"
                                ? "$selectedValue : $selectedValue1 ${otherController.text}"
                                : "$selectedValue : $selectedValue1",
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: gSecondaryColor,
                          padding: EdgeInsets.symmetric(
                              horizontal: 5.w, vertical: 1.5.h),
                        ),
                        child: Text('Submit',
                            style: LoginScreen().buttonText(gWhiteColor)),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class PauseReasonOption extends StatelessWidget {
  final String reason, selected;
  final ValueChanged<String> onSelect;

  const PauseReasonOption({
    Key? key,
    required this.reason,
    required this.selected,
    required this.onSelect,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(
        reason,
        style: TextStyle(
          fontFamily: selected == reason ? fontMedium : fontBook,
          color: selected == reason ? gSecondaryColor : newBlackColor,
          fontSize: fontSize12,
        ),
      ),
      trailing: Radio(
        value: reason,
        groupValue: selected,
        onChanged: (value) => onSelect(value as String),
        activeColor: gSecondaryColor,
      ),
      onTap: () => onSelect(reason),
    );
  }
}

// class _PausedPackedDetailsState extends State<PausedPackedDetails> {
//   final otherController = TextEditingController();
//
//   bool checkStatus = false;
//   String selectedValue = "", selectedValue1 = "", packedStatus = "";
//   String? weight, length, breadth, height;
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<ShippingOrdersProvider>(context);
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: EdgeInsets.only(left: 5.w),
//           child: Row(
//             children: [
//               buildStatusRadio("paused", "Paused"),
//               SizedBox(width: 5.w),
//               buildStatusRadio("packed", "Packed"),
//             ],
//           ),
//         ),
//         buildRadioButtons(provider),
//         SizedBox(height: 2.h),
//       ],
//     );
//   }
//
//   Widget buildStatusRadio(String value, String label) {
//     return IgnorePointer(
//       ignoring: checkStatus,
//       child: GestureDetector(
//         onTap: () => setState(() => selectedValue = value),
//         child: Row(
//           children: [
//             Radio(
//               value: value,
//               groupValue: selectedValue,
//               activeColor: gSecondaryColor,
//               onChanged: (val) => setState(() => selectedValue = val as String),
//             ),
//             SizedBox(width: 0.5.w),
//             Text(
//               label,
//               style: TextStyle(
//                 fontFamily: fontMedium,
//                 color: selectedValue == value ? gSecondaryColor : newBlackColor,
//                 fontSize: fontSize15,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget buildRadioButtons(ShippingOrdersProvider provider) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 5.w),
//       child: checkStatus
//           ? Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           SizedBox(height: 3.h),
//           Text(
//             packedStatus,
//             style: TextStyle(
//               height: 1.5,
//               color: newBlackColor,
//               fontFamily: fontMedium,
//               fontSize: fontSize13,
//             ),
//           ),
//           Center(
//             child: PackButtonVisibility(
//               child: ButtonWidget(
//                 text: "Submit",
//                 onPressed: provider.isPacking
//                     ? (){}
//                     : () {
//                   provider.packOrder(
//                     context: context,
//                     status: selectedValue,
//                     id: widget.id,
//                     reason: selectedValue1,
//                     userId: widget.userId.toString(),
//                     pinCode: widget.pinCode,
//                     weight: double.parse(provider.weightController.text),
//                     length: provider.lengthController.text,
//                     breadth: provider.breadthController.text,
//                     height: provider.heightController.text,
//                   );
//                 },
//                 isLoading: provider.isPacking,
//                 buttonWidth: MediaQuery.of(context).size.shortestSide < 600 ? 16.w : 8.w,
//                 radius: 8,
//               ),
//             ),
//           ),
//         ],
//       )
//           : selectedValue.isEmpty
//           ? const SizedBox()
//           : Center(
//         child: ButtonWidget(
//           text: "Next",
//           onPressed: () async {
//             final status = selectedValue == "packed"
//                 ? await buildPackedDetails(provider)
//                 : await buildPauseDetails();
//
//             if (status?.isNotEmpty == true) {
//               setState(() => packedStatus = status!);
//             }
//           },
//           buttonWidth: MediaQuery.of(context).size.shortestSide < 600 ? 16.w : 8.w,
//           radius: 8, isLoading: false,
//         ),
//       ),
//     );
//   }
//
//   Future<String?> buildPackedDetails(ShippingOrdersProvider provider) {
//     return showDialog<String>(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => PackedDetailsDialog(
//         id: widget.id,
//         pinCode: widget.pinCode,
//         weightController: provider.weightController,
//         lengthController: provider.lengthController,
//         breadthController: provider.breadthController,
//         heightController: provider.heightController,
//         onSubmit: () {
//           weight = "${provider.weightController.text} kg";
//           length = "${provider.lengthController.text} cm";
//           breadth = "${provider.breadthController.text} cm";
//           height = "${provider.heightController.text} cm";
//           checkStatus = true;
//           Navigator.pop(context, "Weight: $weight\nLength: $length\nBreadth: $breadth\nHeight: $height");
//         },
//       ),
//     );
//   }
//
//   Future<String?> buildPauseDetails() {
//     final reasons = [
//       "Packets are out of stock",
//       "Items are out of stock",
//       "Technical issue",
//       "Others :"
//     ];
//
//     return showDialog<String>(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (_, setState) {
//             return Dialog(
//               backgroundColor: Colors.transparent,
//               child: Container(
//                 padding: EdgeInsets.all(4.w),
//                 decoration: BoxDecoration(
//                   color: kWhiteColor,
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//                 child: SingleChildScrollView(
//                   child: Column(
//                     children: [
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Center(
//                               child: Text("Paused", style: BottomSheetTextStyle().headingText()),
//                             ),
//                           ),
//                           IconButton(
//                             icon: Icon(Icons.close, color: gBlackColor, size: 3.h),
//                             onPressed: () => Navigator.pop(context),
//                           ),
//                         ],
//                       ),
//                       const Divider(color: newLightGreyColor),
//                       ...reasons.map((reason) => PauseReasonOption(
//                         reason: reason,
//                         selected: selectedValue1,
//                         onSelect: (val) => setState(() => selectedValue1 = val),
//                       )),
//                       if (selectedValue1 == "Others :")
//                         Padding(
//                           padding: EdgeInsets.symmetric(vertical: 2.h),
//                           child: TextField(
//                             controller: otherController,
//                             decoration: InputDecoration(
//                               hintText: "Enter comments",
//                               suffixIcon: otherController.text.isEmpty
//                                   ? null
//                                   : IconButton(
//                                 icon: Icon(Icons.close, size: 2.h),
//                                 onPressed: () => otherController.clear(),
//                               ),
//                             ),
//                           ),
//                         ),
//                       SizedBox(height: 2.h),
//                       if (selectedValue1.isNotEmpty)
//                         ElevatedButton(
//                           onPressed: () {
//                             if (selectedValue1 == "Others :" && otherController.text.isEmpty) {
//                               GwcApi().showSnackBar(context, "Please Enter Your Answer", isError: true);
//                               return;
//                             }
//                             checkStatus = true;
//                             Navigator.pop(context, selectedValue1 == "Others :"
//                                 ? "$selectedValue : $selectedValue1 ${otherController.text}"
//                                 : "$selectedValue : $selectedValue1");
//                           },
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: gSecondaryColor,
//                             padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
//                           ),
//                           child: Text('Submit', style: LoginScreen().buttonText(gWhiteColor)),
//                         ),
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }
//

// class _PausedPackedDetailsState extends State<PausedPackedDetails>
//     with SingleTickerProviderStateMixin {
//   final TextEditingController otherController = TextEditingController();
//
//   bool checkStatus = false;
//   String selectedValue = "";
//   String selectedValue1 = "";
//   String packedStatus = "";
//
//   String? weight, length, breadth, height, other;
//
//   late ShippingOrdersProvider provider;
//
//   @override
//   void initState() {
//     super.initState();
//
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       provider = Provider.of<ShippingOrdersProvider>(context, listen: false);
//       provider.getShippingItems(
//           widget.userId, this); // <-- pass `TickerProvider`
//     });
//   }
//
//   @override
//   void dispose() {
//     provider.disposeTabController();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<ShippingOrdersProvider>(context);
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(height: 1.h),
//         ShippingGrid(
//           items: shippingDetails,
//           onItemTap: (String id) {
//             switch (id) {
//               case "3":
//                 Navigator.of(context).push(MaterialPageRoute(
//                   builder: (_) => WelcomeLetterScreen(
//                     userName: widget.userName,
//                   ),
//                 ));
//                 break;
//             }
//           },
//           backgroundColor: gSecondaryColor,
//           iconColor: gWhiteColor,
//           showOnlyThirdItem: true,
//         ),
//         ShippingProductScreen(userId: widget.userId),
//         Padding(
//           padding: EdgeInsets.only(left: 5.w),
//           child: IgnorePointer(
//             ignoring: false,
//             child: Row(
//               children: [
//                 GestureDetector(
//                   onTap: () {
//                     setState(() {
//                       selectedValue = "paused";
//                     });
//                   },
//                   child: Row(
//                     children: [
//                       Transform.scale(
//                         scale: 1.0,
//                         child: Radio(
//                           value: "paused",
//                           activeColor: gSecondaryColor,
//                           groupValue: selectedValue,
//                           onChanged: (value) {
//                             setState(() {
//                               selectedValue = value as String;
//                             });
//                           },
//                         ),
//                       ),
//                       SizedBox(width: 0.5.w),
//                       Text(
//                         'Paused',
//                         style: TextStyle(
//                           fontFamily: fontMedium,
//                           color: (selectedValue == "paused")
//                               ? gSecondaryColor
//                               : newBlackColor,
//                           fontSize: fontSize15,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 SizedBox(width: 5.w),
//                 GestureDetector(
//                   onTap: () async {
//                     setState(() {
//                       selectedValue = "packed";
//                     });
//                   },
//                   child: Row(
//                     children: [
//                       Transform.scale(
//                         scale: 1.0,
//                         child: Radio(
//                           value: "packed",
//                           activeColor: gSecondaryColor,
//                           groupValue: selectedValue,
//                           onChanged: (value) async {
//                             setState(() {
//                               selectedValue = value as String;
//                             });
//                           },
//                         ),
//                       ),
//                       SizedBox(width: 0.5.w),
//                       Text(
//                         'Packed',
//                         style: TextStyle(
//                           fontFamily: fontMedium,
//                           color: (selectedValue == "packed")
//                               ? gSecondaryColor
//                               : newBlackColor,
//                           fontSize: fontSize15,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         buildRadioButtons(provider),
//         SizedBox(height: 2.h),
//       ],
//     );
//   }
//
//   buildRadioButtons(ShippingOrdersProvider provider) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 5.w),
//       child: checkStatus
//           ? Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 SizedBox(height: 3.h),
//                 Text(
//                   packedStatus,
//                   style: TextStyle(
//                     height: 1.5,
//                     color: newBlackColor,
//                     fontFamily: fontMedium,
//                     fontSize: fontSize13,
//                   ),
//                 ),
//                 Center(
//                   child: ButtonWidget(
//                     text: "Submit",
//                     onPressed: (provider.isPacking)
//                         ? () {}
//                         : () {
//                             provider.packOrder(
//                               context: context,
//                               status: selectedValue,
//                               id: widget.id,
//                               reason: selectedValue1,
//                               userId: widget.userId.toString(),
//                               pinCode: widget.pinCode,
//                               weight:
//                                   double.parse(provider.weightController.text),
//                               length: provider.lengthController.text,
//                               breadth: provider.breadthController.text,
//                               height: provider.heightController.text,
//                             );
//                             // sendStatus();
//                             // sendStatus(widget.userId,widget.pinCode,setState);
//                           },
//                     isLoading: provider.isPacking,
//                     buttonWidth: MediaQuery.of(context).size.shortestSide < 600
//                         ? 16.w
//                         : 8.w,
//                     radius: 8,
//                   ),
//                   // IntrinsicWidth(
//                   //   child: GestureDetector(
//                   //     onTap: (isLoading)
//                   //         ? null
//                   //         : () {
//                   //             print("IS LOADING : $isLoading");
//                   //             sendStatus(widget.userId,widget.pinCode,setState);
//                   //           },
//                   //     child: Container(
//                   //       padding: EdgeInsets.symmetric(
//                   //           vertical: 1.5.h, horizontal: 5.w),
//                   //       margin: EdgeInsets.only(top: 8.h),
//                   //       decoration: BoxDecoration(
//                   //         color: gSecondaryColor,
//                   //         borderRadius: BorderRadius.circular(10),
//                   //         border: Border.all(color: gMainColor, width: 1),
//                   //       ),
//                   //       child: (isLoading)
//                   //           ? buildThreeBounceIndicator(color: gMainColor)
//                   //           : Text(
//                   //               'Submit',
//                   //               style: LoginScreen().buttonText(gWhiteColor),
//                   //             ),
//                   //     ),
//                   //   ),
//                   // ),
//                 ),
//               ],
//             )
//           : selectedValue.isEmpty
//               ? const SizedBox()
//               : Center(
//                   child: ButtonWidget(
//                     text: "Next",
//                     onPressed: selectedValue == "packed"
//                         ? () async {
//                             final status = await buildPackedDetails(
//                                 widget.userId,
//                                 widget.pinCode,
//                                 widget.id,
//                                 provider);
//
//                             if (status == null || status.isEmpty) return;
//
//                             setState(() {
//                               packedStatus = status;
//                             });
//                           }
//                         : () async {
//                             final status = await buildPauseDetails();
//
//                             if (status == null || status.isEmpty) return;
//
//                             setState(() {
//                               packedStatus = status;
//                             });
//                           },
//                     isLoading: false,
//                     buttonWidth: MediaQuery.of(context).size.shortestSide < 600
//                         ? 16.w
//                         : 8.w,
//                     radius: 8,
//                   ),
//                   // IntrinsicWidth(
//                   //   child: GestureDetector(
//                   //     onTap: selectedValue == "packed"
//                   //         ? () async {
//                   //             final status = await buildPackedDetails();
//                   //
//                   //             if (status == null || status.isEmpty) return;
//                   //
//                   //             setState(() {
//                   //               packedStatus = status;
//                   //             });
//                   //           }
//                   //         : () async {
//                   //             final status = await buildPauseDetails();
//                   //
//                   //             if (status == null || status.isEmpty) return;
//                   //
//                   //             setState(() {
//                   //               packedStatus = status;
//                   //             });
//                   //           },
//                   //     child: Container(
//                   //       padding:
//                   //           EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 5.w),
//                   //       margin: EdgeInsets.only(top: 8.h),
//                   //       decoration: BoxDecoration(
//                   //         color: gSecondaryColor,
//                   //         borderRadius: BorderRadius.circular(10),
//                   //         border: Border.all(color: gMainColor, width: 1),
//                   //       ),
//                   //       child: (isLoading)
//                   //           ? buildThreeBounceIndicator(color: gMainColor)
//                   //           : Text(
//                   //               'Next',
//                   //               style: LoginScreen().buttonText(gWhiteColor),
//                   //             ),
//                   //     ),
//                   //   ),
//                   // ),
//                 ),
//     );
//   }
//
//   Future<String?> buildPauseDetails() => showDialog<String>(
//       barrierDismissible: false,
//       barrierColor: gBlackColor.withOpacity(0.1),
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(builder: (_, setState) {
//           return Material(
//             color: gBlackColor.withOpacity(0.1),
//             child: Container(
//               // height: size.height * 1.2,
//               // width: 100.w,
//               margin: EdgeInsets.only(
//                   left: 20.w, right: 20.w, top: 20.h, bottom: 20.h),
//               padding: EdgeInsets.only(left: 5.w, top: 3.h, right: 5.w),
//               decoration: BoxDecoration(
//                   color: kWhiteColor, borderRadius: BorderRadius.circular(40)),
//               child: SingleChildScrollView(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Center(
//                             child: Text(
//                               "Paused",
//                               style: BottomSheetTextStyle().headingText(),
//                             ),
//                           ),
//                         ),
//                         IconButton(
//                           icon: Icon(
//                             Icons.close,
//                             color: gBlackColor,
//                             size: 3.h,
//                           ),
//                           onPressed: () => Navigator.pop(context),
//                         ),
//                       ],
//                     ),
//                     Center(
//                       child: Container(
//                         height: 1,
//                         width: 40.w,
//                         margin: EdgeInsets.symmetric(vertical: 0.5.h),
//                         color: newLightGreyColor,
//                       ),
//                     ),
//                     SizedBox(height: 4.h),
//                     Padding(
//                       padding: EdgeInsets.symmetric(horizontal: 3.w),
//                       child: GestureDetector(
//                         onTap: () {
//                           setState(() {
//                             selectedValue1 = "Packets are out of stock";
//                             print("selectedValue1 : $selectedValue1");
//                             // Get.back();
//                           });
//                         },
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(
//                               'Packets are out of stock',
//                               style: TextStyle(
//                                 fontFamily: (selectedValue1 ==
//                                         "Packets are out of stock")
//                                     ? fontMedium
//                                     : fontBook,
//                                 color: (selectedValue1 ==
//                                         "Packets are out of stock")
//                                     ? gSecondaryColor
//                                     : newBlackColor,
//                                 fontSize: fontSize12,
//                               ),
//                             ),
//                             Transform.scale(
//                               scale: 1.0,
//                               child: Radio(
//                                 value: "Packets are out of stock",
//                                 activeColor: gSecondaryColor,
//                                 groupValue: selectedValue1,
//                                 onChanged: (value) {
//                                   setState(() {
//                                     selectedValue1 = value as String;
//                                     print("selectedValue1 : $selectedValue1");
//                                     // Get.back();
//                                   });
//                                 },
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     Container(
//                       height: 1,
//                       margin: EdgeInsets.symmetric(vertical: 1.5.h),
//                       color: Colors.grey.withOpacity(0.5),
//                     ),
//                     Padding(
//                       padding: EdgeInsets.symmetric(horizontal: 3.w),
//                       child: GestureDetector(
//                         onTap: () {
//                           setState(() {
//                             selectedValue1 = "Items are out of stock";
//                             print("selectedValue1 : $selectedValue1");
//
//                             // Get.back();
//                           });
//                         },
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(
//                               'Items are out of stock',
//                               style: TextStyle(
//                                 fontFamily:
//                                     (selectedValue1 == "Items are out of stock")
//                                         ? fontMedium
//                                         : fontBook,
//                                 color:
//                                     (selectedValue1 == "Items are out of stock")
//                                         ? gSecondaryColor
//                                         : newBlackColor,
//                                 fontSize: fontSize12,
//                               ),
//                             ),
//                             Transform.scale(
//                               scale: 1.0,
//                               child: Radio(
//                                 value: "Items are out of stock",
//                                 activeColor: gSecondaryColor,
//                                 groupValue: selectedValue1,
//                                 onChanged: (value) {
//                                   setState(() {
//                                     selectedValue1 = value as String;
//                                     // Get.back();
//                                   });
//                                 },
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     Container(
//                       height: 1,
//                       margin: EdgeInsets.symmetric(vertical: 1.5.h),
//                       color: Colors.grey.withOpacity(0.5),
//                     ),
//                     Padding(
//                       padding: EdgeInsets.symmetric(horizontal: 3.w),
//                       child: GestureDetector(
//                         onTap: () {
//                           setState(() {
//                             selectedValue1 = "Technical issue";
//                             print("selectedValue1 : $selectedValue1");
//
//                             // Get.back();
//                           });
//                         },
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(
//                               'Technical issue',
//                               style: TextStyle(
//                                 fontFamily:
//                                     (selectedValue1 == "Technical issue")
//                                         ? fontMedium
//                                         : fontBook,
//                                 color: (selectedValue1 == "Technical issue")
//                                     ? gSecondaryColor
//                                     : newBlackColor,
//                                 fontSize: fontSize12,
//                               ),
//                             ),
//                             Transform.scale(
//                               scale: 1.0,
//                               child: Radio(
//                                 value: "Technical issue",
//                                 // fillColor:
//                                 //     MaterialStateProperty.all(gSecondaryColor),
//                                 groupValue: selectedValue1,
//                                 activeColor: gSecondaryColor,
//                                 onChanged: (value) {
//                                   setState(() {
//                                     selectedValue1 = value as String;
//                                     // Get.back();
//                                   });
//                                 },
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     Container(
//                       height: 1,
//                       margin: EdgeInsets.symmetric(vertical: 1.5.h),
//                       color: Colors.grey.withOpacity(0.5),
//                     ),
//                     Padding(
//                       padding: EdgeInsets.symmetric(horizontal: 3.w),
//                       child: GestureDetector(
//                         onTap: () {
//                           setState(() {
//                             selectedValue1 = "Others :";
//                             print("selectedValue1 : $selectedValue1");
//                           });
//                         },
//                         child: Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(
//                               'Others :',
//                               style: TextStyle(
//                                 fontFamily: (selectedValue1 == "Others :")
//                                     ? fontMedium
//                                     : fontBook,
//                                 color: (selectedValue1 == "Others :")
//                                     ? gSecondaryColor
//                                     : newBlackColor,
//                                 fontSize: fontSize12,
//                               ),
//                             ),
//                             Transform.scale(
//                               scale: 1.0,
//                               child: Radio(
//                                 value: "Others :",
//                                 activeColor: gSecondaryColor,
//                                 groupValue: selectedValue1,
//                                 onChanged: (value) {
//                                   setState(() {
//                                     selectedValue1 = value as String;
//                                   });
//                                 },
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     Container(
//                       height: 1,
//                       margin: EdgeInsets.symmetric(vertical: 1.5.h),
//                       color: Colors.grey.withOpacity(0.5),
//                     ),
//                     selectedValue1 == "Others :"
//                         ? Container(
//                             padding: EdgeInsets.symmetric(
//                                 horizontal: 2.w, vertical: 1.h),
//                             margin: EdgeInsets.symmetric(
//                                 vertical: 2.h, horizontal: 5.w),
//                             decoration: BoxDecoration(
//                               color: gWhiteColor,
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.grey.withOpacity(0.5),
//                                   offset: const Offset(2, 3),
//                                   blurRadius: 5,
//                                 ),
//                               ],
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             child: TextField(
//                               maxLines: null,
//                               controller: otherController,
//                               textCapitalization: TextCapitalization.sentences,
//                               cursorColor: gSecondaryColor,
//                               style: LoginScreen().mainTextField(),
//                               textInputAction: TextInputAction.next,
//                               textAlign: TextAlign.start,
//                               decoration: InputDecoration(
//                                 border: InputBorder.none,
//                                 hintText: "Enter comments",
//                                 hintStyle: LoginScreen().hintTextField(),
//                                 suffixIcon: otherController.text.isEmpty
//                                     ? Container(width: 0)
//                                     : InkWell(
//                                         onTap: () {
//                                           otherController.clear();
//                                         },
//                                         child: Icon(
//                                           Icons.close,
//                                           color: newBlackColor,
//                                           size: 2.h,
//                                         ),
//                                       ),
//                               ),
//                             ),
//                           )
//                         : Container(),
//                     SizedBox(height: 3.h),
//                     selectedValue1.isEmpty
//                         ? const SizedBox()
//                         : Center(
//                             child: IntrinsicWidth(
//                               child: GestureDetector(
//                                 onTap: () {
//                                   if (selectedValue1 == "Others :") {
//                                     if (otherController.text.isNotEmpty) {
//                                       checkStatus = true;
//                                       Navigator.pop(context,
//                                           "$selectedValue : $selectedValue1 ${otherController.text}");
//                                     } else {
//                                       GwcApi().showSnackBar(
//                                           context, "Please Enter Your Answer",
//                                           isError: true);
//                                     }
//                                   } else {
//                                     checkStatus = true;
//                                     Navigator.pop(context,
//                                         "$selectedValue : $selectedValue1");
//                                   }
//                                 },
//                                 child: Container(
//                                   padding: EdgeInsets.symmetric(
//                                       vertical: 1.5.h, horizontal: 5.w),
//                                   decoration: BoxDecoration(
//                                     color: gSecondaryColor,
//                                     borderRadius: BorderRadius.circular(10),
//                                     border: Border.all(
//                                         color: gSecondaryColor, width: 1),
//                                   ),
//                                   child: Text(
//                                     'Submit',
//                                     style:
//                                         LoginScreen().buttonText(gWhiteColor),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                     SizedBox(height: 3.h),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         });
//       });
//
//   buildPackedDetails(String userId, String pinCode, String id,
//           ShippingOrdersProvider provider) =>
//       showDialog(
//         context: context,
//         barrierDismissible: false,
//         barrierColor: gBlackColor.withOpacity(0.1),
//         builder: (_) => PackedDetailsDialog(
//           id: id,
//           pinCode: pinCode,
//           weightController: provider.weightController,
//           lengthController: provider.lengthController,
//           breadthController: provider.breadthController,
//           heightController: provider.heightController,
//           onSubmit: () {
//             weight = "${provider.weightController.text.toString()} kg";
//             length = "${provider.lengthController.text.toString()} cm";
//             breadth = "${provider.breadthController.text.toString()} cm";
//             height = "${provider.heightController.text.toString()} cm";
//             checkStatus = true;
//             Navigator.pop(context,
//                 "Weight : $weight\nLength : $length\nBreadth : $breadth\nHeight : $height");
//           },
//         ),
//       );
//
// }
