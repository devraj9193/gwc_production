import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/providers/custom_order_temp_providers.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/common_utils.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../widgets/text_field_widgets/text_field_title.dart';

class UpdatePinCodePopup extends StatefulWidget {
  final String id;
  final String name;
  final String pinCode;
  final String note;
  final int tabIndex;
  final String from;
  final bool invalidUsers;
  const UpdatePinCodePopup({
    super.key,
    required this.id,
    required this.name,
      required this.pinCode,
    required this.note,
    required this.tabIndex,
    required this.from,
    this.invalidUsers = false,
  });

  @override
  State<UpdatePinCodePopup> createState() => _UpdatePinCodePopupState();
}

class _UpdatePinCodePopupState extends State<UpdatePinCodePopup> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController pinCodeController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Selector<CustomOrderTempProviders, bool>(
        selector: (_, provider) =>
            provider.isLoading(LoadingType.updatePinCode),
        builder: (context, isLoading, _) {
          final provider =
              Provider.of<CustomOrderTempProviders>(context, listen: false);

          return CommonDialog(
            title: widget.name,
            primaryButtonText: "Submit",
            isButtons: true,
            isLoading: isLoading,
            isLabel: true,
            onPrimaryPressed: isLoading
                ? () {}
                : () async {
                    if (!formKey.currentState!.validate()) return;

                    final Map<String, String> details = {
                      "id": widget.id.toString(),
                      "pincode": pinCodeController.text.trim(),
                    };

                    await provider.updatePinCode(
                      context: context,
                      details: details,
                      tabIndex: widget.tabIndex,
                      from: widget.from,invalidUsers: widget.invalidUsers,
                    );
                  },
            content: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SelectableText("PinCode : ",
                          style: AllListText().otherText()),
                      SelectableText(
                        widget.pinCode,
                        style: AllListText().headingText(),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  LabelWidget(
                    text: "Update PinCode",
                    isRequired: true,
                    child: CustomTextField(
                      controller: pinCodeController,
                      hintText: "Enter PinCode",
                      prefixIcon: Icons.pin_drop,
                      keyboardType: TextInputType.number,
                      borderType: TextFieldBorderType.full,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(6),
                      ],
                      validator: ValidationUtils().pinCodeValidator,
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
