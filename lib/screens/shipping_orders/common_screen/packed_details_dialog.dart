import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:gwc_shipping_web/widgets/loading_indicator.dart';
import 'package:gwc_shipping_web/widgets/widgets.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../widgets/common_divider.dart';
import 'dialog_text_field.dart';

class PackedDetailsDialog extends StatefulWidget {
  final String pinCode;
  final String id;
  final TextEditingController weightController;
  final TextEditingController lengthController;
  final TextEditingController breadthController;
  final TextEditingController heightController;
  final VoidCallback onSubmit;
  final bool isPacking;

  const PackedDetailsDialog({
    Key? key,
    required this.pinCode,
    required this.id,
    required this.weightController,
    required this.lengthController,
    required this.breadthController,
    required this.heightController,
    required this.onSubmit,
    this.isPacking = false,
  }) : super(key: key);

  @override
  State<PackedDetailsDialog> createState() => _PackedDetailsDialogState();
}

class _PackedDetailsDialogState extends State<PackedDetailsDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
      child: Center(
        child: Form(
          key: _formKey,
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
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Center(
                            child: SelectableText(
                              'Packed',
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
                    SelectableText(
                      "Enter the Total weight of Package",
                      style: BottomSheetTextStyle().subHeadingText(),
                    ),
                    SizedBox(height: 4.h),

                    // Weight
                    Container(
                      height: 7.h,
                      decoration: BoxDecoration(
                        color: gWhiteColor,
                        boxShadow: [
                          BoxShadow(
                            color: gGreyColor
                                .withAlpha(AlphaHelper.fromOpacity(0.5)),
                            offset: const Offset(2, 3),
                            blurRadius: 5,
                          ),
                        ],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: TextFormField(
                        controller: widget.weightController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                              RegExp(r'^[0-9]+\.?[0-9]*')),
                        ],
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter weight';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Enter valid number';
                          }
                          return null;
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
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        children: [
                          DialogTextField(
                            controller: widget.lengthController,
                            hintText: "Length",
                            unitText: "cm",
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter Length';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Invalid Length';
                              }
                              return null;
                            },
                          ),
                          SizedBox(width: 3.w),
                          DialogTextField(
                            controller: widget.breadthController,
                            hintText: "Breadth",
                            unitText: "cm",
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter Breadth';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Invalid Breadth';
                              }
                              return null;
                            },
                          ),
                          SizedBox(width: 3.w),
                          DialogTextField(
                            controller: widget.heightController,
                            hintText: "Height",
                            unitText: "cm",
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter Height';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Invalid Height';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 5.h),

                    // Submit
                    Center(
                      child: IntrinsicWidth(
                        child: ButtonWidget(
                            text: "Submit",
                            onPressed: widget.isPacking
                                ? (){}
                                : () {
                              if (_formKey.currentState!.validate()) {
                                widget.onSubmit();
                              } else {
                                GwcApi().showSnackBar(
                                  context,
                                  "Please Enter Valid Input",
                                  isError: true,
                                );
                              }
                            },
                            isLoading: widget.isPacking,
                          radius: 8,
                        ),
                      ),
                    ),
                    // Center(
                    //   child: widget.isPacking
                    //       ? const LoadingIndicator()
                    //       : GestureDetector(
                    //           onTap: widget.isPacking
                    //               ? null
                    //               : () {
                    //                   if (_formKey.currentState!.validate()) {
                    //                     widget.onSubmit();
                    //                   } else {
                    //                     GwcApi().showSnackBar(
                    //                       context,
                    //                       "Please Enter Valid Input",
                    //                       isError: true,
                    //                     );
                    //                   }
                    //                 },
                    //           child: Container(
                    //             padding: EdgeInsets.symmetric(
                    //                 vertical: 1.5.h, horizontal: 5.w),
                    //             decoration: BoxDecoration(
                    //               color: gSecondaryColor,
                    //               borderRadius: BorderRadius.circular(10),
                    //             ),
                    //             child: SelectableText(
                    //               'Submit',
                    //               style: LoginScreen().buttonText(gWhiteColor),
                    //             ),
                    //           ),
                    //         ),
                    // ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// class PackedDetailsDialog extends StatefulWidget {
//   final String userId;
//   final String pincode;
//   final String id;
//   final ShippingOrdersProvider provider;
//
//   const PackedDetailsDialog({
//     Key? key,
//     required this.userId,
//     required this.pincode,
//     required this.provider, required this.id,
//   }) : super(key: key);
//
//   @override
//   State<PackedDetailsDialog> createState() => _PackedDetailsDialogState();
// }
//
// class _PackedDetailsDialogState extends State<PackedDetailsDialog> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = widget.provider;
//
//     return Material(
//       color: gBlackColor.withOpacity(0.1),
//       child: Center(
//         child: Form(
//           key: _formKey,
//           child: Container(
//             margin: EdgeInsets.symmetric(horizontal: 8.w),
//             padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
//             decoration: BoxDecoration(
//               color: gWhiteColor,
//               borderRadius: BorderRadius.circular(30),
//               border: Border.all(color: lightTextColor, width: 1),
//             ),
//             child: SingleChildScrollView(
//               physics: const BouncingScrollPhysics(),
//               child: Padding(
//                 padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Header with Title and Close Button
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Expanded(
//                           child: Center(
//                             child: SelectableText(
//                               'Packed',
//                               style: TextStyle(
//                                 fontFamily: fontBold,
//                                 color: gBlackColor,
//                                 fontSize: fontSize15,
//                               ),
//                             ),
//                           ),
//                         ),
//                         InkWell(
//                           onTap: () => Navigator.pop(context),
//                           child: Container(
//                             padding: const EdgeInsets.all(1),
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(30),
//                               border: Border.all(color: gBlackColor, width: 1),
//                             ),
//                             child: Icon(
//                               Icons.clear,
//                               color: gBlackColor,
//                               size: 2.5.h,
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 5),
//                       ],
//                     ),
//                     const CommonDivider(horizontalMargin: 25),
//                     SizedBox(height: 4.h),
//                     SelectableText(
//                       "Enter the Total weight of Package",
//                       style: BottomSheetTextStyle().subHeadingText(),
//                     ),
//                     SizedBox(height: 4.h),
//                     // Weight Input Field
//                     Container(
//                       height: 7.h,
//                       decoration: BoxDecoration(
//                         color: gWhiteColor,
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.grey.withOpacity(0.5),
//                             offset: const Offset(2, 3),
//                             blurRadius: 5,
//                           ),
//                         ],
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                       child: TextFormField(
//                         controller: provider.weightController,
//                         textAlign: TextAlign.start,
//                         keyboardType: const TextInputType.numberWithOptions(
//                           decimal: true,
//                           signed: false,
//                         ),
//                         inputFormatters: [
//                           FilteringTextInputFormatter.allow(
//                               RegExp(r'^[0-9]+\.?[0-9]*')),
//                         ],
//                         validator: (value) {
//                           if (value == null || value.trim().isEmpty) {
//                             return 'Please enter weight';
//                           }
//                           if (double.tryParse(value) == null) {
//                             return 'Enter valid number';
//                           }
//                           return null;
//                         },
//                         decoration: InputDecoration(
//                           contentPadding: EdgeInsets.only(left: 2.w),
//                           border: InputBorder.none,
//                           hintText: "Enter weight in Kg",
//                           hintStyle: LoginScreen().hintTextField(),
//                         ),
//                         style: LoginScreen().mainTextField(),
//                       ),
//                     ),
//                     SizedBox(height: 6.h),
//                     // Dimension Fields (Length, Breadth, Height)
//                     SizedBox(
//                       height: 7.8.h,
//                       width: double.maxFinite,
//                       child: ListView(
//                         scrollDirection: Axis.horizontal,
//                         children: [
//                           DialogTextField(
//                             controller: provider.lengthController,
//                             hintText: "Length",
//                             unitText: "cm",
//                             validator: (value) {
//                               if (value == null || value.trim().isEmpty) return 'Enter Length';
//                               if (double.tryParse(value) == null) return 'Invalid Length';
//                               return null;
//                             },
//                           ),
//                           SizedBox(width: 3.w),
//                           DialogTextField(
//                             controller: provider.breadthController,
//                             hintText: "Breadth",
//                             unitText: "cm",
//                             validator: (value) {
//                               if (value == null || value.trim().isEmpty) return 'Enter Breadth';
//                               if (double.tryParse(value) == null) return 'Invalid Breadth';
//                               return null;
//                             },
//                           ),
//                           SizedBox(width: 3.w),
//                           DialogTextField(
//                             controller: provider.heightController,
//                             hintText: "Height",
//                             unitText: "cm",
//                             validator: (value) {
//                               if (value == null || value.trim().isEmpty) return 'Enter Height';
//                               if (double.tryParse(value) == null) return 'Invalid Height';
//                               return null;
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                     SizedBox(height: 5.h),
//                     Center(
//                       child: provider.isPacking
//                           ? const Center(child: CircularProgressIndicator())
//                           : GestureDetector(
//                         onTap: () {
//                           if (_formKey.currentState!.validate()) {
//                             widget.provider.packOrder(
//                               context: context,
//                               id: widget.id,
//                               status: "",
//                               reason: "",
//                               userId: widget.userId,
//                               pinCode: widget.pincode,
//                               weight: double.parse(
//                                   provider.weightController.text),
//                               length: provider.lengthController.text,
//                               breadth: provider.breadthController.text,
//                               height: provider.heightController.text,
//                               isDialog: true,
//                             );
//                           } else {
//                             GwcApi().showSnackBar(
//                               context,
//                               "Please Enter Your Answer",
//                               isError: true,
//                             );
//                           }
//                         },
//                         child: Container(
//                           padding: EdgeInsets.symmetric(
//                               vertical: 1.5.h, horizontal: 5.w),
//                           decoration: BoxDecoration(
//                             color: gSecondaryColor,
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: SelectableText(
//                             'Submit',
//                             style: LoginScreen().buttonText(gWhiteColor),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
