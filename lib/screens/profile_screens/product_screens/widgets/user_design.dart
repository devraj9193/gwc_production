import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:image_network/image_network.dart';

import '../../../../utils/constants.dart';

class UserDesign extends StatefulWidget {
  const UserDesign({super.key});

  @override
  State<UserDesign> createState() => _UserDesignState();
}

class _UserDesignState extends State<UserDesign> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 6.h,
          left: 2.w,
          width: 25.w,   // your required width
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: gWhiteColor,
              borderRadius: BorderRadius.circular(40),
              border: Border.all(
                color: lightTextColor.withOpacity(0.2),
                width: 0.9,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 10.h),

                Text(
                  "Indian Spice Mix",
                  style: TextStyle(
                    fontSize: fontSize15,
                    fontFamily: fontMedium,
                    color: gBlackColor,
                  ),
                ),
                SizedBox(height: 2.h),

                Text(
                  '• Possess digestive enzymes that aid in the breakdown of food.',
                  style: TextStyle(
                    fontFamily: fontBook,
                    fontSize: fontSize12,
                    height: 1.5,
                    color: gBlackColor,
                  ),
                ),
                Text(
                  '• It can soothe gastrointestinal irritation.',
                  style: TextStyle(
                    fontFamily: fontBook,
                    fontSize: fontSize12,
                    height: 1.5,
                    color: gBlackColor,
                  ),
                ),
                Text(
                  '• It helps improve nutrient absorption in the gut.',
                  style: TextStyle(
                    fontFamily: fontBook,
                    fontSize: fontSize12,
                    height: 1.5,
                    color: gBlackColor,
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0.h,
          left: 0,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: gPrimaryColor,
              boxShadow: [
                BoxShadow(
                  color: gBlackColor.withOpacity(0.1),
                  offset: const Offset(2, 5),
                  blurRadius: 5,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 7.h,
              backgroundColor: Colors.grey.shade200,
              child: ClipOval(
                child: ImageNetwork(
                  image: '',
                  width: 2 * 7.h,
                  height: 2 * 7.h,
                  fitWeb: BoxFitWeb.cover,
                  onLoading: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  onError: const Image(
                    image: AssetImage("assets/images/meal_placeholder.png"),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
