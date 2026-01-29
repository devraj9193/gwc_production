import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/widgets/loading_indicator.dart';

import '../../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/gwc_apis.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../widgets/text_field_widgets/text_field_title.dart';

class UpdateCustomOrderPopup extends StatefulWidget {
  final CustomOrdersTempList data;
  final bool isPacking;
  final Function(String awb, String courier) onSubmit;

  const UpdateCustomOrderPopup({
    super.key,
    required this.data,
    required this.onSubmit,
    required this.isPacking,
  });

  @override
  State<UpdateCustomOrderPopup> createState() => _UpdateCustomOrderPopupState();
}

class _UpdateCustomOrderPopupState extends State<UpdateCustomOrderPopup> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController awbNumber = TextEditingController();
  String? selectedPartner;

  final List<String> partners = [
    "Amazon",
    "Blue Dart",
    "Delhivery",
    "Other",
  ];

  @override
  void dispose() {
    awbNumber.dispose();
    super.dispose();
  }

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
                    /// HEADER
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Center(
                            child: SelectableText(
                              widget.data.name ?? '',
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
                            padding: const EdgeInsets.all(2),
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

                    /// AWB NUMBER
                    Row(
                      children: [
                        Expanded(
                          child: LabelWidget(
                            text: "AWB Number",
                            isRequired: true,
                            child: CustomTextField(
                              controller: awbNumber,
                              hintText: "AWB Number",
                              prefixIcon: Icons.confirmation_number_outlined,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                              borderType: TextFieldBorderType.full,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter AWB Number';
                                }
                                return null;
                              },
                            ),
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: LabelWidget(
                            text: "Courier Partner",
                            isRequired: true,
                            child: CommonDropdown(
                              label: 'Select Courier Partner',
                              isFullBorder: true,
                              fullWidth: double.maxFinite,
                              value: selectedPartner,
                              priority: partners,
                              showCheckIcon: false,
                              onChanged: (value) {
                                setState(() {
                                  selectedPartner = value;
                                });
                              },
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Please Select a Courier Partner';
                                }
                                return null;
                              },
                            ),
                          ),
                        ),
                      ],
                    ),

                    /// COURIER PARTNER

                    SizedBox(height: 5.h),

                    /// SUBMIT BUTTON
                    Center(
                      child: widget.isPacking
                          ? const LoadingIndicator()
                          : GestureDetector(
                              onTap: () {
                                if (_formKey.currentState!.validate()) {
                                  widget.onSubmit(
                                    awbNumber.text.trim(),
                                    selectedPartner!,
                                  );
                                }
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 1.5.h,
                                  horizontal: 5.w,
                                ),
                                decoration: BoxDecoration(
                                  color: gSecondaryColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: SelectableText(
                                  'Submit',
                                  style: LoginScreen().buttonText(gWhiteColor),
                                ),
                              ),
                            ),
                    ),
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
