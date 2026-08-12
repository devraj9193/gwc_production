import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/procurement_models/dl_model.dart';
import '../../../controller/providers/procurement_provider.dart';
import '../../../utils/constants.dart';
import '../../../widgets/loading_indicator.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';

class NotesPopupWidget extends StatefulWidget {
  final DlItems notes;

  const NotesPopupWidget({super.key, required this.notes});

  @override
  State<NotesPopupWidget> createState() => _NotesPopupWidgetState();
}

class _NotesPopupWidgetState extends State<NotesPopupWidget> {
  final TextEditingController controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProcurementProvider>(context);

    final notesList = widget.notes.notes ?? [];

    return Column(
      children: [
        /// Notes List
        SizedBox(
          height: 40.h,
          child: notesList.isEmpty
              ? const Center(
                  child: Text(
                    "No notes available",
                    style: TextStyle(color: gGreyColor),
                  ),
                )
              : ListView.builder(
                  itemCount: notesList.length,
                  itemBuilder: (context, index) {
                    final note = notesList[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 1.5.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${note.writtenAt}, ${note.writtenBy}",
                            style: TextStyle(
                              fontSize: fontSize10,
                              color: gGreyColor,
                              fontFamily: fontBook,
                            ),
                          ),
                          SizedBox(height: 0.1.h),
                          Text(
                            note.note ?? "",
                            style: TextStyle(
                              fontSize: fontSize12,
                              color: gBlackColor,
                              fontFamily: fontMedium,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
        Container(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Row(
            children: [
              Container(
                height: 5.h,
                width: 2.w,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(6),
                    bottomLeft: Radius.circular(6),
                  ),
                  border: Border(
                    top: BorderSide(color: borderColor),
                    left: BorderSide(color: borderColor),
                    bottom: BorderSide(color: borderColor),
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.upload_file,
                    color: gBlackColor,
                    size: 2.h,
                  ),
                ),
              ),
              Expanded(
                child: SizedBox(
                  height: 5.h,
                  child: CustomTextField(
                    controller: controller,
                    hintText: "Type your message...",
                    borderType: TextFieldBorderType.full,
                    radius: 0,
                  ),
                ),
              ),
              InkWell(
                onTap: () async {
                  if (controller.text.trim().isEmpty) return;

                  final Map<String, String> details = {
                    "dispatch_id": widget.notes.id?.toString() ?? "",
                    "written_at": DateTime.now().toString(),
                    "note": controller.text.trim(),
                  };

                  await provider.addNotes(
                    context: context,
                    item: widget.notes, // 🔥 pass full item
                    logisticsDetails: details,
                  );

                  controller.clear();
                },
                child: Container(
                  height: 5.h,
                  padding: EdgeInsets.only(left: 1.w, right: 0.8.w),
                  decoration: const BoxDecoration(
                    color: gSecondaryColor,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(6),
                      bottomRight: Radius.circular(6),
                    ),
                    border: Border(
                      top: BorderSide(color: borderColor),
                      right: BorderSide(color: borderColor),
                      bottom: BorderSide(color: borderColor),
                    ),
                  ),
                  child: provider.isLoading(LoadingType.addNotes)
                      ? const LoadingIndicator(color: gWhiteColor)
                      : Center(
                          child: Icon(
                            Icons.send,
                            color: gWhiteColor,
                            size: 2.5.h,
                          ),
                        ),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }
}
