import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

const gPrimaryColor = Color(0xff4E7215);
const gSecondaryColor = Color(0xffEE1004);
// const gSecondaryColor =Color(0xffD10034);
//const gSecondaryColor = Color(0xffC10B02);
const gBlackColor = Color(0xff000000);
const gWhiteColor = Color(0xffFFFFFF);
const gContentColor = Color(0xff346604);
const gGreyColor = Color(0xff707070);
const gMainColor = Color(0xffFFE889);
//const gMainColor = Color(0xffC7A102);
const gTextColor = Color(0xff2D414B);
const gTapColor = Color(0xffF8FAFF);
const gBackgroundColor = Color(0xffFFE889);
const gPdfColor = Color(0xffFCF6F0);
const gBgColor = Color(0xffF4F6F9);

const gBlueColor = Color(0xff17A2B8);

const kPrimaryColor = Color(0xffBB0A36);
const kSecondaryColor = Color(0xffFFF5F5);
const kTextColor = Color(0xff000000);
const kWhiteColor = Color(0xffFFFFFF);
const kContentColor = Color(0xffFE4F60);
const kGutColor = Color(0xffFF0040);
const kWellnessColor = Color(0xffFD5D5D);
const kWellColor = Color(0xffCC4764);
const kSectionColor = Color(0xffFF597D);
const kSoundColor = Color(0xffE6A790);
const kDetailsColor = Color(0xffFF5A7F);
const kHealthColor = Color(0xffD10034);
const borderColor = Color(0xffE5E7EB);

// const baseUrl = "https://gwc.disol.in";

const baseUrl = "https://gutandhealth.com";

// const baseUrl = "https://gutandhealth.in";

// --- NEW COLORS --- //

const newPrimaryColor = Color(0xff4E7215);
const newSecondaryColor = Color(0xffD10034);
const newBlackColor = Color(0xff000000);
const newGreyColor = Color(0xff676363);
const newLightGreyColor = Color(0xffB9B4B4);

// --- NEW FONT SIZE --- //
double fontSize19 = 19.dp;
double fontSize18 = 18.dp;
double fontSize17 = 17.dp;
double fontSize16 = 16.dp;
double fontSize15 = 15.dp;
double fontSize14 = 14.dp;
double fontSize13 = 13.dp;
double fontSize12 = 12.dp;
double fontSize11 = 11.dp;
double fontSize10 = 10.dp;
double fontSize09 = 9.dp;
double fontSize08 = 8.dp;
double fontSize07 = 7.dp;

// --- NEW FONT --- //

const String fontBold = "GothamBold";
const String fontMedium = "GothamMedium";
const String fontBook = "GothamBook";

// --- TEXT COLORs --- //

const boldTextColor = Color(0xff000000);
const mediumTextColor = Color(0xff676363);
const lightTextColor = Color(0xffB9B4B4);
const whiteTextColor = Color(0xffFFFFFF);
const dashboardTextColor = Color(0xffC7A102);
const kLineColor = Color(0xffB9B4B4);

// new dashboard colors
const kNumberCircleRed = Color(0xffEF8484);
const kNumberCirclePurple = Color(0xff9C7ADF);
const kNumberCircleAmber = Color(0xffFFBD59);
const kNumberCircleGreen = Color(0xffA7CB52);
const gHintTextColor = Color(0xff676363);

var smallFontSize = 8.dp;
var mediumFontSize1 = 9.dp;
var mediumFontSize2 = 10.dp;

TextStyle hintStyle = TextStyle(
    fontSize: 12.dp,
    color: gHintTextColor,
    fontFamily: fontBook
);

TextStyle fieldTextStyle({Color? color, double? fontSize, String? fontFamily}){
  return TextStyle(
      fontSize: fontSize ?? mediumFontSize2,
      color: color ?? gTextColor,
      fontFamily: fontFamily ?? fontMedium
  );
}

