import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../dashboard_screen.dart';
import '../../utils/constants.dart';

class DialogHelper {
  static void showErrorDialog(
      BuildContext context,
      String title,
      String message,
      ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: gWhiteColor,
        title: SelectableText(
          title,
          style: TextStyle(
            fontFamily: fontMedium,
            fontSize: 16.dp,
            color: gBlackColor,
          ),
        ),
        content: SelectableText(
          message,
          style: TextStyle(
            fontFamily: fontBook,
            fontSize: 15.dp,
            color: gBlackColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (title == "Success") {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const DashboardScreen(index: 2, tapIndex: 1),
                  ),
                );
              } else {
                Navigator.pop(context);
              }
            },
            child: SelectableText(
              "OK",
              style: TextStyle(
                fontFamily: fontBook,
                fontSize: 15.dp,
                color: gBlackColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
