import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

import '../utils/common_screen_widget.dart';
import '../utils/constants.dart';
import '../utils/opacity_to_alpha.dart';
import 'common_tooltip_widget.dart';
import 'customers_list_widgets.dart';

List shippingDetails = [
  {
    "title": "Mainfest",
    "image": "assets/images/Group 3007.png",
    "id": "1",
  },
  {
    "title": "Labels",
    "image": "assets/images/Group 3009.png",
    "id": "2",
  },
  {
    "title": "Welcome Letter",
    "image": "assets/images/Group 3009.png",
    "id": "3",
  }
];

profileTile(String title, String subTitle) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 0.5.h, horizontal: 3.w),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SelectableText(
          title,
          style: AllListText().otherText(),
        ),
        Expanded(
          child: HtmlWidget(
            subTitle,
            textStyle: AllListText().subHeadingText(),
          ),
        ),
      ],
    ),
  );
}

Widget statusWidget(String status) {
  final statusText = status;
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 0.5.h, horizontal: 3.w),
    child: Row(
      children: [
        SelectableText("Status : ", style: AllListText().otherText()),
        SelectableText(buildStatusText(statusText),
            style: AllListText().deliveryDateText(statusText)),
      ],
    ),
  );
}

SelectableText isJainTest({Color? textColor}) {
  Color buttonTextColor = textColor ?? gSecondaryColor;

  return SelectableText(
    'JAIN CUSTOMER',
    style: TextStyle(
      fontFamily: fontMedium,
      color: buttonTextColor,
      fontSize: fontSize09,
    ),
  );
}

Widget isRepeatIcon() {
  return CommonTooltipWidget(
    message: 'Repeat Customer',
    isImage: true,
    assetPath: 'assets/images/loop.png',
    size: 3.h,
  );
}

Container dispatch() {
  return Container(
    padding: const EdgeInsets.all(5),
    margin: EdgeInsets.only(bottom: 1.h),
    decoration: BoxDecoration(
      color: gWhiteColor,
      border: Border.all(
        color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.4)),
        // color:
        //   gGreyColor.withAlpha(getAlphaFromOpacity(0.4)),
      ),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.check_circle,
          color: gPrimaryColor,
          size: 2.h,
        ),
        SizedBox(width: 1.w),
        SelectableText(
          "Approved",
          style: TextStyle(
            fontFamily: fontBook,
            color: newBlackColor,
            fontSize: fontSize09,
          ),
        ),
      ],
    ),
  );
}

SelectableText isPriorityText({Color? textColor}) {
  Color buttonTextColor = textColor ?? gSecondaryColor;

  return SelectableText(
    'PRIORITY',
    style: TextStyle(
      fontFamily: fontMedium,
      color: buttonTextColor,
      fontSize: fontSize09,
    ),
  );
}
