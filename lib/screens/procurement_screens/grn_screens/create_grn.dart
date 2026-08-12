import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/gwc_apis.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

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

class CreateGrn extends StatefulWidget {
  final DialogMode? mode;

  const CreateGrn({super.key, this.mode = DialogMode.create});

  @override
  State<CreateGrn> createState() => _CreateGrnState();
}

class _CreateGrnState extends State<CreateGrn> {
  final formKey = GlobalKey<FormState>();

  DateTime? fromDate;
  DateTime? toDate;

  @override
  void initState() {
    super.initState();

    final today = DateTime.now();
    fromDate = DateTime(today.year - 1, today.month, today.day);
    toDate = DateTime(today.year, today.month, today.day);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<ProcurementProvider>(context, listen: false);

      await provider.fetchDlList(
        context,
        fromDate: fromDate!,
        toDate: toDate!,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Selector<ProcurementProvider, bool>(
        selector: (_, provider) => provider.isLoading(LoadingType.createGrn),
        builder: (context, isLoading, _) {
          final provider = context.watch<ProcurementProvider>();
          return CommonAddEditNewScreenWidget(
            title: widget.mode == DialogMode.create ? "Create GRN" : "Edit GRN",
            primaryButtonText:
                widget.mode == DialogMode.create ? 'Create' : 'Update',
            isButtons: true,
            isLoading: isLoading,
            onPrimaryPressed: isLoading
                ? null
                : () async {
                    final isValid = formKey.currentState!.validate();

                    if (provider.grnPhotos == null) {
                      GwcApi().showSnackBar(context, "Please upload Photos",
                          isError: true);
                      return;
                    }

                    if (provider.grnVideos == null) {
                      GwcApi().showSnackBar(context, "Please upload Videos",
                          isError: true);
                      return;
                    }

                    if (!isValid) return;

                    await provider.createGRN(context: context);
                  },
            child: provider.isLoading(LoadingType.dispatch)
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

                                value: provider.selectedGrnPO != null
                                    ? provider.delivered
                                    .map((e) =>
                                "${e.purchaseOrder?.pONo}||${e.purchaseOrder?.pONo} - ${e.vendor?.name ?? ''}")
                                    .firstWhere(
                                      (e) => e.startsWith(provider.selectedGrnPO!),
                                  orElse: () => "",
                                )
                                    : null,

                                onChanged: (val) {
                                  provider.selectGrnPO(val);
                                },

                                priority: provider.delivered
                                    .map((e) =>
                                "${e.purchaseOrder?.pONo}||${e.purchaseOrder?.pONo} - ${e.vendor?.name ?? ''}")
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
                            if (provider.selectedGrnPO != null)
                              _purchaseForm(provider),
                          ],
                        ),
                      ),
                    ),
                  ),
          );
        });
  }

  /// ---------------- PURCHASE FORM ----------------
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
                text: "Batch Number",
                isRequired: true,
                child: CustomTextField(
                  controller: provider.batchNumberController,
                  hintText: "Batch Number",
                  prefixIcon: Icons.receipt_long,
                  borderType: TextFieldBorderType.full,
                  validator: (val) =>
                      val!.isEmpty ? "Enter Batch Number" : null,
                ),
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: LabelWidget(
                text: "Manufacturing Date",
                isRequired: true,
                child: CustomTextField(
                  controller: TextEditingController(
                    text: provider.manufacturingDateController != null
                        ? DateFormat('dd/MM/yyyy')
                            .format(provider.manufacturingDateController!)
                        : '',
                  ),
                  hintText: "Manufacturing Date",
                  readOnly: true,
                  suffixIcon: Icons.calendar_today,
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: provider.manufacturingDateController ??
                          DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        provider.manufacturingDateController = picked;
                      });
                    }
                  },
                  borderType: TextFieldBorderType.full,
                  validator: (val) =>
                      val!.isEmpty ? "Select Manufacturing Date" : null,
                ),
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: LabelWidget(
                text: "Expiry Date",
                isRequired: true,
                child: CustomTextField(
                  controller: TextEditingController(
                    text: provider.expiryDateController != null
                        ? DateFormat('dd/MM/yyyy')
                            .format(provider.expiryDateController!)
                        : '',
                  ),
                  readOnly: true,
                  onTap: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate:
                          provider.expiryDateController ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        provider.expiryDateController = picked;
                      });
                    }
                  },
                  hintText: "Expiry Date",
                  suffixIcon: Icons.calendar_today,
                  borderType: TextFieldBorderType.full,
                  validator: (val) =>
                      val!.isEmpty ? "Select Expiry Date" : null,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        LabelWidget(
          text: "Visual Check Remarks",
          isRequired: true,
          child: CustomTextField(
            controller: provider.remarksController,
            hintText: "Enter any visual inspection notes",
            maxLength: 3,
            validator: (val) => val!.isEmpty ? "Enter remarks" : null,
            borderType: TextFieldBorderType.full,
          ),
        ),
        SizedBox(height: 2.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabelWidget(
                    text: "Upload Photos",
                    isRequired: true,
                    child: CommonFilePicker(
                      fileType: 'image',allowMultiple: true,
                      onFilesSelected: (files) {
                        provider.grnPhotos = files;
                      },
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    "Upload JPG/PNG images of received goods (multiple allowed)",
                    style: TextStyle(
                      color: gHintTextColor,
                      fontFamily: fontBook,
                      fontSize: fontSize10,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: LabelWidget(
                text: "Upload Videos",
                isRequired: true,
                child: CommonFilePicker(
                  fileType: "video",
                  onFilesSelected: (files) {
                    provider.grnVideos = files.first;
                  },
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // =========================================================
  // 🔹 ITEMS TABLE
  // =========================================================
  Widget _itemsTable(ProcurementProvider provider) {
    if (provider.selectedGrnPoItems.isEmpty) {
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
        2: FlexColumnWidth(2),
        3: FlexColumnWidth(3),
        4: FlexColumnWidth(2),
      },
      children: [
        const TableRow(
          decoration: BoxDecoration(color: gBgColor),
          children: [
            _Header("Item"),
            _Header("Order Qty"),
            _Header("Dispatch Received Qty"),
            _Header("Received Qty"),
            _Header("Unit"),
          ],
        ),
        ...provider.selectedGrnPoItems.map((item) {
          return TableRow(
            children: [
              _cell(_Header(item.name ?? '')),
              _cell(_Header(item.quantity ?? '')),
              _cell(_Header(item.receivedQty ?? '')),
              _cell(
                Padding(
                  padding: const EdgeInsets.all(4),
                  child: CustomTextField(
                    controller: provider
                            .grnReceivedQtyControllers[item.rawMaterialId] ??
                        TextEditingController(),
                    hintText: "Received Qty",
                    keyboardType: TextInputType.number,
                    borderType: TextFieldBorderType.full,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Enter Received Qty';
                      }
                      final numValue = num.tryParse(val);
                      if (numValue == null) return 'Invalid';
                      if (numValue <= 0) return 'Must be > 0';
                      return null;
                    },
                  ),
                ),
              ),

              _cell(_Header(item.unit ?? '')),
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
      padding: EdgeInsets.only(top: 1.5.h, bottom: 1.5.h, left: 1.w),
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
