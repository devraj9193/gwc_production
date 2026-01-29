import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../../utils/constants.dart';

class FileUploadBox extends StatelessWidget {
  final VoidCallback onTap;

  const FileUploadBox({Key? key, required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 2.h),
      child: DottedBorder(
        borderType: BorderType.RRect,
        radius: const Radius.circular(12),
        padding: const EdgeInsets.all(6),
        dashPattern: const [8, 4],
        strokeWidth: 2,
        child: ClipRRect(
          borderRadius: const BorderRadius.all(Radius.circular(12)),
          child: SizedBox(
            height: 200,
            width: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.cloud_upload_outlined,
                  size: 10.h,
                  color: gGreyColor,
                ),
                GestureDetector(
                  onTap: onTap,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 5.w),
                    margin: EdgeInsets.only(top: 5.h),
                    decoration: BoxDecoration(
                      color: gSecondaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: SelectableText(
                      "Choose File",
                      style: TextStyle(
                        fontFamily: fontMedium,
                        color: gWhiteColor,
                        fontSize: fontSize13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
