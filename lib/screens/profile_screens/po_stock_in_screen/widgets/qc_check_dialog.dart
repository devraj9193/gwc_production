import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/constants.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:provider/provider.dart';

import '../../../../controller/providers/po_provider.dart';
import '../../purchase_list_screens/create_purchase_request/widgets/common_drop_down.dart';
import '../../purchase_list_screens/create_purchase_request/widgets/custom_date_text_field.dart';

void showQcTableDialog(BuildContext context) {
  final provider = Provider.of<POProvider>(context, listen: false);

  Future<void> pickFile(Function(File) onPicked) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      onPicked(File(result.files.single.path!));
    }
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: provider.qcDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      provider.setQcDate(picked);
    }
  }

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      contentPadding: EdgeInsets.zero,
      backgroundColor: gWhiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5), // 👈 Your custom radius
      ),
      content: Consumer<POProvider>(
        builder: (context, p, _) => SizedBox(
          width: 70.w,
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "QC Check Details (PO #FEM25PO0009)",
                      style: TextStyle(
                        fontFamily: fontMedium,
                        fontSize: fontSize15,
                        color: gBlackColor,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      icon: Icon(
                        Icons.close,
                        color: gBlackColor,
                        size: 3.h,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                Table(
                  defaultVerticalAlignment: TableCellVerticalAlignment
                      .top, // All cells default to top
                  columnWidths: {
                    0: FixedColumnWidth(12.w),
                    1: FixedColumnWidth(15.w),
                    2: FixedColumnWidth(5.w),
                    3: FixedColumnWidth(6.w),
                    4: FixedColumnWidth(18.w),
                    5: FixedColumnWidth(7.w),
                  },
                  border: TableBorder.all(color: Colors.grey.shade300),
                  children: [
                    tableHeader(),
                    _tableRow(
                      label: "Rotten or Defective %",
                      input: CustomTextField(
                        controller: TextEditingController(text: p.rottenValue)
                          ..selection = TextSelection.fromPosition(
                            TextPosition(offset: p.rottenValue.length),
                          ),
                        borderType: TextFieldBorderType.full,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        borderColor: gGreyColor.withOpacity(0.3),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Purpose/Notes is required';
                          }
                          return null;
                        },
                        onChanged: (val) {
                          p.setRotten(
                              val); // 👈 Make sure this updates and notifies listeners
                        },
                      ),
                      unit: "%",
                      type: "FSSAI",
                      statusWidget: statusBadge(
                        p.rottenValue.trim() == "5" ? "Red" : "Green",
                        color: p.rottenValue.trim() == "5"
                            ? Colors.red
                            : gPrimaryColor,
                      ),
                    ),
                    _tableRow(
                      label: "Ripeness",
                      input: CommonDropdown(
                        label: 'Select Ripeness',
                        value: p.ripeness,
                        priority: const [
                          "Unripe",
                          "Semi-ripe",
                          "Ripe",
                          "Overripe"
                        ],
                        isFullBorder: true,
                        borderColor: gGreyColor.withOpacity(0.3),
                        showCheckIcon: false,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please Select a Ripeness';
                          }
                          return null;
                        },
                        onChanged: (val) {
                          if (val != null) {
                            p.setRipeness(val); // ✅ Call the method with value
                          }
                        },
                      ),
                      statusWidget: statusBadge(
                          p.ripeness == "Overripe" ? "Red" : "Green",
                          color: p.ripeness == "Overripe"
                              ? Colors.red
                              : gPrimaryColor),
                    ),
                    _tableRow(
                      label: "Bruises or Injury",
                      input: CommonDropdown(
                        label: 'Select Bruises',
                        value: p.bruises,
                        priority: const ["None", "Minor", "Major"],
                        isFullBorder: true,
                        borderColor: gGreyColor.withOpacity(0.3),
                        showCheckIcon: false,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please Select a Bruises';
                          }
                          return null;
                        },
                        onChanged: (val) {
                          if (val != null) {
                            p.setBruises(val); // ✅ Call the method with value
                          }
                        },
                      ),
                      fileUpload: fileUpload(
                        file: p.fileBruises,
                        onPick: () => pickFile(p.setFileBruises),
                        enabled: p.bruises == "Major",
                      ),
                      statusWidget: statusBadge(
                          p.bruises == "Major" ? "Red" : "Green",
                          color: p.bruises == "Major"
                              ? Colors.red
                              : gPrimaryColor),
                    ),
                    _tableRow(
                      label: "Pest / Maggot Presence",
                      input: CommonDropdown(
                        label: 'Select Presence',
                        value: p.pestPresence,
                        priority: const ["Absent", "Present"],
                        isFullBorder: true,
                        borderColor: gGreyColor.withOpacity(0.3),
                        showCheckIcon: false,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please Select a resence';
                          }
                          return null;
                        },
                        onChanged: (val) {
                          if (val != null) {
                            p.setPestPresence(
                                val); // ✅ Call the method with value
                          }
                        },
                      ),
                      fileUpload: fileUpload(
                        file: p.filePest,
                        onPick: () => pickFile(p.setFilePest),
                        enabled: p.pestPresence == "Present",
                      ),
                      statusWidget: statusBadge(
                          p.pestPresence == "Present" ? "Red" : "Green",
                          color: p.pestPresence == "Present"
                              ? Colors.red
                              : gPrimaryColor),
                    ),
                    _tableRow(
                      label: "Smell / Freshness",
                      input: CommonDropdown(
                        label: 'Select Smell',
                        value: p.smell,
                        priority: const ["Fresh", "Sour", "Foul", "No Smell"],
                        isFullBorder: true,
                        borderColor: gGreyColor.withOpacity(0.3),
                        showCheckIcon: false,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please Select a Smell';
                          }
                          return null;
                        },
                        onChanged: (val) {
                          if (val != null) {
                            p.setSmell(val); // ✅ Call the method with value
                          }
                        },
                      ),
                      fileUpload: fileUpload(
                        file: p.fileSmell,
                        onPick: () => pickFile(p.setFileSmell),
                        enabled: p.smell == "Foul",
                      ),
                      statusWidget: statusBadge(
                          p.smell == "Foul" ? "Red" : "Green",
                          color:
                              p.smell == "Foul" ? Colors.red : gPrimaryColor),
                    ),
                    _tableRow(
                      label: "QC Person Name",
                      input: CustomTextField(
                        controller: TextEditingController(text: "TEST"),
                        borderType: TextFieldBorderType.full,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        borderColor: gGreyColor.withOpacity(0.3),
                        // height: 5.h,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'QC Person is required';
                          }
                          return null;
                        },
                      ),
                    ),
                    _tableRow(
                      label: "Date of QC",
                      input: CustomTextField(
                        controller: TextEditingController(
                          text: p.qcDate != null
                              ? "${p.qcDate!.day.toString().padLeft(2, '0')}/${p.qcDate!.month.toString().padLeft(2, '0')}/${p.qcDate!.year}"
                              : "",
                        ),
                        hintText: 'dd/mm/yyyy',
                        borderType: TextFieldBorderType.full,
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please Select a Required By Date';
                          }
                          return null;
                        },
                        onTap: ()async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: provider.qcDate ?? DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            provider.setQcDate(picked);
                          }
                        },
                        suffixIcon: Icons.calendar_today,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                ButtonWidget(
                  text: 'Submit',
                  onPressed: () {
                    final json = jsonEncode(p.toJson());
                    print("QC DATA JSON: $json");

                    // TODO: send to API here
                    Navigator.pop(context);
                  },
                  isLoading: false,
                  radius: 8,
                  // buttonWidth: MediaQuery.of(context).size.shortestSide < 600
                  //     ? 15.w
                  //     : 7.w,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

TableRow tableHeader() {
  return TableRow(
    decoration: BoxDecoration(color: Colors.grey.shade200),
    children: [
      TableCell(
        verticalAlignment: TableCellVerticalAlignment.bottom,
        child: cell("QC Name", isHeader: true),
      ),
      TableCell(
        verticalAlignment: TableCellVerticalAlignment.bottom,
        child: cell("QC Value", isHeader: true),
      ),
      TableCell(
        verticalAlignment: TableCellVerticalAlignment.bottom,
        child: cell("QC Unit", isHeader: true),
      ),
      TableCell(
        verticalAlignment: TableCellVerticalAlignment.bottom,
        child: cell("QC Type", isHeader: true),
      ),
      TableCell(
        verticalAlignment: TableCellVerticalAlignment.bottom,
        child: cell("File Upload", isHeader: true),
      ),
      TableCell(
        verticalAlignment: TableCellVerticalAlignment.bottom,
        child: cell("QC Status", isHeader: true),
      ),
      // cell("QC Name", isHeader: true),
      // cell("QC Value", isHeader: true),
      // cell("QC Unit", isHeader: true),
      // cell("QC Type", isHeader: true),
      // cell("File Upload", isHeader: true),
      // cell("QC Status", isHeader: true),
    ],
  );
}

TableRow _tableRow({
  required String label,
  required Widget input,
  String unit = "-",
  String type = "Internal",
  Widget? fileUpload,
  Widget? statusWidget,
}) {
  return TableRow(
    children: [
      cell(label),
      cell(input),
      cell(unit),
      cell(type),
      cell(fileUpload ?? const SizedBox()),
      cell(statusWidget ?? statusBadge("Green")),
    ],
  );
}

Widget cell(dynamic child, {bool isHeader = false}) {
  return Padding(
    padding: const EdgeInsets.all(8),
    child: child is String
        ? Align(
            alignment: Alignment.topLeft,
            child: Text(
              child,
              style: TextStyle(
                fontFamily: fontMedium,
                color: isHeader ? gHintTextColor : gBlackColor,
                fontSize: isHeader ? fontSize15 : fontSize13,
              ),
            ),
          )
        : child,
  );
}

Widget _dropdown({
  required List<String> items,
  required String value,
  required Function(String) onChanged,
}) {
  return DropdownButton<String>(
    isExpanded: true,
    value: value,
    underline: SizedBox(),
    items:
        items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
    onChanged: (value) {
      if (value != null) onChanged(value);
    },
  );
}

Widget fileUpload({
  required File? file,
  required VoidCallback onPick,
  required bool enabled,
}) {
  return Row(
    children: [
      ElevatedButton(
        onPressed: enabled ? onPick : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: enabled ? null : Colors.grey,
          padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h), // 👈 Padding
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8), // 👈 Border Radius
          ),
        ),
        child: Text(
          "Choose File",
          style: TextStyle(
            fontFamily: fontBook,
            fontSize: fontSize11,
          ),
        ),
      ),
      SizedBox(width: 0.5.w),
      Expanded(
        child: Text(
          file != null ? file.path.split('/').last : "No file chosen",
          style: TextStyle(
            color: enabled ? gBlackColor : gGreyColor,
            fontFamily: file != null ? fontMedium : fontBook,
            fontSize: fontSize12,
          ),
        ),
      ),
    ],
  );
}

Widget statusBadge(String label, {Color color = gPrimaryColor}) {
  return Align(
    alignment: Alignment.centerLeft,
    child: Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Text(
        label,
        style: TextStyle(
          color: gWhiteColor,
          fontFamily: fontBook,
          fontSize: fontSize10,
        ),
      ),
    ),
  );
}
