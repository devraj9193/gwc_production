import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/low_stock_models/get_prod_model.dart';
import '../../../controller/providers/production_day_provider.dart';
import '../../../widgets/iamge_picker_widget/common_file_picker.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../widgets/text_field_widgets/text_field_title.dart';
import '../../../widgets/common_dialog.dart';

enum DialogMode { create, edit }

class MarkUsCompletedPopup extends StatefulWidget {
  final DialogMode mode;
  final GetProd? prod;
  final Items? item;

  const MarkUsCompletedPopup({
    super.key,
    required this.mode,
    this.prod,
    this.item,
  });

  @override
  State<MarkUsCompletedPopup> createState() => _MarkUsCompletedPopupState();
}

class _MarkUsCompletedPopupState extends State<MarkUsCompletedPopup> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final reqQtyController = TextEditingController();
  final outputQtyController = TextEditingController();
  final wastageController = TextEditingController();
  List<PlatformFile>? photos;

  @override
  void initState() {
    super.initState();

    final i = widget.item;
    if (i != null) {
      nameController.text = i.mealItemName ?? "";
      reqQtyController.text = i.quantity ?? "";
      outputQtyController.text = i.outputQty == "0" ? "" : (i.outputQty ?? "");

      _calculateWastage();

      outputQtyController.addListener(_calculateWastage);
    }
  }

  void _calculateWastage() {
    final reqQty =
        double.tryParse(widget.item?.quantity?.toString() ?? "0") ?? 0;

    final outputQty = double.tryParse(outputQtyController.text.trim()) ?? 0;

    final wastage = reqQty - outputQty;

    wastageController.text = wastage < 0 ? "0" : wastage.toString();
  }

  @override
  void dispose() {
    outputQtyController.removeListener(_calculateWastage);

    nameController.dispose();
    reqQtyController.dispose();
    outputQtyController.dispose();
    wastageController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Selector<ProductionDayProvider, bool>(
        selector: (_, provider) =>
            provider.isLoading(LoadingType.markUsCompleted),
        builder: (context, isLoading, _) {
          final provider =
              Provider.of<ProductionDayProvider>(context, listen: false);

          return CommonDialog(
            title: widget.mode == DialogMode.create
                ? "Mark as Completed"
                : "Edit Mark as Completed",
            primaryButtonText:
                widget.mode == DialogMode.create ? 'Submit' : 'Update',
            isButtons: true,
            isLoading: isLoading,
            onPrimaryPressed: isLoading
                ? () {}
                : () async {
                    if (!formKey.currentState!.validate()) return;

                    final Map<String, String> details = {
                      "item_id": widget.item?.mealItemId.toString() ?? '',
                      "requirement_id": widget.prod?.id.toString() ?? '',
                      "output_qty": outputQtyController.text,
                      "wastage": wastageController.text,
                    };

                    /// 🔥 CALL PROVIDER API HERE
                    final success = await provider.submitMarkUsCompleted(
                        context: context,
                        completedDetails: details,
                        photos: photos);

                    /// ✅ Close dialog if success
                    if (success && mounted) {
                      Navigator.pop(context);
                    }
                  },
            content: Form(
              key: formKey, autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabelWidget(
                    text: "item Name",
                    isRequired: true,
                    child: CustomTextField(
                      controller: nameController,
                      hintText: "item Name",
                      readOnly: true,
                      prefixIcon: Icons.category,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      borderType: TextFieldBorderType.full,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter Category name';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(height: 2.h),
                  LabelWidget(
                    text: "Required Quantity",
                    isRequired: true,
                    child: CustomTextField(
                      controller: reqQtyController,
                      hintText: "Required Quantity",
                      readOnly: true,
                      prefixIcon: Icons.shopping_bag_outlined,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      borderType: TextFieldBorderType.full,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter Required Quantity';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(height: 2.h),
                  LabelWidget(
                    text: "Output Quantity",
                    isRequired: true,
                    child: CustomTextField(
                      controller: outputQtyController,
                      hintText: "Output Quantity",
                      prefixIcon: Icons.factory_outlined,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                      textInputAction: TextInputAction.next,
                      borderType: TextFieldBorderType.full,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter Output Quantity';
                        }

                        final outputQty = double.tryParse(value.trim());
                        final reqQty = double.tryParse(reqQtyController.text.trim());

                        if (outputQty == null || outputQty < 0) {
                          return 'Please enter a valid quantity';
                        }

                        // if (reqQty != null && outputQty > reqQty) {
                        //   return 'Output quantity cannot exceed required quantity';
                        // }

                        return null;
                      },
                    ),
                  ),
                  SizedBox(height: 2.h),
                  LabelWidget(
                    text: "Wastage",
                    isRequired: true,
                    child: CustomTextField(
                      controller: wastageController,
                      hintText: "Wastage",
                      readOnly: true,
                      prefixIcon: Icons.production_quantity_limits_outlined,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      borderType: TextFieldBorderType.full,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter Wastage';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(height: 2.h),
                  LabelWidget(
                    text: "Upload Photos",
                    isRequired: true,
                    child: CommonFilePicker(
                      fileType: 'image',
                      allowMultiple: true,cameraOnly: true,
                      onFilesSelected: (files) {
                        photos = files;
                      },
                    ),
                  ),
                  SizedBox(height: 3.h),
                ],
              ),
            ),
          );
        });
  }
}
