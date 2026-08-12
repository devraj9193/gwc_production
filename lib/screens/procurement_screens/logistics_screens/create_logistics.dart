import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/gwc_apis.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/po_item_tracking_model/purchase_order_model.dart';
import '../../../controller/providers/procurement_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/common_add_edit_new_screen_widget.dart';
import '../../../widgets/iamge_picker_widget/common_file_picker.dart';
import '../../../widgets/loading_indicator.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../widgets/text_field_widgets/text_field_title.dart';

enum DialogMode { create, edit }

class CreateLogistics extends StatefulWidget {
  final DialogMode? mode;
  final int tapIndex;

  const CreateLogistics(
      {super.key, this.mode = DialogMode.create, required this.tapIndex});

  @override
  State<CreateLogistics> createState() => _CreateLogisticsState();
}

class _CreateLogisticsState extends State<CreateLogistics> {
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<ProcurementProvider>(context, listen: false);

      await Future.wait([
        provider.fetchPartner(context),
        provider.fetchPurchaseOrder(context, status: 'payment_done'),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Selector<ProcurementProvider, bool>(
        selector: (_, provider) =>
            provider.isLoading(LoadingType.createLogistics),
        builder: (context, isLoading, _) {
          final provider = context.watch<ProcurementProvider>();
          return CommonAddEditNewScreenWidget(
            title: widget.mode == DialogMode.create
                ? "Create Dispatch"
                : "Edit Dispatch",
            primaryButtonText:
                widget.mode == DialogMode.create ? 'Create' : 'Update',
            isButtons: true,
            isLoading: isLoading,
            onPrimaryPressed: isLoading
                ? null
                : () async {
                    final isValid = formKey.currentState!.validate();

                    if (provider.invoiceFile == null) {
                      GwcApi().showSnackBar(
                          context, "Please upload Invoice PDF",
                          isError: true);
                      return;
                    }

                    if (provider.deliveryFile == null) {
                      GwcApi().showSnackBar(
                          context, "Please upload Delivery Challan PDF",
                          isError: true);
                      return;
                    }

                    if (!isValid) return;

                    await provider.createDispatchAndLogistics(context: context);
                  },
            child: provider.isLoading(LoadingType.purchaseOrder)
                ? Padding(
                    padding: EdgeInsets.symmetric(vertical: 30.h),
                    child: LoadingIndicator())
                : Form(
                    key: formKey,
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 2.h, horizontal: 1.5.w),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LabelWidget(
                              text: 'Select Purchase Order',
                              isRequired: true,
                              child: CommonDropdown(
                                label: "Select Purchase Order",
                                isFullBorder: true,
                                fullWidth: 30.w,enableSearch: true,
                                showCheckIcon: false,

                                value: provider.selectedPONumber != null
                                    ? "${provider.selectedPONumber}||${provider.selectedPONumber} - ${provider.purchaseOrder.firstWhere(
                                      (e) => e.pONo == provider.selectedPONumber,
                                  orElse: () => PurchaseOrders(),
                                ).vendor?.vendorName ?? ''}"
                                    : null,

                                onChanged: (val) {
                                  provider.selectPO(val);
                                },

                                priority: provider.purchaseOrder
                                    .map((e) => "${e.pONo}||${e.pONo} - ${e.vendor?.vendorName ?? ''}")
                                    .toSet()
                                    .toList(),

                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Please Select a PO Number';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            SizedBox(height: 2.h),

                            /// ---------- SHOW FORM ONLY AFTER PO SELECT ----------
                            if (provider.selectedPONumber != null)
                              _purchaseForm(provider),
                          ],
                        ),
                      ),
                    ),
                  ),
          );
        });
  }

  Widget _purchaseForm(ProcurementProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelWidget(
          text: "Added Items",
          isRequired: true,
          child: _itemsTable(provider),
        ),
        SizedBox(height: 2.h),
        Row(
          children: [
            Expanded(
              child: LabelWidget(
                text: "Dispatch Date",
                isRequired: true,
                child: CustomTextField(
                  borderType: TextFieldBorderType.full,
                  controller: TextEditingController(
                    text: provider.selectedDispatchDate != null
                        ? DateFormat('dd/MM/yyyy')
                            .format(provider.selectedDispatchDate!)
                        : '',
                  ),
                  hintText: 'dd/mm/yyyy',
                  readOnly: true,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please select a dispatch date';
                    }
                    return null;
                  },
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate:
                          provider.selectedDispatchDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        provider.selectedDispatchDate = picked;
                      });
                    }
                  },
                  suffixIcon: Icons.calendar_today,
                ),
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: LabelWidget(
                text: "ETD Date",
                isRequired: true,
                child: CustomTextField(
                  controller: TextEditingController(
                    text: provider.selectedETDDate != null
                        ? DateFormat('dd/MM/yyyy')
                        .format(provider.selectedETDDate!)
                        : '',
                  ),
                  hintText: 'dd/mm/yyyy',
                  borderType: TextFieldBorderType.full,
                  readOnly: true,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please select a etd date';
                    }
                    return null;
                  },
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: provider.selectedETDDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        provider.selectedETDDate = picked;
                      });
                    }
                  },
                  suffixIcon: Icons.calendar_today,
                ),
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: LabelWidget(
                text: "Dispatch Type",
                isRequired: true,
                child: CommonDropdown(
                  label: 'Select Dispatch Type',
                  fullWidth: double.maxFinite,
                  showCheckIcon: false,
                  isFullBorder: true,
                  value: provider.selectedDispatchType,
                  priority: ["Partial", "Full"],
                  onChanged: (val) {
                    setState(() {
                      provider.selectedDispatchType = val;
                    });
                  },
                  validator: (val) {
                    if (val == null) {
                      return 'Please Select Dispatch Type';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        Row(
          children: [
            Expanded(
              child: LabelWidget(
                text: "Logistic Partner",
                isRequired: true,
                child: CommonDropdown(
                  label: 'Select Logistic Partner',
                  fullWidth: double.maxFinite,
                  showCheckIcon: false,
                  isFullBorder: true,

                  /// ⭐ UNIQUE INTERNAL VALUE
                  value: provider.selectedLogisticsPartner,

                  /// ⭐ BUILD UNIQUE LIST (ID + NAME)
                  priority: [
                    ...provider.courierPartners.map(
                          (e) => "${e.id}||${e.courierPartnerName ?? ""}",
                    ),
                    "other||Other",
                  ],

                  onChanged: (val) {
                    setState(() {
                      provider.selectedLogisticsPartner = val;
                    });
                  },

                  validator: (val) {
                    if (val == null) {
                      return 'Please Select a logistic partner';
                    }
                    return null;
                  },
                ),
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: LabelWidget(
                text: "Vehicle Number",
                isRequired: true,
                child: CustomTextField(
                  hintText: "vehicle number",
                  controller: provider.vehicleNumberController,
                  borderType: TextFieldBorderType.full,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please Enter a Vehicle Number';
                    }
                    return null;
                  },
                ),
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: LabelWidget(
                text: "Tracking ID / AWB Number",
                isRequired: true,
                child: CustomTextField(
                  hintText: "tracking Id / awb number",
                  controller: provider.trackingIdController,
                  borderType: TextFieldBorderType.full,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please Enter a Tracking ID / AWB Number';
                    }
                    return null;
                  },
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        SizedBox(height: 2.h),
        Row(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: LabelWidget(
                text: "Invoice Upload (PDF)",
                isRequired: true,
                child: CommonFilePicker(
                  fileType: 'pdf',
                  onFilesSelected: (files) {
                    provider.invoiceFile = files.first;
                  },
                ),
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: LabelWidget(
                text: "Delivery Challan (PDF)",
                isRequired: true,
                child: CommonFilePicker(
                  fileType: 'pdf',
                  onFilesSelected: (files) {
                    provider.deliveryFile = files.first;
                  },
                ),
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabelWidget(
                    text: "Certificate of Analysis",
                    isRequired: true,
                    child: CommonFilePicker(
                      fileType: 'image',
                      onFilesSelected: (files) {
                        provider.certificateFile = files.first;
                      },
                    ),
                  ),
                  SizedBox(height: 0.3.h),
                  Text(
                    "Mandatory for some categories",
                    style: TextStyle(
                      fontFamily: fontBook,
                      color: gBlackColor,
                      fontSize: fontSize10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _itemsTable(ProcurementProvider provider) {
    if (provider.selectedDlPoItems.isEmpty) {
      return const Text("No items found");
    }

    return Table(
      border: TableBorder.all(
        color: gGreyColor.withAlpha(
          AlphaHelper.fromOpacity(0.4),
        ),
      ),
      columnWidths: const {
        0: FlexColumnWidth(3),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(3),
        3: FlexColumnWidth(2),
      },
      children: [
        const TableRow(
          decoration: BoxDecoration(color: gBgColor),
          children: [
            _Header("Item"),
            _Header("Order Qty"),
            _Header("Receiving Qty"),
            _Header("Unit"),
          ],
        ),
        ...provider.selectedDlPoItems.map((item) {
          return TableRow(
            children: [
              _cell(_Header(item.name, font: fontBook, size: 12)),
              _cell(
                  _Header(item.quantity.toString(), font: fontBook, size: 12)),

              /// 🔥 RECEIVED QTY FIELD
              _cell(
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: CustomTextField(
                    hintText: "Enter Received Qty",
                    controller:
                    provider.dispatchReceivedQtyControllers[item.rawMaterialId] ??
                        TextEditingController(),
                    keyboardType: TextInputType.number,
                    borderType: TextFieldBorderType.full,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Please enter received qty';
                      }

                      final entered = int.tryParse(val);

                      if (entered == null) {
                        return 'Enter valid number';
                      }

                      if (entered <= 0) {
                        return 'Must be greater than 0';
                      }

                      if (entered > int.parse(item.quantity)) {
                        return 'Cannot exceed order qty';
                      }

                      return null;
                    },
                  ),
                ),
              ),

              _cell(_Header(item.unit, font: fontBook, size: 12)),
            ],
          );
        }),
      ],
    );
  }

  static TableCell _cell(Widget child) => TableCell(
      verticalAlignment: TableCellVerticalAlignment.middle,
      child: Padding(padding: const EdgeInsets.all(8), child: child));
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
      padding: EdgeInsets.only(top: 2.h, bottom: 1.5.h, left: 1.w),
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
