import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controller/providers/awb_details_provider.dart';
import '../../widgets/common_dialog.dart';
import '../../widgets/text_field_widgets/common_drop_down.dart';
import '../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../widgets/text_field_widgets/text_field_title.dart';

class AwbPopup extends StatefulWidget {
  final String? id;
  final int? additionalId;
  final String? type;
  final String? name;
  final BuildContext parentContext;
  final bool invalidUsers;

  const AwbPopup({
    super.key,
    this.name,
    this.id,
    this.type,
    required this.parentContext,
    this.invalidUsers = false, this.additionalId,
  });

  @override
  State<AwbPopup> createState() => _AwbPopupState();
}

class _AwbPopupState extends State<AwbPopup> {
  final formKey = GlobalKey<FormState>();

  final awbController = TextEditingController();
  String? selectedCourierPartner;

  List<String> courierPartners = [
    "Blue Dart",
    "Delhivery",
    "Ecom Express",
    "Amazon Shipping",
    "Xpresbees"
  ];

  @override
  Widget build(BuildContext context) {
    return Selector<AwbDetailsProvider, bool>(
        selector: (_, provider) => provider.isLoading(LoadingType.updateAwb),
        builder: (context, isLoading, _) {
          final provider =
              Provider.of<AwbDetailsProvider>(context, listen: false);

          return CommonDialog(
            title: widget.name ?? '',
            primaryButtonText: "Submit",
            isButtons: true,
            isLoading: isLoading,
            isLabel: true,
            onPrimaryPressed: isLoading
                ? () {}
                : () async {
                    if (!formKey.currentState!.validate()) return;

                    final Map<String, String> details = {
                      "id": widget.id ?? '',
                      "order_type": widget.type ?? '',
                      "awb_number": awbController.text,
                      "courier_partner": selectedCourierPartner ?? '',
                    };

                    await provider.updateAwb(
                      context: widget.parentContext,
                      details: details,additionalId: widget.additionalId,
                      source: widget.type ?? '',
                      invalidUsers: widget.invalidUsers,
                    );
                  },
            content: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabelWidget(
                    text: "Awb Number",
                    isRequired: true,
                    child: CustomTextField(
                      controller: awbController,
                      hintText: "Awb Number",
                      prefixIcon: Icons.confirmation_number_outlined,
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      borderType: TextFieldBorderType.full,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter Awb Number';
                        }
                        return null;
                      },
                    ),
                  ),
                  SizedBox(height: 2.h),
                  LabelWidget(
                    text: "Courier Partner",
                    isRequired: true,
                    child: CommonDropdown(
                      label: 'Select Courier Partner',
                      fullWidth: double.maxFinite,
                      isFullBorder: true,
                      value: selectedCourierPartner,
                      priority: courierPartners,
                      validator: (v) =>
                          v == null ? "Select Courier Partner" : null,
                      onChanged: (name) {
                        setState(() {
                          selectedCourierPartner = name;
                        });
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
