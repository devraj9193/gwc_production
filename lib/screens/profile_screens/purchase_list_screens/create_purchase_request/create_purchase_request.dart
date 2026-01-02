import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/profile_screens/purchase_list_screens/create_purchase_request/widgets/common_drop_down.dart';
import 'package:gwc_shipping_web/screens/profile_screens/purchase_list_screens/create_purchase_request/widgets/custom_date_text_field.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../common_widget/button/button_widget.dart';
import '../../../../controller/providers/purchase_request_provider.dart';
import '../../../../controller/model/create_purchase_model/get_vendor_list_model.dart';
import '../../../../utils/constants.dart';
import '../../../../widgets/widgets.dart';

class CreatePurchaseRequest extends StatefulWidget {
  const CreatePurchaseRequest({
    Key? key,
  }) : super(key: key);

  @override
  State<CreatePurchaseRequest> createState() => _CreatePurchaseRequestState();
}

class _CreatePurchaseRequestState extends State<CreatePurchaseRequest> {
  // TextEditingController purposeController = TextEditingController();
  // TextEditingController locationController =
  //     TextEditingController(text: "Fembuddy Pvt ltd, Bangalore");
  //
  // List<ItemRow> items = [ItemRow()];
  //
  // DateTime? selectedDate;
  // String selectedVendor = "";
  // int? selectedVendorId;
  // String? selectedPriority;
  //

  // Future<void> pickDate(BuildContext context) async {
  //   final DateTime? picked = await showDatePicker(
  //     context: context,
  //     initialDate: selectedDate ?? DateTime.now(),
  //     firstDate: DateTime.now(),
  //     lastDate: DateTime(2100),
  //   );
  //   if (picked != null) {
  //     setState(() {
  //       selectedDate = picked;
  //     });
  //   }
  // }

  // DateTime? poExpiryDate;
  // final TextEditingController discountController =
  //     TextEditingController(text: '0');
  // double total = 0.0; // Assume total is calculated from somewhere else
  // double discount = 0.0;
  //
  // double get grandTotal => total - discount;

  // Future<void> pickExpiryDate(BuildContext context) async {
  //   final DateTime? picked = await showDatePicker(
  //     context: context,
  //     initialDate: poExpiryDate ?? DateTime.now(),
  //     firstDate: DateTime.now(),
  //     lastDate: DateTime(2100),
  //   );
  //   if (picked != null) {
  //     setState(() {
  //       poExpiryDate = picked;
  //     });
  //   }
  // }

  // List<VendorList>? vendors;
  // bool isLoading = false;
  //
  // fetchVendorList() async {
  //   setState(() {
  //     isLoading = true;
  //   });
  //   final result = await repository.getVendorListRepo();
  //   print("result: $result");
  //
  //   if (result.runtimeType == GetVendorListModel) {
  //     print("Ticket List");
  //     GetVendorListModel model = result as GetVendorListModel;
  //
  //     vendors = model.data;
  //
  //     // rawMaterialList?.forEach((categoryName, materialsList) {
  //     //   for (var material in materialsList) {
  //     //     print("Material Name: ${material.rawMaterialName}");
  //     //   }
  //     // });
  //   } else {
  //     ErrorModel model = result as ErrorModel;
  //     print("error: ${model.message}");
  //     setState(() {
  //       isLoading = false;
  //     });
  //   }
  //   setState(() {
  //     isLoading = false;
  //   });
  //   print(result);
  // }
  //
  // Map<String, List<VendorRawMaterial>>? rawMaterialList;
  //
  // fetchRawMaterials(int id) async {
  //   // setState(() {
  //   //   isLoading = true;
  //   // });
  //   final result = await repository.getVendorRawMaterialListRepo(id);
  //   print("result: $result");
  //
  //   if (result.runtimeType == GetVendorRawMaterialListModel) {
  //     print("Raw Material List");
  //     GetVendorRawMaterialListModel model =
  //         result as GetVendorRawMaterialListModel;
  //
  //     rawMaterialList = model.data;
  //
  //     rawMaterialList?.forEach((categoryName, materialsList) {
  //       for (var material in materialsList) {
  //         print("Material Name: ${material.rawMaterialName}");
  //       }
  //     });
  //   } else {
  //     ErrorModel model = result as ErrorModel;
  //     print("error: ${model.message}");
  //     // setState(() {
  //     //   isLoading = false;
  //     // });
  //   }
  //   // setState(() {
  //   //   isLoading = false;
  //   // });
  //   print(result);
  // }
  final formKey = GlobalKey<FormState>();

  final List<String> priorities = ['Low', 'Medium', 'High'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PurchaseRequestProvider>(context, listen: false)
          .fetchVendorList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<PurchaseRequestProvider>(context);
    return Scaffold(
      backgroundColor: gBgColor,
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 1.5.w),
            child: buildAppBar(
              () {
                Navigator.pop(context);
              },
              customAction: true,
            ),
          ),
          SizedBox(height: 0.h),
          Expanded(
            child: SingleChildScrollView(
              child: (provider.isLoading)
                  ? Padding(
                      padding: EdgeInsets.symmetric(vertical: 35.h),
                      child: buildCircularIndicator())
                  : Container(
                      margin: const EdgeInsets.all(20.0),
                      decoration: BoxDecoration(
                        color: gWhiteColor,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: gGreyColor.withOpacity(0.5),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(2, 3),
                          ),
                        ],
                      ),
                      child: Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(top: 2.5.h, left: 1.w),
                              child: Text(
                                "Create Purchase Request",
                                style: TextStyle(
                                  color: gBlackColor,
                                  fontFamily: fontMedium,
                                  fontSize: fontSize15,
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(vertical: 1.h),
                              child: const Divider(),
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                  left: 1.5.w, right: 1.5.w, bottom: 2.5.h),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      buildLabel("Vendor", isRequired: true),
                                      SizedBox(
                                        width: 50.w,
                                        child: CommonDropdown(
                                          label: 'Select Vendor',
                                          value: provider
                                              .selectedVendorName, // ✅ show vendor name
                                          items: provider.vendors,
                                          isVendor:
                                              true, // ✅ if needed by your dropdown to show names
                                          validator: (val) {
                                            if (val == null ||
                                                val.trim().isEmpty) {
                                              return 'Please Select a Vendor';
                                            }
                                            return null;
                                          },
                                          onChanged: (val) {
                                            final selectedVendor =
                                                provider.vendors?.firstWhere(
                                              (v) => v.vendorName == val,
                                              orElse: () => VendorList(
                                                  id: 0, vendorName: ''),
                                            );

                                            provider.setSelectedVendor(
                                                selectedVendor!.id!,
                                                selectedVendor.vendorName!);

                                            if (selectedVendor.id != 0) {
                                              provider.fetchRawMaterials(
                                                  selectedVendor.id!);
                                            }
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 2.h),
                                  buildLabel("Add Raw Materials",
                                      isRequired: true),
                                  tableWidget(provider),
                                  SizedBox(height: 2.h),
                                  buildLabel("Purpose/Notes", isRequired: true),
                                  CustomTextField(
                                    maxLength: 3,
                                    controller: provider.purposeController,
                                    borderType: TextFieldBorderType.full,
                                    keyboardType: TextInputType.text,
                                    textInputAction: TextInputAction.next,
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return 'Purpose/Notes is required';
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 2.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            buildLabel("Location",
                                                isRequired: true),
                                            CustomTextField(
                                              controller:
                                                  provider.locationController,
                                              validator: (val) {
                                                if (val == null ||
                                                    val.trim().isEmpty) {
                                                  return 'Location is required';
                                                }
                                                return null;
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 2.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            buildLabel("Priority",
                                                isRequired: true),
                                            CommonDropdown(
                                              label: 'Select Priority',
                                              value: provider.selectedPriority,
                                              priority: priorities,
                                              onChanged: (val) => setState(() =>
                                                  provider.selectedPriority =
                                                      val),
                                              validator: (val) {
                                                if (val == null ||
                                                    val.trim().isEmpty) {
                                                  return 'Please Select a priority';
                                                }
                                                return null;
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 2.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            buildLabel("Required By Date",
                                                isRequired: true),
                                            CustomTextField(
                                              controller: TextEditingController(
                                                text: provider.selectedDate !=
                                                        null
                                                    ? DateFormat('dd/MM/yyyy')
                                                        .format(provider
                                                            .selectedDate!)
                                                    : '',
                                              ),
                                              hintText: 'dd/mm/yyyy',
                                              validator: (val) {
                                                if (val == null ||
                                                    val.trim().isEmpty) {
                                                  return 'Please Select a Required By Date';
                                                }
                                                return null;
                                              },
                                              onTap: () async {
                                                final DateTime? picked =
                                                    await showDatePicker(
                                                  context: context,
                                                  initialDate:
                                                      provider.selectedDate ??
                                                          DateTime.now(),
                                                  firstDate: DateTime.now(),
                                                  lastDate: DateTime(2100),
                                                );
                                                if (picked != null) {
                                                  setState(() {
                                                    provider.selectedDate =
                                                        picked;
                                                  });
                                                }
                                              },
                                              suffixIcon: Icons.calendar_today,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 2.h),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            buildLabel("PO Expiry Date",
                                                isRequired: true),
                                            CustomTextField(
                                              controller: TextEditingController(
                                                text: provider.poExpiryDate !=
                                                        null
                                                    ? DateFormat('dd/MM/yyyy')
                                                        .format(provider
                                                            .poExpiryDate!)
                                                    : '',
                                              ),
                                              hintText: 'dd/mm/yyyy',
                                              validator: (val) {
                                                if (val == null ||
                                                    val.trim().isEmpty) {
                                                  return 'Please Select a PO Expiry Date';
                                                }
                                                return null;
                                              },
                                              onTap: () async {
                                                final DateTime? picked =
                                                    await showDatePicker(
                                                  context: context,
                                                  initialDate:
                                                      provider.poExpiryDate ??
                                                          DateTime.now(),
                                                  firstDate: DateTime.now(),
                                                  lastDate: DateTime(2100),
                                                );
                                                if (picked != null) {
                                                  setState(() {
                                                    provider.poExpiryDate =
                                                        picked;
                                                  });
                                                }
                                              },
                                              suffixIcon: Icons.calendar_today,
                                              borderType:
                                                  TextFieldBorderType.full,
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 2.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            buildLabel("Total"),
                                            CustomTextField(
                                              controller: TextEditingController(
                                                  text: provider.total
                                                      .toStringAsFixed(2)),
                                              readOnly: true,
                                              borderType:
                                                  TextFieldBorderType.full,
                                              fillColor:
                                                  gGreyColor.withOpacity(0.3),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 2.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            buildLabel("Discount Amount"),
                                            CustomTextField(
                                              controller:
                                                  provider.discountController,
                                              borderType:
                                                  TextFieldBorderType.full,
                                              onChanged: (val) {
                                                provider.updateDiscount(val);
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 2.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            buildLabel("Grand Total"),
                                            CustomTextField(
                                              controller: TextEditingController(
                                                  text: provider.grandTotal
                                                      .toStringAsFixed(2)),
                                              readOnly: true,
                                              borderType:
                                                  TextFieldBorderType.full,
                                              fillColor:
                                                  gGreyColor.withOpacity(0.3),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 2.h),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: ButtonWidget(
                                      onPressed: provider.submitProgress
                                          ? () {}
                                          : () {
                                              if (formKey.currentState!
                                                      .validate() &&
                                                  provider.validateItemRows(
                                                      context)) {
                                                provider.submitPurchaseRequest(
                                                    context);
                                              }
                                            },
                                      text: 'Submit',
                                      isLoading: provider.submitProgress,
                                      radius: 8,
                                      // buttonWidth: MediaQuery.of(context)
                                      //             .size
                                      //             .shortestSide <
                                      //         600
                                      //     ? 15.w
                                      //     : 7.w,
                                      color: gPrimaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget tableWidget(PurchaseRequestProvider provider) {
    final itemRows = provider.itemRows;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 0.5.h),
      child: Table(
        border: TableBorder.all(color: Colors.grey.withOpacity(0.4)),
        columnWidths: const {
          0: FlexColumnWidth(3),
          1: FlexColumnWidth(3),
          2: FlexColumnWidth(3),
          3: FlexColumnWidth(1.5),
        },
        children: [
          TableRow(
            decoration: const BoxDecoration(color: Color(0xff17A2B8)),
            children: [
              buildLabel("Item",
                  isRequired: true, clr: gWhiteColor, wid: 1.w, height: 2.h),
              buildLabel("Quantity",
                  isRequired: true, clr: gWhiteColor, wid: 1.w, height: 2.h),
              buildLabel("Unit",
                  isRequired: true, clr: gWhiteColor, wid: 1.w, height: 2.h),
              buildLabel("Action",
                  isRequired: true, clr: gWhiteColor, wid: 1.w, height: 2.h),
            ],
          ),
          for (int i = 0; i < itemRows.length; i++)
            TableRow(
              children: [
                // Item Selector
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () async {
                          provider.onItemTap(context, i);
                        },
                        child: Container(
                          height: 5.h,
                          padding: EdgeInsets.symmetric(
                              horizontal: 1.w, vertical: 0),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: itemRows[i].itemError != null
                                  ? Colors.red
                                  : Colors.grey,
                            ),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  itemRows[i].selectedItem ?? 'Select Item',
                                  style: TextStyle(
                                    color: itemRows[i].selectedItem != null
                                        ? Colors.black
                                        : Colors.grey,
                                  ),
                                ),
                              ),
                              const Icon(Icons.arrow_drop_down),
                            ],
                          ),
                        ),
                      ),
                      if (itemRows[i].itemError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            itemRows[i].itemError!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Quantity Input
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomTextField(
                        controller: TextEditingController(
                            text: itemRows[i].quantity?.toString() ?? ''),
                        hintText: 'Enter Quantity',
                        onChanged: (val) {
                          provider.updateQuantity(i, int.tryParse(val) ?? 0);
                        },
                        borderType: TextFieldBorderType.full,
                      ),
                      if (itemRows[i].quantityError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            itemRows[i].quantityError!,
                            style: const TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

                // Unit (read-only)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                  child: CustomTextField(
                    readOnly: true,
                    controller: TextEditingController(text: itemRows[i].unit ?? ''),
                    hintText: 'Unit',
                    fillColor: gGreyColor.withOpacity(0.3),
                    borderType: TextFieldBorderType.full,
                  ),
                ),

                // Add/Remove Row
                Align(
                  alignment: Alignment.topLeft,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
                    child: GestureDetector(
                      onTap: () {
                        provider.addOrRemoveRow(i);
                      },
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: i == itemRows.length - 1 ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Icon(
                          i == itemRows.length - 1 ? Icons.add : Icons.remove,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget buildLabel(String text,
      {bool isRequired = false,
      Color clr = gBlackColor,
      double wid = 0,
      double height = 10}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: height, horizontal: wid),
      child: RichText(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: clr,
            fontFamily: fontMedium,
            fontSize: fontSize13,
          ),
          children: isRequired
              ? [
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: gSecondaryColor),
                  )
                ]
              : [],
        ),
      ),
    );
  }

  // Widget tableWidget() {
  //   final itemRows = provider.itemRows;
  //   return Padding(
  //     padding: EdgeInsets.symmetric(vertical: 0.5.h),
  //     child: Table(
  //       border: TableBorder.all(color: Colors.grey.withOpacity(0.4)),
  //       columnWidths: const {
  //         0: FlexColumnWidth(3),
  //         1: FlexColumnWidth(3),
  //         2: FlexColumnWidth(3),
  //         3: FlexColumnWidth(1.5),
  //       },
  //       children: [
  //         TableRow(
  //           decoration: const BoxDecoration(color: Color(0xff17A2B8)),
  //           children: [
  //             buildLabel("Item", isRequired: true, clr: gWhiteColor, wid: 1.w, height: 2.h),
  //             buildLabel("Quantity", isRequired: true, clr: gWhiteColor, wid: 1.w, height: 2.h),
  //             buildLabel("Unit", isRequired: true, clr: gWhiteColor, wid: 1.w, height: 2.h),
  //             buildLabel("Action", isRequired: true, clr: gWhiteColor, wid: 1.w, height: 2.h),
  //           ],
  //         ),
  //         for (int i = 0; i < itemRows.length; i++)
  //           TableRow(
  //             children: [
  //               Padding(
  //                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
  //                 child: GestureDetector(
  //                   onTap: () async {
  //                     provider.onItemTap(context, i); // ✅ use provider
  //                   },
  //                   child: Container(
  //                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
  //                     decoration: BoxDecoration(
  //                       border: Border.all(color: Colors.grey),
  //                       borderRadius: BorderRadius.circular(5),
  //                     ),
  //                     child: Row(
  //                       children: [
  //                         Expanded(
  //                           child: Text(
  //                             itemRows[i].selectedItem ?? 'Select Item',
  //                             style: TextStyle(
  //                               color: itemRows[i].selectedItem != null ? Colors.black : Colors.grey,
  //                             ),
  //                           ),
  //                         ),
  //                         const Icon(Icons.arrow_drop_down),
  //                       ],
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //               Padding(
  //                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
  //                 child: CustomTextField(
  //                   controller: TextEditingController(text: itemRows[i].quantity)
  //                     ..selection = TextSelection.collapsed(offset: itemRows[i].quantity!.length),
  //                   hintText: 'Enter Quantity',
  //                   onChanged: (val) {
  //                     provider.updateQuantity(i, val); // ✅ provider
  //                   },
  //                   borderType: TextFieldBorderType.full,
  //                 ),
  //               ),
  //               Padding(
  //                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
  //                 child: CustomTextField(
  //                   readOnly: true,
  //                   controller: TextEditingController(text: itemRows[i].unit),
  //                   hintText: 'Unit',
  //                   fillColor: gGreyColor.withOpacity(0.3),
  //                   onChanged: (val) {
  //                     provider.updateUnit(i, val); // ✅ optional, if needed
  //                   },
  //                   borderType: TextFieldBorderType.full,
  //                 ),
  //               ),
  //               Align(
  //                 alignment: Alignment.topLeft,
  //                 child: Padding(
  //                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
  //                   child: GestureDetector(
  //                     onTap: () {
  //                       provider.addOrRemoveRow(i); // ✅ use provider
  //                     },
  //                     child: Container(
  //                       padding: const EdgeInsets.all(5),
  //                       decoration: BoxDecoration(
  //                         color: i == itemRows.length - 1 ? Colors.green : Colors.red,
  //                         borderRadius: BorderRadius.circular(5),
  //                       ),
  //                       child: Icon(
  //                         i == itemRows.length - 1 ? Icons.add : Icons.remove,
  //                         color: Colors.white,
  //                       ),
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //       ],
  //     ),
  //   );
  // }

  // bool submitProgress = false;

  // submit() async {
  //   setState(() {
  //     submitProgress = true;
  //   });
  //   print("---------Send Status---------");
  //
  //   final List<Map<String, dynamic>> payload =
  //   items.map((e) => e.toSubmitJson()).toList();
  //
  //   print("Selected Materials : $payload");
  //
  //   Map<String, dynamic> bodyParam = {
  //     "vendor_id": selectedVendorId,
  //     "raw_materials": payload,
  //     "discount_amount": discount,
  //     "po_expiry_date": poExpiryDate,
  //     "total": total,
  //     "grand_total": grandTotal,
  //     "purpose_notes": purposeController.text,
  //     "required_by_date": selectedDate,
  //     "priority": selectedPriority,
  //     "location": locationController.text,
  //   };
  //
  //   print("Send Data : $bodyParam");
  //
  //   final result = await repository.submitPORepo(bodyParam);
  //
  //   if (result.runtimeType == SendShippingStatusModel) {
  //     SendShippingStatusModel model = result as SendShippingStatusModel;
  //     setState(() {
  //       submitProgress = false;
  //     });
  //     GwcApi().showSnackBar(context, model.data ?? '', isError: false);
  //     context.go('/dash?index=2&tapIndex=1');
  //   } else {
  //     setState(() {
  //       submitProgress = false;
  //     });
  //     ErrorModel response = result as ErrorModel;
  //     GwcApi().showSnackBar(context, response.message!, isError: true);
  //   }
  // }

  // final CreatePurchaseRepo repository = CreatePurchaseRepo(
  //   apiClient: ApiClient(
  //     httpClient: http.Client(),
  //   ),
  // );
}
