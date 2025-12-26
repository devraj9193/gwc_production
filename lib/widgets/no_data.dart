import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

class NoData extends StatelessWidget {
  const NoData({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Image.asset(
        "assets/images/Group 5295.png",
        height: 40.h,
      ),
    );
  }
}
