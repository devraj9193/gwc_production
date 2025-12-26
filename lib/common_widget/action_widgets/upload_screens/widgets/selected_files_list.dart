import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../../controller/providers/file_upload_provider.dart';
import '../../../../utils/common_screen_widget.dart';
import '../../../../utils/constants.dart';

class SelectedFilesList extends StatelessWidget {
  final FileUploadProvider provider;

  const SelectedFilesList({Key? key, required this.provider}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Files:",
            style: ProfileScreenText().headingText(),
          ),
          SizedBox(height: 1.h),
          ListView.builder(
            itemCount: provider.medicalRecords.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final PlatformFile file = provider.medicalRecords[index];
              return buildRecordList(file, index: index);
            },
          ),
        ],
      ),
    );
  }

  buildRecordList(PlatformFile filename, {int? index}) {
    return ListTile(
      leading: Icon(Icons.description, size: 3.h, color: gBlackColor),
      title: Text(
        filename.name,
        textAlign: TextAlign.start,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontFamily: fontBold,
          fontSize: 11.dp,
        ),
      ),
      trailing: GestureDetector(
          onTap: () {
            provider.removeMedicalRecordAt(index!);
          },

          // onTap: () {
          //   provider.medicalRecords.removeAt(index!);
          //   provider.notifyListeners();
          //   // item.removeAt(index);
          //   // _finalFiles.removeAt(index);
          // },
          child: const Icon(
            Icons.delete_outline_outlined,
            color: gMainColor,
          )),
    );
  }

}
