import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/shipping_member_storage.dart';
import 'package:provider/provider.dart';

import '../../../../../controller/providers/production_day_provider.dart';
import '../../../../../utils/constants.dart';
import '../../../../../utils/gwc_apis.dart';
import '../../../../../widgets/common_add_edit_new_screen_widget.dart';
import '../../../../../widgets/loading_indicator.dart';
import '../../../../../widgets/text_field_widgets/common_drop_down.dart';
import '../../../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../../../widgets/text_field_widgets/text_field_title.dart';
import '../../../../common_widget/button/button_widget.dart';
import '../../../../utils/opacity_to_alpha.dart';

enum DialogMode { create, edit }

class CreatePurchaseRequest extends StatefulWidget {
  final DialogMode? mode;
  const CreatePurchaseRequest({super.key, this.mode = DialogMode.create});

  @override
  State<CreatePurchaseRequest> createState() => _CreatePurchaseRequestState();
}

class _CreatePurchaseRequestState extends State<CreatePurchaseRequest> {
  final formKey = GlobalKey<FormState>();
  final priorities = ['Low', 'Medium', 'High'];
  final List<String> shippingOptions = ["Yes", "No"];
  String selectedShippingOption = "";
  final pref = GwcApi.preferences;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductionDayProvider>(context, listen: false)
          .fetchVendorList(context);
    });
  }

  bool get isAdmin => ShippingMemberStorage.isAdminUser;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductionDayProvider>();

    return CommonAddEditNewScreenWidget(
      title: "Create Purchase Request",
      isButtons: false,
      child: provider.isLoading(LoadingType.vendorList)
          ? Padding(
              padding: EdgeInsets.only(top: 35.h),
              child: const Center(child: LoadingIndicator()),
            )
          : Form(
              key: formKey,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// ---------------- VENDOR ----------------
                    LabelWidget(
                      text: "Vendor",
                      isRequired: true,
                      child: CommonDropdown(
                        label: 'Select Vendor',
                        isFullBorder: true,
                        fullWidth: 30.w,
                        value: provider.selectedVendorName,
                        priority: provider.vendorList
                            .map((e) => e.vendorName ?? '')
                            .toList(),
                        onChanged: (val) {
                          final v = provider.vendorList
                              .firstWhere((e) => e.vendorName == val);
                          provider.setSelectedVendor(v.id!, v.vendorName!);
                        },
                        validator: (v) => v == null ? "Vendor required" : null,
                      ),
                    ),

                    SizedBox(height: 2.h),

                    /// ---------------- ITEMS ----------------
                    LabelWidget(
                      text: "Add Raw Materials",
                      isRequired: true,
                      child: _itemsTable(provider),
                    ),

                    SizedBox(height: 2.h),

                    /// ---------------- PURPOSE ----------------
                    LabelWidget(
                      text: "Purpose / Notes",
                      isRequired: true,
                      child: CustomTextField(
                        controller: provider.purposeController,
                        borderType: TextFieldBorderType.full,
                        maxLength: 3,
                        onChanged: (val) {
                          if (!val.startsWith(provider.lockedPurposeText)) {
                            provider.purposeController.text =
                                "${provider.lockedPurposeText}\n\n";
                            provider.purposeController.selection =
                                TextSelection.collapsed(
                                    offset:
                                        provider.purposeController.text.length);
                          }
                        },
                      ),
                    ),

                    SizedBox(height: 2.h),

                    /// ---------------- META ----------------
                    Row(
                      children: [
                        _expandedField(
                          "Location",
                          provider.locationController,
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: LabelWidget(
                            text: "Priority",
                            isRequired: true,
                            child: CommonDropdown(
                              label: 'Select Priority',
                              value: provider.selectedPriority,
                              priority: priorities,
                              isFullBorder: true,
                              onChanged: (v) => provider.selectedPriority = v,
                            ),
                          ),
                        ),
                        SizedBox(width: 2.w),
                        _datePicker(
                          label: "Required By Date",
                          controller: provider.requiredByDateController,
                          value: provider.selectedDate,
                          onPick: provider.setRequiredByDate,
                        ),
                      ],
                    ),

                    SizedBox(height: 2.h),

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _datePicker(
                          label: "PO Expiry Date",
                          controller: provider.poExpiryDateController,
                          value: provider.poExpiryDate,
                          onPick: provider.setPoExpiryDate,
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: LabelWidget(
                            text: "Has Shipping Charge?",
                            isRequired: true,
                            child: Container(
                              height: 5.h, // reduced height
                              padding: EdgeInsets.symmetric(horizontal: 0.5.w),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                children: shippingOptions.map((option) {
                                  return Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Radio<String>(
                                        value: option,
                                        groupValue: selectedShippingOption,
                                        activeColor: gSecondaryColor,
                                        visualDensity: const VisualDensity(
                                          horizontal: -4,
                                          vertical: -4,
                                        ),
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        onChanged: (value) {
                                          setState(() {
                                            selectedShippingOption = value!;

                                            if (selectedShippingOption ==
                                                "No") {
                                              provider.shippingChargesController
                                                  .clear();
                                              provider
                                                  .updateShippingCharges("0");
                                            }
                                          });
                                        },
                                      ),
                                      Text(
                                        option,
                                        style: TextStyle(
                                          fontFamily: fontBook,
                                          fontSize: fontSize10,
                                        ),
                                      ),
                                      SizedBox(width: 1.w),
                                    ],
                                  );
                                }).toList(),
                              ),
                            ),
                          ),
                        ),
                        if (selectedShippingOption == "Yes") ...[
                          SizedBox(width: 2.w),
                          _expandedField(
                            "Shipping Charges",
                            provider.shippingChargesController,iRequired: false,
                            onChanged: provider.updateShippingCharges,
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 2.h),

                    Row(
                      children: [
                        _readOnlyAmount("Total", provider.subTotal),
                        SizedBox(width: 2.w),
                        _expandedField(
                            "Discount Amount", provider.discountController,
                            onChanged: provider.updateDiscount,
                            iRequired: false),
                        SizedBox(width: 2.w),
                        _readOnlyAmount("Grand Total", provider.grandTotal),
                      ],
                    ),
                    SizedBox(height: 2.h),

                    Align(
                      alignment: Alignment.centerRight,
                      child: ButtonWidget(
                        //FEM05260012
                        text: "Submit",
                        radius: 8,
                        isLoading:
                            provider.isLoading(LoadingType.submitPurchase),
                        onPressed: () {
                          debugPrint("Create Reauest");
                          if (formKey.currentState!.validate() &&
                              provider.validateItemRows(context)) {
                            provider.submitPurchaseRequest(context);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  // =========================================================
  // 🔹 ITEMS TABLE
  // =========================================================
  Widget _itemsTable(ProductionDayProvider provider) {
    return Table(
      border: TableBorder.all(
        color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.4)),
      ),
      columnWidths: isAdmin
          ? const {
              0: FlexColumnWidth(3),
              1: FlexColumnWidth(2),
              2: FlexColumnWidth(2),
            }
          : const {
              0: FlexColumnWidth(2.5),
              1: FlexColumnWidth(2),
              2: FlexColumnWidth(2),
              3: FlexColumnWidth(2),
              4: FlexColumnWidth(1.5),
              5: FlexColumnWidth(1.5),
              6: FlexColumnWidth(1.5),
              7: FlexColumnWidth(1),
            },
      children: [
        _headerRow(),
        for (int i = 0; i < provider.itemRows.length; i++)
          _itemRow(provider, i),
      ],
    );
  }

  TableRow _headerRow() {
    if (isAdmin) {
      return const TableRow(
        decoration: BoxDecoration(color: gBgColor),
        children: [
          _Header("Item"),
          _Header("Qty"),
          _Header("Unit"),
        ],
      );
    }

    return const TableRow(
      decoration: BoxDecoration(color: gBgColor),
      children: [
        _Header("Item"),
        _Header("Qty"),
        _Header("Unit"),
        _Header("Price"),
        _Header("Tax %"),
        _Header("Tax Amount"),
        _Header("Total Price"),
        _Header("Action"),
      ],
    );
  }

  TableRow _itemRow(ProductionDayProvider p, int i) {
    final row = p.itemRows[i];

    if (isAdmin) {
      return TableRow(children: [
        _cell(
          _Header(
            row.selectedItem ?? '',
            font: fontBook,
            size: 12,
          ),
        ),
        _cell(
          CustomTextField(
            controller: row.quantityController,
            keyboardType: TextInputType.number,
            borderType: TextFieldBorderType.full,
            onChanged: (val) => p.updateQuantity(i, val),
          ),
        ),
        _cell(
          CustomTextField(
            controller: row.unitController,
            readOnly: true,
            borderType: TextFieldBorderType.full,
            fillColor: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.3)),
          ),
        ),
      ]);
    }

    return TableRow(children: [
      _cell(
        _Header(
          row.selectedItem ?? '',
          font: fontBook,
          size: 12,
        ),
      ),
      _cell(
        CustomTextField(
          controller: row.quantityController,
          keyboardType: TextInputType.number,
          borderType: TextFieldBorderType.full,
          onChanged: (val) => p.updateQuantity(i, val),
        ),
      ),
      _cell(
        CustomTextField(
          controller: row.unitController,
          readOnly: true,
          borderType: TextFieldBorderType.full,
          fillColor: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.3)),
        ),
      ),
      _cell(
        CustomTextField(
          controller: row.priceController,
          readOnly: row.isVendorPrice,
          borderType: TextFieldBorderType.full,
          fillColor: row.isVendorPrice
              ? gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.3))
              : null,
          onChanged: (val) => p.updatePrice(i, val),
        ),
      ),
      _cell(
        _Header(
          row.taxPercent.toString(),
          font: fontBook,
          size: 12,
          clr: dashboardTextColor,
        ),
      ),
      _cell(
        _Header(
          row.taxAmount.toStringAsFixed(2),
          font: fontBook,
          size: 12,
          clr: dashboardTextColor,
        ),
      ),
      _cell(
        _Header(
          row.totalPrice.toStringAsFixed(2),
          font: fontMedium,
          size: 12,
          clr: gPrimaryColor,
        ),
      ),
      _cell(
        IconButton(
          icon: Icon(Icons.delete, color: gSecondaryColor, size: 2.5.h),
          onPressed: () {
            p.itemRows.removeAt(i);
            p.calculateSubTotal();
          },
        ),
      ),
    ]);
  }

  // =========================================================
  // 🔹 HELPERS
  // =========================================================
  static TableCell _cell(Widget child) => TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Padding(padding: const EdgeInsets.all(8), child: child));

  Widget _expandedField(String label, TextEditingController c,
      {Function(String)? onChanged, bool iRequired = true}) {
    return Expanded(
      child: LabelWidget(
        text: label,
        isRequired: iRequired,
        child: CustomTextField(
          controller: c,
          borderType: TextFieldBorderType.full,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _readOnlyAmount(String label, double value) {
    return Expanded(
      child: LabelWidget(
        text: label,
        child: CustomTextField(
            controller: TextEditingController(text: value.toStringAsFixed(2)),
            readOnly: true,
            borderType: TextFieldBorderType.full,
            fillColor: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.3))),
      ),
    );
  }

  Widget _datePicker({
    required String label,
    required TextEditingController controller,
    required DateTime? value,
    required Function(DateTime) onPick,
  }) {
    return Expanded(
      child: LabelWidget(
        text: label,
        isRequired: true,
        child: CustomTextField(
          controller: controller, // ✅ DO NOT CREATE NEW
          readOnly: true,
          borderType: TextFieldBorderType.full,
          hintText: 'dd/mm/yyyy',
          suffixIcon: Icons.calendar_today,
          validator: (val) {
            if (val == null || val.isEmpty) {
              return 'Please select $label';
            }
            return null;
          },
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              firstDate: DateTime.now(),
              lastDate: DateTime(2100),
              initialDate: value ?? DateTime.now(),
            );
            if (d != null) {
              onPick(d);
            }
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  final String? font;
  final double? size;
  final Color? clr;

  const _Header(
    this.text, {
    this.font,
    this.size,
    this.clr,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 1.h, left: 1.w),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: font ?? fontMedium,
          fontSize: (size ?? fontSize12),
          color: clr ?? gBlackColor,
        ),
      ),
    );
  }
}
