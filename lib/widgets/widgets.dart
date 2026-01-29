import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:gwc_shipping_web/utils/navigation_helper.dart';
import 'package:im_animations/im_animations.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:intl/intl.dart';
import '../notification_screen.dart';
import '../utils/common_screen_widget.dart';
import '../utils/constants.dart';

Center buildLoadingBar() {
  return Center(
    child: Container(
      decoration: BoxDecoration(
        color: gPrimaryColor,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: gMainColor, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
      child: SizedBox(
        height: 2.5.h,
        width: 5.w,
        child: const CircularProgressIndicator(
          color: gMainColor,
          strokeWidth: 2.5,
        ),
      ),
    ),
  );
}

Future<CroppedFile?> cropSelectedImage(String filePath) async {
  return await ImageCropper().cropImage(
    sourcePath: filePath,
    aspectRatio: const CropAspectRatio(ratioX: 1.0, ratioY: 1.0),
    // cropStyle: CropStyle.circle,
    uiSettings: [
      AndroidUiSettings(
          toolbarColor: gBlackColor,
          toolbarWidgetColor: Colors.white,
          initAspectRatio: CropAspectRatioPreset.original,
          lockAspectRatio: false),
      IOSUiSettings(
        title: 'Cropper',
      ),
    ],
  );
}

buildDotLine() {
  return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
    final boxWidth = constraints.constrainWidth();
    const dashWidth = 3.0;
    final dashHeight = 1.0;
    final dashCount = (boxWidth / (2 * dashWidth)).floor();
    return Flex(
      children: List.generate(dashCount, (_) {
        return SizedBox(
          width: dashWidth,
          height: dashHeight,
          child: DecoratedBox(
            decoration: BoxDecoration(color: gBlackColor),
          ),
        );
      }),
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      direction: Axis.horizontal,
    );
  });
}

SnackbarController buildSnackBar(String title, String subTitle) {
  return Get.snackbar(
    title,
    subTitle,
    titleText: SelectableText(
      title,
      style: TextStyle(
        fontFamily: "PoppinsSemiBold",
        color: kWhiteColor,
        fontSize: 13.dp,
      ),
    ),
    messageText: Text(
      subTitle,
      style: TextStyle(
        fontFamily: "PoppinsMedium",
        color: kWhiteColor,
        fontSize: 12.dp,
      ),
    ),
    backgroundColor: kPrimaryColor.withOpacity(0.5),
    snackPosition: SnackPosition.BOTTOM,
    colorText: kWhiteColor,
    margin: EdgeInsets.symmetric(vertical: 1.h, horizontal: 2.w),
    borderRadius: 10,
    duration: const Duration(seconds: 2),
    isDismissible: true,
    dismissDirection: DismissDirection.horizontal,
    forwardAnimationCurve: Curves.decelerate,
  );
}

Container buildDashboardAppBar(BuildContext context,{Widget? child, bool isDrawer = false, func}) {
  return Container(
    padding: EdgeInsets.only(left: 1.5.w, top: 1.h, right: 1.w),
    decoration: const BoxDecoration(
      color: gWhiteColor,
      borderRadius: BorderRadius.only(
          topLeft: Radius.circular(8), topRight: Radius.circular(8)),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        isDrawer
            ? InkWell(
                onTap: func,
                child: Icon(
                  Icons.menu_sharp,
                  color: gBlackColor,
                  size: 4.h,
                ))
            : SizedBox(
                height: 7.h,
                child: const Image(
                  image: AssetImage("assets/images/Gut wellness logo.png"),
                ),
              ),
        Row(
          children: [
            child!,
            IconButton(
              onPressed: () {
                NavigationHelper.push(context,const NotificationScreen());
              },
              icon: Icon(
                Icons.notifications_outlined,
                color: newBlackColor,
                size: 3.5.h,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

buildAppBar(VoidCallback func,
    {bool isBackEnable = true,
    bool showNotificationIcon = false,
    VoidCallback? notificationOnTap,
    bool showHelpIcon = false,
    VoidCallback? helpOnTap,
    bool showSupportIcon = false,
    VoidCallback? supportOnTap,
    Color? helpIconColor,
    String? badgeNotification,
    bool showLogo = true,
    bool showChild = false,
    Widget? child,
    bool customAction = false,
    List<Widget>? actions}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Row(
        children: [
          Visibility(
            visible: isBackEnable,
            child: GestureDetector(
              onTap: func,
              child: Icon(
                Icons.arrow_back_ios,
                color: gMainColor,
                size: 3.5.h,
              ),
            ),
          ),
          Visibility(
            visible: showLogo,
            child: SizedBox(
              height: 7.h,
              child: const Image(
                image: AssetImage("assets/images/Gut wellness logo.png"),
              ),
              //SvgPicture.asset("assets/images/splash_screen/Inside Logo.svg"),
            ),
          ),
          Visibility(
            visible: showChild,
            child: child ?? const SizedBox(),
          ),
        ],
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: (customAction)
            ? actions ?? []
            : [
                Visibility(
                  visible: showNotificationIcon,
                  child: GestureDetector(
                    child: badgeNotification == "1"
                        ? buildCustomBadge(
                            child: const Icon(
                              Icons.notifications,
                              color: gGreyColor,
                            ),
                            // child: Icon(Icons.notifications,color: gHintTextColor,)
                            // SvgPicture.asset(
                            //   "assets/images/Notification.svg",
                            //   height: 2.5.h,
                            //   color: gHintTextColor,
                            // ),
                          )
                        : const Icon(
                            Icons.notifications,
                            color: gGreyColor,
                          ),
                    onTap: notificationOnTap,
                  ),
                ),
                SizedBox(
                  width: 1.w,
                ),
                Visibility(
                  visible: showHelpIcon,
                  child: GestureDetector(
                    onTap: helpOnTap,
                    child: ImageIcon(
                      const AssetImage("assets/images/new_ds/help.png"),
                      color: helpIconColor ?? gGreyColor,
                    ),
                  ),
                ),
                SizedBox(
                  width: 1.w,
                ),
                Visibility(
                  visible: showSupportIcon,
                  child: GestureDetector(
                    onTap: supportOnTap,
                    child: const ImageIcon(
                      AssetImage("assets/images/new_ds/support.png"),
                      color: gGreyColor,
                    ),
                  ),
                ),
              ],
      )
    ],
  );
}

buildCustomBadge({required Widget child}) {
  return Stack(
    clipBehavior: Clip.none,
    children: [
      child,
      const Positioned(
        top: 2,
        right: 2,
        child: CircleAvatar(
          radius: 4,
          backgroundColor: Colors.blue,
        ),
      ),
    ],
  );
}

// Row buildAppBar(VoidCallback func) {
//   return Row(
//     children: [
//       IconButton(
//         onPressed: func,
//         icon: Icon(
//           Icons.arrow_back_ios,
//           color: gMainColor,
//           size: 3.5.h,
//         ),
//       ),
//       SizedBox(
//         height: 6.h,
//         child: const Image(
//           image: AssetImage("assets/images/Gut wellness logo.png"),
//         ),
//       ),
//     ],
//   );
// }

Center buildCircularIndicator() {
  return Center(
    child: HeartBeat(
        child: Image.asset(
      'assets/images/progress_logo.png',
      height: 15.h,
    )),
  );
}

buildThreeBounceIndicator({Color? color}) {
  return Center(
    child: SpinKitThreeBounce(
      color: color ?? gMainColor,
      size: 3.h,
    ),
  );
}

showSnackBar(BuildContext context, String message, Color color,
    {int? duration, bool? isError}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: color,
      margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      content: SelectableText(
        message,
        style: TextStyle(
          fontFamily: fontMedium,
          color: gWhiteColor,
          fontSize: fontSize10,
        ),
      ),
      duration: Duration(seconds: duration ?? 2),
    ),
  );
}

fixedSnackBar(
    BuildContext context, String message, Color color, String btnName, onPress,
    {Duration? duration, bool? isError}) {
  ScaffoldMessenger.of(context).showMaterialBanner(
    MaterialBanner(
      backgroundColor: (isError == null || isError == false)
          ? gPrimaryColor
          : Colors.redAccent,
      content: SelectableText(
        message,
        style: TextStyle(
          fontFamily: "GothamMedium",
          color: kWhiteColor,
          fontSize: 12.dp,
        ),
      ),
      actions: [TextButton(onPressed: onPress, child: Text(btnName))],
    ),
  );
}

buildLabelTextField(String name, {double? fontSize, bool isMandatory = false}) {
  return RichText(
    text: TextSpan(
      text: name,
      style: TextStyle(
        fontSize: fontSize ?? 13.dp,
        color: gBlackColor,
        height: 1.35,
        fontFamily: fontMedium,
      ),
      children: [
        isMandatory
            ? TextSpan(
                text: ' *',
                style: TextStyle(
                  fontSize: 13.dp,
                  color: kPrimaryColor,
                  fontFamily: "PoppinsSemiBold",
                ),
              )
            : TextSpan(
                text: '',
                style: TextStyle(
                  fontSize: 13.dp,
                  color: kPrimaryColor,
                  fontFamily: "PoppinsSemiBold",
                ),
              ),
      ],
    ),
    textScaler: const TextScaler.linear(0.9),
  );
}

String formatDate(String inputDate) {
  // Define the input format
  DateFormat inputFormat = DateFormat("dd MMM yyyy, hh:mm a");

  // Parse the input string to DateTime
  DateTime dateTime = inputFormat.parse(inputDate);

  // Define the output format (yyyy-MM-dd)
  DateFormat outputFormat = DateFormat("yyyy-MM-dd");

  // Convert and return the formatted date
  return outputFormat.format(dateTime);
}
