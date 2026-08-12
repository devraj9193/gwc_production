import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:provider/provider.dart';
import '../../../controller/providers/profile_provider.dart';
import '../../../utils/constants.dart';
import '../../../widgets/widgets.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';

class CheckPinCodeScreen extends StatefulWidget {
  const CheckPinCodeScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<CheckPinCodeScreen> createState() => _CheckPinCodeScreenState();
}

class _CheckPinCodeScreenState extends State<CheckPinCodeScreen> {
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProfileProvider>(context);
    final isTablet = MediaQuery.of(context).size.shortestSide > 600;

    return Scaffold(
      backgroundColor: gBgColor,
      body: isTablet ? buildTabletView(provider) : buildMobileView(provider),
    );
  }

  Widget buildTabletView(ProfileProvider provider) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Container(
            margin: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
            padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
            decoration: buildBoxDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildAppBar(() => context.go('/profile')),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 5.h),
                  child: buildLabelTextField("Pincode :"),
                ),
                buildFormView(provider, isMobile: false),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: Container(
            margin: EdgeInsets.only(top: 2.h, bottom: 2.h, right: 1.5.w),
            padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
            decoration: buildBoxDecoration(),
            child: buildStatusView(provider),
          ),
        ),
      ],
    );
  }

  Widget buildMobileView(ProfileProvider provider) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 3.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildAppBar(() => context.go('/profile')),
          Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: buildLabelTextField("Order Id"),
          ),
          buildFormView(provider, isMobile: true),
          Expanded(child: buildStatusView(provider)),
        ],
      ),
    );
  }

  Widget buildFormView(ProfileProvider provider, {bool isMobile = false}) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Form(
                key: formKey,
                child: CustomTextField(
                  controller: provider.pinCodeController,
                  borderType: TextFieldBorderType.full,
                  hintText: "Please Enter Pincode",
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Pincode is required';
                    }
                    return null;
                  },
                ),
              ),
            ),
            isMobile ? buildSubmitIcon(provider) : const SizedBox(),
          ],
        ),
        SizedBox(height: isMobile ? 0 : 5.h),
        if (!isMobile)
          Center(
            child: ButtonWidget(
              text: "Submit",
              onPressed: provider.isPinCodeLoading ? () {} : handleSubmit,
              isLoading: provider.isPinCodeLoading,
              // buttonWidth: 10.w,
              radius: 8,
            ),
          ),
      ],
    );
  }

  Widget buildSubmitIcon(ProfileProvider provider) {
    return GestureDetector(
      onTap: provider.isPinCodeLoading ? null : handleSubmit,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
        margin: EdgeInsets.symmetric(vertical: 4.h, horizontal: 1.5.w),
        height: 7.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.3))),
        ),
        child: provider.isPinCodeLoading
            ? Align(
                alignment: Alignment.topRight,
                child: SpinKitFadingCircle(
                  color: gBlackColor,
                  size: 3.h,
                ),
              )
            : Icon(Icons.arrow_forward_ios, color: gBlackColor, size: 3.h),
      ),
    );
  }

  void handleSubmit() {
    if (formKey.currentState!.validate()) {
      Provider.of<ProfileProvider>(context, listen: false)
          .fetchPinCodeDetails(context);
    }
  }

  Widget buildStatusView(ProfileProvider provider) {
    if (provider.isPinCodeLoading) {
      return buildCircularIndicator();
    } else if (provider.response == null) {
      return Center(
        child: SelectableText(
          "No Data",
          style: TextStyle(
              fontFamily: fontMedium, fontSize: 16.dp, color: gBlackColor),
        ),
      );
    } else {
      return Padding(
        padding: EdgeInsets.all(2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildInfoRow("Pincode",provider.pinCodeController.text,size: fontSize16),
            SizedBox(height: 5.h),
            buildInfoRow("District",provider.response?.postOffice?.first.district ?? '-'),
            SizedBox(height: 1.h),
            buildInfoRow("State",provider.response?.postOffice?.first.state ?? '-'),
            SizedBox(height: 1.h),
            buildInfoRow("Country",provider.response?.postOffice?.first.country ?? '-'),
          ],
        ),
      );
    }
  }

  Widget buildInfoRow(String label, String value, {double? size}) {
    final double resolvedSize = size ?? fontSize14;

    return Row(
      children: [
        SelectableText(
          "$label : ",
          style: TextStyle(
            height: 1.3,
            fontFamily: fontBook,
            color: newBlackColor,
            fontSize: resolvedSize,
          ),
        ),
        SelectableText(
          value,
          style: TextStyle(
            height: 1.3,
            fontFamily: fontMedium,
            color: newBlackColor,
            fontSize: resolvedSize,
          ),
        ),
      ],
    );
  }

  BoxDecoration buildBoxDecoration() {
    return BoxDecoration(
      color: gWhiteColor,
      borderRadius: BorderRadius.circular(20),
      boxShadow: const [
        BoxShadow(color: Colors.black12, blurRadius: 10, spreadRadius: 2)
      ],
    );
  }
}
