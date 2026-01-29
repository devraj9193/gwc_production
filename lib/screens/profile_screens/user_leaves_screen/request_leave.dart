import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';

import '../../../common_widget/button/button_widget.dart';
import '../../../controller/providers/user_leave_provider.dart';
import '../../../utils/constants.dart';
import '../../../widgets/common_divider.dart';
import '../purchase_list_screens/create_purchase_request/widgets/custom_date_text_field.dart';

class RequestLeaveDialog extends StatefulWidget {
  final UserLeaveProvider provider;
  const RequestLeaveDialog({Key? key, required this.provider})
      : super(key: key);

  @override
  State<RequestLeaveDialog> createState() => _RequestLeaveDialogState();
}

class _RequestLeaveDialogState extends State<RequestLeaveDialog> {
  final formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return Center(
      // Ensures dialog is centered on web
      child: Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 30.w), // responsive width
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 3.h, horizontal: 2.w),
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Expanded(
                          child: Center(
                            child: SelectableText(
                              'Request Leave',
                              style: TextStyle(
                                fontFamily: fontBold,
                                color: gBlackColor,
                                fontSize: fontSize15,
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            padding: const EdgeInsets.all(1),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: gBlackColor, width: 1),
                            ),
                            child: Icon(
                              Icons.clear,
                              color: gBlackColor,
                              size: 2.5.h,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                      ],
                    ),
                    const CommonDivider(horizontalMargin: 5),
                    buildLabel("Leave Reason"),
                    CustomTextField(
                      controller: widget.provider.leaveReasonController,
                      borderType: TextFieldBorderType.full,
                      hintText: "Leave Reason",
                      keyboardType: TextInputType.text,
                      textInputAction: TextInputAction.next,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Leave Reason is required';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 1.h),
                    buildLabel("Leave Start Date"),
                    CustomTextField(
                      borderType: TextFieldBorderType.full,
                      controller: widget.provider.leaveStartDateController,
                      hintText: 'dd/mm/yyyy',
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please Select a Start Date';
                        }
                        return null;
                      },
                      onTap: () {
                        widget.provider.pickStartDate(context);
                      },
                      suffixIcon: Icons.calendar_today,
                    ),
                    SizedBox(height: 1.h),
                    buildLabel("Leave End Date"),
                    CustomTextField(
                      borderType: TextFieldBorderType.full,
                      controller: widget.provider.leaveEndDateController,
                      hintText: 'dd/mm/yyyy',
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please Select a End Date';
                        }
                        return null;
                      },
                      onTap: () async {
                        widget.provider.pickEndDate(context);
                      },
                      suffixIcon: Icons.calendar_today,
                    ),
                    SizedBox(height: 1.h),
                    buildLabel("Full/Half Day"),
                    Row(
                      children: [
                        Radio<String>(
                          value: 'Full Day',
                          groupValue: widget.provider.leaveType,
                          activeColor: gSecondaryColor,
                          onChanged: (val) =>
                              setState(() => widget.provider.leaveType = val!),
                        ),
                        SelectableText(
                          'Full Day',
                          style: TextStyle(
                            color: gBlackColor,
                            fontFamily: widget.provider.leaveType == 'Full Day'
                                ? fontMedium
                                : fontBook,
                          ),
                        ),
                        SizedBox(width: 1.w), // spacing between the two options
                        Radio<String>(
                          value: 'Half Day',
                          groupValue: widget.provider.leaveType,
                          activeColor: gSecondaryColor,
                          onChanged: (val) =>
                              setState(() => widget.provider.leaveType = val!),
                        ),
                        SelectableText(
                          'Half Day',
                          style: TextStyle(
                            color: gBlackColor,
                            fontFamily: widget.provider.leaveType == 'Half Day'
                                ? fontMedium
                                : fontBook,
                          ),
                        ),
                      ],
                    ),
                    if (widget.provider.leaveType == 'Half Day') ...[
                      buildLabel("Leave Start Time"),
                      CustomTextField(
                        borderType: TextFieldBorderType.full,
                        controller: widget.provider.leaveStartTimeController,
                        hintText: '--:-- --',
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please Select a Start Time';
                          }
                          return null;
                        },
                        onTap: () async {
                          widget.provider.pickStartTime(context);
                        },
                        suffixIcon: Icons.access_time,
                      ),
                      SizedBox(height: 1.h),
                      buildLabel("Leave End Time"),
                      CustomTextField(
                        borderType: TextFieldBorderType.full,
                        controller: widget.provider.leaveEndTimeController,
                        hintText: '--:-- --',
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Please Select a End Time';
                          }
                          return null;
                        },
                        onTap: () async {
                          widget.provider.pickEndTime(context);
                        },
                        suffixIcon: Icons.access_time,
                      ),
                    ],
                    SizedBox(height: 3.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        ButtonWidget(
                          text: "Close",
                          onPressed: () => Navigator.pop(context),
                          isLoading: false,
                          // buttonWidth:
                          //     MediaQuery.of(context).size.shortestSide < 600
                          //         ? 15.w
                          //         : 7.w,
                          radius: 8,
                          color: gGreyColor,
                        ),
                        SizedBox(width: 1.w),
                        ButtonWidget(
                          text: "Submit Request",
                          onPressed: widget.provider.isSubmitting
                              ? () {}
                              : () {
                                  if (formKey.currentState!.validate()) {
                                    widget.provider.submitLeaveRequest(context);
                                  }
                                },
                          isLoading: widget.provider.isSubmitting,
                          // buttonWidth:
                          //     MediaQuery.of(context).size.shortestSide < 600
                          //         ? 15.w
                          //         : 10.w,
                          radius: 8,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildLabel(String text,
      {bool isRequired = false,
      Color clr = gBlackColor,
      double wid = 0,
      double height = 10}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: height, horizontal: wid),
      child: RichText(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: clr,
            fontFamily: fontMedium,
            fontSize: fontSize13,
          ),
          children: isRequired
              ? [
                  const TextSpan(
                    text: ' *',
                    style: TextStyle(color: gSecondaryColor),
                  )
                ]
              : [],
        ),
      ),
    );
  }

  String formatTimeOfDay(TimeOfDay? time) {
    if (time == null) return '';
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('hh:mm a').format(dt);
  }
}
