import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:lottie/lottie.dart';

import '../../common_widget/button/button_widget.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';

Future<void> handleArchiveAction({
  required BuildContext context,
  required bool archive, // true = archive, false = unarchive
  required String title,
  required String message,
  required Future<bool> Function() apiCall, // return success
  required VoidCallback onSuccess,
}) async {
  /// 1. Confirmation
  final proceed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      title: Icon(
        Icons.info_outline_rounded,
        color: kNumberCircleAmber,
        size: 10.h,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: fontBold,
              fontSize: fontSize16,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: fontMedium,
              fontSize: fontSize13,
              color: gBlackColor.withAlpha(
                AlphaHelper.fromOpacity(0.6),
              ),
            ),
          ),
        ],
      ),
      actions: [
        ButtonWidget(
          text: 'Cancel',
          onPressed: () => Navigator.pop(context, false),
          color: gGreyColor, isLoading: false,
          // buttonWidth: 8.w,
        ),
        ButtonWidget(
          text: 'Yes',
          onPressed: () => Navigator.pop(context, true),
          color: gSecondaryColor, isLoading: false,
          // buttonWidth: 8.w,isLoading: false,
        ),
      ],
    ),
  );

  if (proceed != true) return;

  /// 2. Show LOADING (blocking)
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(
      child: CircularProgressIndicator(),
    ),
  );

  /// 3. API Call
  final success = await apiCall();

  /// 4. Close loading
  Navigator.pop(context);

  if (!success) return;

  /// 5. Success dialog
  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      title: SizedBox(
        height: 10.h,
        child: Lottie.asset("assets/lottie/loading_tick.json"),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            archive ? 'Archived!' : 'Unarchived!',
            style: TextStyle(
              fontFamily: fontBold,
              fontSize: fontSize16,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            archive ? 'Successfully archived' : 'Successfully unarchived',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: fontMedium,
              fontSize: fontSize13,
            ),
          ),
        ],
      ),
      actions: [
        ButtonWidget(
          text: 'OK',
          onPressed: () => Navigator.pop(context),
          color: gPrimaryColor, isLoading: false,
          // buttonWidth: 6.w,isLoading: false,
        ),
      ],
    ),
  );

  /// 6. Update UI
  onSuccess();
}
