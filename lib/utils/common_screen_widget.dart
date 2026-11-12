import 'package:flutter/material.dart';
import 'package:gwc_shipping_web/utils/responsive_helper.dart';

import '../utils/constants.dart';

const tapSelectedColor = gSecondaryColor;
const tapUnSelectedColor = gHintTextColor;
const tapIndicatorColor = gSecondaryColor;

class LoginScreen {
  TextStyle welcomeText() {
    return TextStyle(
      fontFamily: fontBold,
      color: newBlackColor,
      fontSize: fontSize16,
    );
  }

  TextStyle doctorAppText() {
    return TextStyle(
      fontFamily: fontBook,
      color: newBlackColor,
      fontSize: fontSize14,
    );
  }

  TextStyle textFieldHeadings() {
    return TextStyle(
      fontFamily: fontMedium,
      color: newBlackColor,
      fontSize: fontSize10,
    );
  }

  TextStyle hintTextField() {
    return TextStyle(
      fontFamily: fontBook,
      color: mediumTextColor,
      fontSize: fontSize12,
    );
  }

  TextStyle mainTextField() {
    return TextStyle(
      fontFamily: fontMedium,
      color: newBlackColor,
      fontSize: fontSize13,
    );
  }

  TextStyle buttonText(Color color) {
    return TextStyle(
      fontFamily: fontBold,
      color: color,
      fontSize: fontSize14,
    );
  }
}

class DashBoardScreen {
  TextStyle headingTextField() {
    return TextStyle(
      fontFamily: fontMedium,
      color: newBlackColor,
      fontSize: fontSize10,
    );
  }

  TextStyle gridTextField() {
    return TextStyle(
      fontFamily: fontMedium,
      color: whiteTextColor,
      fontSize: fontSize09,
    );
  }
}

class TabBarText {
  final BuildContext context;

  TabBarText(this.context);

  bool get isDesktop => ResponsiveHelper(context).isDesktop;

  TextStyle selectedText() {
    return TextStyle(
      fontFamily: fontBold,
      color: newBlackColor,
      fontSize: isDesktop ? fontSize13 : fontSize12,
    );
  }

  TextStyle unSelectedText() {
    return TextStyle(
      fontFamily: fontBook,
      color: lightTextColor,
      fontSize: isDesktop ? fontSize12 : fontSize11,
    );
  }

  TextStyle bottomSheetHeadingText() {
    return TextStyle(
      fontFamily: fontMedium,
      color: gSecondaryColor,
      fontSize: fontSize11,
    );
  }
}

class AllListText {
  TextStyle headingText() {
    return TextStyle(
      height: 1.5,
      fontFamily: fontMedium,
      color: newBlackColor,
      fontSize: fontSize13,
    );
  }

  TextStyle subHeadingText({Color clr = gHintTextColor}) {
    return TextStyle(
      fontFamily: fontMedium,
      height: 1.5,
      color: clr,
      fontSize: fontSize11,
    );
  }

  TextStyle notificationSubHeadingText() {
    return TextStyle(
      fontFamily: fontMedium,
      height: 1.5,
      color: newGreyColor,
      fontSize: fontSize09,
    );
  }

  TextStyle notificationOtherText() {
    return TextStyle(
      height: 1.5,
      fontFamily: fontBook,
      color: newLightGreyColor,
      fontSize: fontSize08,
    );
  }

  TextStyle otherText() {
    return TextStyle(
      height: 1.5,
      fontFamily: fontBook,
      color: newBlackColor,
      fontSize: fontSize10,
    );
  }

  TextStyle deliveryDateOtherText() {
    return TextStyle(
      height: 1.5,
      fontFamily: fontBook,
      color: gSecondaryColor,
      fontSize: fontSize08,
    );
  }

  TextStyle deliveryDateText(String status) {
    return TextStyle(
      height: 1.5,
      fontFamily: fontMedium,
      color: status == "shipping_paused"
          ? gSecondaryColor
          : status == "shipping_approved"
              ? Colors.blue
              : gPrimaryColor,
      fontSize: fontSize12,
    );
  }

  TextStyle pickupScheduledDateText(String status) {
    print(status);
    return TextStyle(
      height: 1.5,
      fontFamily: fontMedium,
      color: status == "null" ? gSecondaryColor : gBlackColor,
      fontSize: fontSize12,
    );
  }
}

class ProfileScreenText {
  TextStyle headingText() {
    return TextStyle(
      fontFamily: fontBold,
      color: newBlackColor,
      fontSize: fontSize15,
    );
  }

  TextStyle subHeadingText() {
    return TextStyle(
      fontFamily: fontBook,
      color: newBlackColor,
      fontSize: fontSize13,
    );
  }

  TextStyle nameText() {
    return TextStyle(
      fontFamily: fontBook,
      color: newBlackColor,
      fontSize: fontSize13,
    );
  }

  TextStyle otherText() {
    return TextStyle(
      fontFamily: fontMedium,
      color: newBlackColor,
      fontSize: fontSize15,
    );
  }
}

class EvaluationText {
  TextStyle headingText() {
    return TextStyle(
      fontFamily: fontMedium,
      height: 1.0,
      color: boldTextColor,
      fontSize: fontSize11,
    );
  }

  TextStyle subHeadingText() {
    return TextStyle(
      height: 1.3,
      fontFamily: fontBook,
      color: newGreyColor,
      fontSize: fontSize09,
    );
  }

  TextStyle questionText() {
    return TextStyle(
      height: 1.5,
      fontSize: fontSize10,
      color: newBlackColor,
      fontFamily: fontMedium,
    );
  }

  TextStyle answerText() {
    return TextStyle(
      fontFamily: fontBook,
      color: newBlackColor,
      fontSize: fontSize08,
      height: 1.3,
    );
  }
}

class BottomSheetTextStyle {
  TextStyle headingText() {
    return TextStyle(
      fontFamily: fontBold,
      color: newBlackColor,
      fontSize: fontSize15,
    );
  }

  TextStyle subHeadingText() {
    return TextStyle(
      fontFamily: fontMedium,
      color: newBlackColor,
      fontSize: fontSize13,
    );
  }
}

class MealPlan {
  TextStyle headingText() {
    return TextStyle(
      fontFamily: fontMedium,
      color: newBlackColor,
      fontSize: fontSize10,
    );
  }

  TextStyle subHeadingText() {
    return TextStyle(
      height: 1.3,
      fontFamily: fontMedium,
      color: whiteTextColor,
      fontSize: fontSize09,
    );
  }

  TextStyle timeText() {
    return TextStyle(
      fontSize: fontSize08,
      color: newBlackColor,
      fontFamily: fontBold,
    );
  }

  TextStyle mealText() {
    return TextStyle(
      height: 1.5,
      fontFamily: fontBook,
      color: newBlackColor,
      fontSize: fontSize08,
    );
  }
}
