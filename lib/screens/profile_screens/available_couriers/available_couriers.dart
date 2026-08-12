import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:provider/provider.dart';
import '../../../controller/providers/profile_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../widgets/widgets.dart';

class AvailableCouriers extends StatefulWidget {
  const AvailableCouriers({super.key});

  @override
  State<AvailableCouriers> createState() => _AvailableCouriersState();
}

class _AvailableCouriersState extends State<AvailableCouriers> {
  final formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProfileProvider>(context);
    final responsive = ResponsiveHelper(context);

    return Scaffold(
      backgroundColor: gBgColor,
      body: responsive.isMobile
          ? buildMobileView(provider, responsive)
          : buildTabletView(provider, responsive),
    );
  }

  Widget buildTabletView(
      ProfileProvider provider, ResponsiveHelper responsive) {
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
                buildFormView(provider, responsive, isMobile: false),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 5,
          child: Container(
            height: double.maxFinite,
            margin: EdgeInsets.only(top: 2.h, bottom: 2.h, right: 1.5.w),
            padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
            decoration: buildBoxDecoration(),
            child: buildStatusView(provider),
          ),
        ),
      ],
    );
  }

  Widget buildMobileView(
      ProfileProvider provider, ResponsiveHelper responsive) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 3.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildAppBar(() => context.go('/profile')),
          buildFormView(provider, responsive, isMobile: true),
          Expanded(child: buildStatusView(provider)),
        ],
      ),
    );
  }

  Widget buildFormView(ProfileProvider provider, ResponsiveHelper responsive,
      {bool isMobile = false}) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(
                top: 2.h, bottom: responsive.isMobile ? 0.h : 2.h),
            child: buildLabelTextField("Pincode :"),
          ),
          CustomTextField(
            controller: provider.courierPinCodeController,
            borderType: TextFieldBorderType.full,
            hintText: "Please Enter Pincode",
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Pincode is required';
              }
              return null;
            },
          ),
          Padding(
            padding: EdgeInsets.only(
                top: 2.h, bottom: responsive.isMobile ? 0.h : 2.h),
            child: buildLabelTextField("Weight :"),
          ),
          CustomTextField(
            controller: provider.courierWeightController,
            borderType: TextFieldBorderType.full,
            hintText: "Please Enter Weight",
            validator: (val) {
              if (val == null || val.trim().isEmpty) {
                return 'Weight is required';
              }
              return null;
            },
          ),
          SizedBox(height: isMobile ? 2.h : 5.h),
          Center(
            child: ButtonWidget(
              text: "Submit",
              onPressed: provider.isPinCodeLoading ? () {} : handleSubmit,
              isLoading: provider.isPinCodeLoading,
              // buttonWidth: responsive.isMobile ? 15.w : 10.w,
              radius: 8,
            ),
          ),
        ],
      ),
    );
  }

  void handleSubmit() {
    if (formKey.currentState!.validate()) {
      Provider.of<ProfileProvider>(context, listen: false)
          .fetchAvailableCouriers(context);
    }
  }

  Widget buildStatusView(ProfileProvider provider) {
    if (provider.isCourierLoading) {
      return buildCircularIndicator();
    } else if (provider.couriers.isEmpty) {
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
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: provider.couriers.length,
          itemBuilder: (context, index) {
            final courier = provider.couriers[index];
            final isFirst = index == 0;

            return ListTile(
              leading: Icon(
                Icons.local_shipping,
                color: gHintTextColor,
                size: 3.h,
              ),
              title: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      courier.courierName ?? 'Unknown',
                      style: TextStyle(
                        fontFamily: fontMedium,
                        fontSize: fontSize13,
                        color: gBlackColor,
                      ),
                    ),
                  ),
                  isFirst
                      ? Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 1.w,
                            vertical: 0.5.h,
                          ),
                          decoration: BoxDecoration(
                            color: gPrimaryColor
                                .withAlpha(AlphaHelper.fromOpacity(0.2)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: SelectableText(
                            'Recommended',
                            style: TextStyle(
                              color: gPrimaryColor,
                              fontSize: fontSize10,
                              fontFamily: fontMedium,
                            ),
                          ),
                        )
                      : const SizedBox(),
                ],
              ),
              subtitle: SelectableText(
                'Delivery: ${courier.estimatedDeliveryDays ?? '-'} days',
                style: TextStyle(
                  fontFamily: fontBook,
                  fontSize: fontSize12,
                  color: gBlackColor,
                ),
              ),
            );
          },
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
