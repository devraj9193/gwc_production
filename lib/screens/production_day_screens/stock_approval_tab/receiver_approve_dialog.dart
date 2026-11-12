import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../../controller/model/low_stock_models/get_req_items_model.dart';
import '../../../controller/providers/production_day_provider.dart';
import '../../../widgets/iamge_picker_widget/common_file_picker.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../widgets/text_field_widgets/text_field_title.dart';
import '../../../widgets/common_dialog.dart';

enum DialogMode { create, edit }

class ReceiverApproveDialog extends StatefulWidget {
  final Items items;
  final String requirementId;
  const ReceiverApproveDialog({super.key, required this.items, required this.requirementId});

  @override
  State<ReceiverApproveDialog> createState() => _ReceiverApproveDialogState();
}

class _ReceiverApproveDialogState extends State<ReceiverApproveDialog> {
  final formKey = GlobalKey<FormState>();

  final reqQtyController = TextEditingController();
  final outputQtyController = TextEditingController();
  final reqOutputQtyController = TextEditingController();
  List<PlatformFile>? photos;

  @override
  void initState() {
    super.initState();

    final String outputQty = widget.items.outputQty ?? "0";
    final String reqQty = widget.items.quantity ?? "0";

    outputQtyController.text = outputQty == "0" ? "" : outputQty;
    reqQtyController.text = reqQty == "0" ? "" : reqQty;
  }

  @override
  void dispose() {
    reqQtyController.dispose();
    outputQtyController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Selector<ProductionDayProvider, bool>(
        selector: (_, provider) =>
            provider.isLoading(LoadingType.submitRejectApprove),
        builder: (context, isLoading, _) {
          return Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            child: Center(
              child: CommonDialog(
                title: 'Confirm Approval',
                primaryButtonText: 'Yes, Approve',
                secondaryButtonText: 'Cancel',
                radius: 18,
                isButtons: true,
                onSecondaryPressed: isLoading
                    ? () {}
                    : () {
                        Navigator.of(context).pop();
                      },
                onPrimaryPressed: isLoading
                    ? () {}
                    : () {
                        _approve();
                      },
                isLoading: isLoading,
                content: Form(
                  key: formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d*')),
                          ],
                          textInputAction: TextInputAction.next,
                          borderType: TextFieldBorderType.full,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter Output Quantity';
                            }

                            final outputQty = double.tryParse(value.trim());
                            final reqQty =
                                double.tryParse(reqQtyController.text.trim());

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
                        text: "Required Output Quantity",
                        isRequired: true,
                        child: CustomTextField(
                          controller: reqOutputQtyController,
                          hintText: "Required Output Quantity",
                          prefixIcon: Icons.factory_outlined,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                                RegExp(r'^\d*\.?\d*')),
                          ],
                          textInputAction: TextInputAction.next,
                          borderType: TextFieldBorderType.full,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter Output Quantity';
                            }

                            final outputQty = double.tryParse(value.trim());
                            final reqQty = double.tryParse(
                                outputQtyController.text.trim());

                            if (outputQty == null || outputQty < 0) {
                              return 'Please enter a valid quantity';
                            }

                            if (reqQty != null && outputQty > reqQty) {
                              return 'Output quantity cannot exceed output quantity';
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
              ),
            ),
          );
        });
  }

  Future<void> _approve() async {
    FocusScope.of(context).unfocus();

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    if (photos == null || photos!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload at least one photo'),
        ),
      );
      return;
    }

    final provider = context.read<ProductionDayProvider>();

    final payload = {
      'requirement_id': widget.requirementId,
      'meal_item_id': widget.items.mealItemId.toString(),
      'status': 'reciever_approved',
      'reason': '',
      'output_qty': outputQtyController.text.trim(),
      "reciever_output_qty": reqOutputQtyController.text.trim(),
    };

    final success = await provider.submitRejectApprove(
      context: context,
      details: payload,
      thumbnail: photos!.first,
    );

    if (success == true && mounted) {
      Navigator.of(context).pop();
    }
  }
}
