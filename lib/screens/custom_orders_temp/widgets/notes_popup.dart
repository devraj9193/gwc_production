import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/providers/custom_order_temp_providers.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../widgets/text_field_widgets/text_field_title.dart';

class NotesPopup extends StatefulWidget {
  final String id;
  final String name;
  final String note;
  final int tabIndex;
  final String from;
  const NotesPopup(
      {super.key,
        required this.id,
      required this.name,
      required this.note,
      required this.tabIndex,
      required this.from});

  @override
  State<NotesPopup> createState() => _NotesPopupState();
}

class _NotesPopupState extends State<NotesPopup> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController otherController = TextEditingController();

  String? selectedNotes;

  List<String> notes = [
    "Invalid Mobile Number",
    "Invalid Pincode",
    "Amount Refunded",
    'Dispatched',
    'Unassigned',
    'Manually Assigned',
    'Resend Order',
    "Others",
  ];

  @override
  void initState() {
    super.initState();

    final existingNote = widget.note;

    if (existingNote != "null" &&
        existingNote.toLowerCase() != "null" &&
        existingNote.trim().isNotEmpty) {
      // ✅ Check if it's "Others : something"
      if (existingNote.toLowerCase().startsWith("others")) {
        selectedNotes = "Others";

        // split and set text
        final parts = existingNote.split(":");

        if (parts.length > 1) {
          otherController.text = parts.sublist(1).join(":").trim();
        }
      } else {
        // normal matching
        final match = notes.firstWhere(
          (e) => e.toLowerCase() == existingNote.toLowerCase(),
          orElse: () => '',
        );

        if (match.isNotEmpty) {
          selectedNotes = match;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Selector<CustomOrderTempProviders, bool>(
        selector: (_, provider) => provider.isLoading(LoadingType.updateNotes),
        builder: (context, isLoading, _) {
          final provider =
              Provider.of<CustomOrderTempProviders>(context, listen: false);

          return CommonDialog(
            title: widget.name,
            primaryButtonText: "Submit",
            isButtons: true,
            isLoading: isLoading,
            isLabel: true,
            onPrimaryPressed: isLoading
                ? () {}
                : () async {
                    if (!formKey.currentState!.validate()) return;

                    final Map<String, String> details = {
                      "id": widget.id.toString(),
                      "notes": selectedNotes == "Others"
                          ? "Others : ${otherController.text.trim()}"
                          : selectedNotes ?? '',
                    };

                    await provider.updateNotes(
                        context: context,
                        details: details,
                        tabIndex: widget.tabIndex,
                        from: widget.from);
                  },
            content: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LabelWidget(
                    text: "Notes",
                    isRequired: true,
                    child: CommonDropdown(
                      label: 'Select Notes',
                      fullWidth: double.maxFinite,
                      isFullBorder: true,
                      value: selectedNotes,
                      priority: notes,
                      validator: (v) => v == null ? "Select Notes" : null,
                      onChanged: (name) {
                        setState(() {
                          selectedNotes = name;

                          if (selectedNotes != "Others") {
                            otherController.clear();
                          }
                        });
                      },
                    ),
                  ),
                  if (selectedNotes == "Others") ...[
                    SizedBox(height: 2.h),
                    LabelWidget(
                      text: "Enter Notes",
                      isRequired: true,
                      child: CustomTextField(
                        controller: otherController,
                        hintText: "Enter custom note",
                        prefixIcon: Icons.edit_note,
                        keyboardType: TextInputType.text,
                        textInputAction: TextInputAction.next,
                        borderType: TextFieldBorderType.full,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please Enter custom note';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                  SizedBox(height: 3.h),
                ],
              ),
            ),
          );
        });
  }
}
