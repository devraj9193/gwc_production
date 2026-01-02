import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../../common_widget/button/button_widget.dart';
import '../../../../utils/constants.dart';
import '../../purchase_list_screens/create_purchase_request/widgets/common_drop_down.dart';
import '../../purchase_list_screens/create_purchase_request/widgets/custom_date_text_field.dart';

class ProductDetailsPage extends StatefulWidget {
  const ProductDetailsPage({super.key});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  TextEditingController stockController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 1.h),
        /// CATEGORY + UPDATE
        Row(
          children: [
            Expanded(
              flex: 3,
              child: infoRow(
                title: 'Category',
                child: Row(
                  children: [
                    Expanded(
                      child: CommonDropdown(
                        label: 'Select Category',
                        isFullBorder: true,
                        value: "Old Products",
                        showCheckIcon: false,
                        priority: const ['Old Products', 'Soup'],
                        onChanged: (val) {},
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please Select a Category';
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(width: 1.w),
                    ButtonWidget(
                      text: "Update",
                      onPressed: () {},
                      isLoading: false,
                      color: gMainColor,
                      radius: 6,
                      // buttonWidth: 6.w,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 2.w),
            Expanded(
              flex: 2,
              child: infoRow(
                title: 'Category ID',
                child: answerWidget('39'),
              ),
            ),
          ],
        ),

        SizedBox(height: 2.h),

        /// PRODUCT NAME + ID
        Row(
          children: [
            Expanded(
              flex: 3,
              child: infoRow(
                title: 'Product Name',
                child: answerWidget('Indian Spice Mix'),
              ),
            ),
            SizedBox(width: 2.w),
            Expanded(
              flex: 2,
              child: infoRow(
                title: 'Product ID',
                child: answerWidget('377'),
              ),
            ),
          ],
        ),

        SizedBox(height: 2.h),
        /// WEIGHT + MIN/MAX
        Row(
          children: [
            Expanded(
              flex: 3,
              child: infoRow(
                title: 'Weight',
                child: answerWidget('3 g'),
              ),
            ),
            SizedBox(width: 2.w),

            Expanded(
              flex: 2,
              child: infoRow(
                title: 'Min/max Qty',
                child: answerWidget('25 - 25 g'),
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        /// ON HOLD
        infoRow(
          title: 'On Hold',
          child: answerWidget('No'),
        ),SizedBox(height: 2.h),
        infoRow(
          title: 'Jain Product',
          child: answerWidget('Yes'),
        ),SizedBox(height: 2.h),
        infoRow(
          title: 'Vegan',
          child: answerWidget('No'),
        ),SizedBox(height: 2.h),
        /// CURRENT STOCK + UPDATE
        Row(
          children: [
            Expanded(flex: 3,
              child: infoRow(
                title: 'Current Stock',
                child: Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        hintText: "current stock",
                        height: 5.h,
                        borderType: TextFieldBorderType.full,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please Enter a Current Stock';
                          }
                          return null;
                        },
                        controller: stockController,
                      ),
                    ),
                    SizedBox(width: 1.w),
                    ButtonWidget(
                      text: "Update",
                      onPressed: () {},
                      isLoading: false,
                      color: gPrimaryColor,
                      radius: 6,
                      // buttonWidth: 6.w,
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(width: 2.w),

            const Expanded(
              flex: 2,
              child: SizedBox(),
            ),
          ],
        ),
        SizedBox(height: 2.h),
        /// DESCRIPTION
        infoRow(
          title: 'Description',
          child: answerWidget(''),
        ),
      ],
    );
  }

  Widget tabTwoWidget() {
    return Center(child: Text("Tab 2 Content"));
  }

  Widget tabThreeWidget() {
    return Center(child: Text("Tab 3 Content"));
  }

  Widget infoRow({required String title, required Widget child}) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.5.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 10.w,   // FIXED LABEL WIDTH (IMPORTANT)
            child: titleWidget(title),
          ),
          SizedBox(width: 1.w),
          Expanded(child: child),
        ],
      ),
    );
  }

  titleWidget(String title) {
    return Expanded(
      child: Text(
        title,
        style: TextStyle(
          fontFamily: fontMedium,
          color: gHintTextColor,
          fontSize: fontSize13,
        ),
      ),
    );
  }

  answerWidget(String ans) {
    return Expanded(
      child: Text(
        ans,
        style: TextStyle(
          fontFamily: fontMedium,
          color: gBlackColor,
          fontSize: fontSize14,
        ),
      ),
    );
  }
}
