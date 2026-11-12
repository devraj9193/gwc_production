import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../../controller/model/low_stock_models/get_req_items_model.dart';
import '../../../../controller/providers/production_day_provider.dart';
import '../../../../utils/constants.dart';
import '../../../../widgets/common_dialog.dart';
import '../../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../../widgets/text_field_widgets/text_field_title.dart';
import '../../../common_widget/button/button_widget.dart';
import '../../../utils/shipping_member_storage.dart';

class ApprovalActionDialog extends StatefulWidget {
  final Items items;
  final String reqId;
  final bool isReject;
  final PlatformFile selectedFile;

  const ApprovalActionDialog({
    super.key,
    required this.items,
    required this.isReject,
    required this.selectedFile,
    required this.reqId,
  });

  @override
  State<ApprovalActionDialog> createState() => _ApprovalActionDialogState();
}

class _ApprovalActionDialogState extends State<ApprovalActionDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController reasonCtrl = TextEditingController();
  final TextEditingController outputQtyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    outputQtyCtrl.text = widget.items.outputQty?.toString() ?? "";
  }

  @override
  void dispose() {
    reasonCtrl.dispose();
    outputQtyCtrl.dispose();
    super.dispose();
  }

  String get status {
    final roleId = ShippingMemberStorage.doctorAdminValue;

    if (roleId == 1 || roleId == 3 || roleId == 2) {
      return widget.isReject ? 'manager_rejected' : 'manager_approved';
    }

    return widget.isReject ? 'reciever_rejected' : 'reciever_approved';
  }

  Widget _preview() {
    final file = widget.selectedFile;

    if (file.bytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          file.bytes!,
          height: 30.h,
          width: double.infinity,
          fit: BoxFit.contain,
        ),
      );
    }

    if (file.path != null) {
      final ext = (file.extension ?? file.name.split('.').last).toLowerCase();
      if (["jpg", "jpeg", "png", "webp"].contains(ext)) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(file.path!),
            height: 50.h,
            width: double.infinity,
            fit: BoxFit.contain,
          ),
        );
      }
    }

    return Container(
      height: 24.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: gGreyColor.withAlpha(20),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: gGreyColor.withAlpha(30)),
      ),
      child: const Center(child: Icon(Icons.image_outlined)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final actionText = widget.isReject ? "Reject" : "Approve";

    return CommonDialog(
      title: "${widget.items.mealItemName} - $actionText",
      width: 45,
      radius: 12,
      isButtons: false,
      content: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _preview(),
            if (widget.isReject) ...[
              SizedBox(height: 2.h),
              LabelWidget(
                text: "Reject Reason",
                isRequired: true,
                child: CustomTextField(
                  controller: reasonCtrl,
                  hintText: "Reject Reason",
                  prefixIcon: Icons.category,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.next,
                  borderType: TextFieldBorderType.full,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Reason is required for reject';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(height: 2.h),
              LabelWidget(
                text: "Output Qty",
                isRequired: true,
                child: CustomTextField(
                  controller: outputQtyCtrl,
                  hintText: "Output Qty",
                  prefixIcon: Icons.numbers,
                  keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  ],
                  textInputAction: TextInputAction.next,
                  borderType: TextFieldBorderType.full,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Output Qty is required';
                    }

                    final outputQty = double.tryParse(value.trim());
                    final requiredQty = double.tryParse(
                        widget.items.quantity?.toString() ?? '');

                    if (outputQty == null || outputQty < 0) {
                      return 'Please enter a valid Output Qty';
                    }

                    if (requiredQty != null && outputQty > requiredQty) {
                      return 'Output Qty cannot exceed Required Qty';
                    }

                    return null;
                  },
                ),
              ),
            ],
            SizedBox(height: 2.h),
            Padding(
              padding: EdgeInsets.only(bottom: 2.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Consumer<ProductionDayProvider>(
                    builder: (context, p, _) => ButtonWidget(
                      text: actionText,
                      onPressed: p.isLoading(LoadingType.submitRejectApprove)
                          ? null
                          : () async {
                              if (widget.isReject &&
                                  !(_formKey.currentState?.validate() ??
                                      false)) {
                                return;
                              }

                              final payload = {
                                "requirement_id": widget.reqId,
                                "meal_item_id":
                                    widget.items.mealItemId.toString(),
                                "status": status,
                                "reason": widget.isReject
                                    ? reasonCtrl.text.trim()
                                    : "",
                                'output_qty': widget.isReject
                                    ? outputQtyCtrl.text.trim()
                                    : "",
                              };

                              final ok = await p.submitRejectApprove(
                                context: context,
                                details: payload,
                                thumbnail: widget.selectedFile,
                              );

                              if (ok == true && context.mounted) {
                                Navigator.pop(context);
                              }
                            },
                      isLoading: p.isLoading(LoadingType.submitRejectApprove),
                      color: widget.isReject ? Colors.red : gBlueColor,
                      radius: 8,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
