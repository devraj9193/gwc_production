import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/widgets/loading_indicator.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/button/button_widget.dart';
import '../../../controller/providers/leave_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import '../../../widgets/text_field_widgets/custom_date_text_field.dart';
import '../../../widgets/text_field_widgets/text_field_title.dart';

class RequestLeaveDialog extends StatefulWidget {
  const RequestLeaveDialog({super.key});

  @override
  State<RequestLeaveDialog> createState() => _RequestLeaveDialogState();
}

class _RequestLeaveDialogState extends State<RequestLeaveDialog> {
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LeaveProvider>().fetchUserList(context);
    });
  }

  List<String> users = ["Maheshwari", "Menaka", "Saraswathi", "Nagalakshmi"];

  List<String> leave = ["Sick Leave", "Earned Leave", "Comp off","Casual Leave"];

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return Consumer<LeaveProvider>(
      builder: (context, provider, _) => Center(
        // Ensures dialog is centered on web
        child: Dialog(
          backgroundColor: gWhiteColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxWidth: responsive.isDesktop ? 40.w : double.maxFinite),
            child: Column(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24)),
                    gradient: LinearGradient(
                      colors: [
                        Color(0xffF5000D),
                        Color(0xffFF8C00),
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                  ),
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 3.h),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(20),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.add,
                            color: gWhiteColor,
                            size: 3.h,
                          ),
                        ),
                        SizedBox(width: 1.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Create Leave Application",
                                style: TextStyle(
                                  color: gWhiteColor,
                                  fontSize: fontSize14,
                                  fontFamily: fontBold,
                                ),
                              ),
                              SizedBox(height: .3.h),
                              Text(
                                "Request secure allocation from your remaining credits",
                                style: TextStyle(
                                  color: gWhiteColor.withAlpha(220),
                                  fontSize: fontSize11,
                                  fontFamily: fontBook,
                                ),
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(35),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              color: gWhiteColor,
                              size: 3.h,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child:  provider.isLoading(LeaveType.getUsers)
                      ? const LoadingIndicator() :  SingleChildScrollView(
                    padding:
                        EdgeInsets.symmetric(vertical: 2.h, horizontal: 2.w),
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LabelWidget(
                            text: 'User',
                            isRequired: true,
                            child: CommonDropdown(
                              label: "Select User",
                              isFullBorder: true,
                              showCheckIcon: false,
                              contentPaddingHeight: 1.7,
                              radius: 12,
                              fillColor: gBgColor,
                              prefixIcon: Icons.person_outline,
                              fullWidth: double.maxFinite,
                              value: provider.selectedUser?.userName,
                              onChanged: (val) {
                                final selected = provider.usersList.firstWhere(
                                      (e) => e.userName == val,
                                );

                                provider.selectUser(selected);
                              },
                              priority: provider.usersList
                                  .map((e) => e.userName ?? '')
                                  .toList(),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Please Select a User';
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(height: 2.h),
                          LabelWidget(
                            text: 'Leave Type',
                            isRequired: true,
                            child: CommonDropdown(
                              label: "Select Leave Type",
                              isFullBorder: true,
                              showCheckIcon: false,
                              contentPaddingHeight: 1.7,
                              radius: 12,
                              fillColor: gBgColor,
                              prefixIcon: Icons.work_outline,
                              fullWidth: double.maxFinite,
                              value: provider.selectedLeaveMode,
                              onChanged: (val) {
                                provider.selectLeaveMode(val!);
                              },
                              priority: leave,
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Please select a leave type';
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(height: 2.h),
                          LabelWidget(
                            text: 'Leave Reason',
                            isRequired: true,
                            child: CustomTextField(
                              controller: provider.leaveReasonController,
                              borderType: TextFieldBorderType.full,
                              hintText: "Leave Reason",
                              contentPaddingHeight: 2,
                              radius: 12,
                              prefixIcon: Icons.edit_note_outlined,
                              fillColor: gBgColor,
                              keyboardType: TextInputType.text,
                              textInputAction: TextInputAction.next,
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Leave Reason is required';
                                }
                                return null;
                              },
                            ),
                          ),
                          SizedBox(height: 2.h),
                          LabelWidget(
                            text: 'Leave Start Date',
                            isRequired: true,
                            child: CustomTextField(
                              borderType: TextFieldBorderType.full,
                              contentPaddingHeight: 2,
                              radius: 12,
                              fillColor: gBgColor,
                              prefixIcon: Icons.event_available_outlined,
                              suffixIcon: Icons.calendar_today,
                              controller: provider.leaveStartDateController,
                              hintText: 'yyyy-MM-dd',
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Please Select a Start Date';
                                }
                                return null;
                              },
                              onTap: () {
                                provider.pickStartDate(context);
                              },
                            ),
                          ),
                          SizedBox(height: 2.h),
                          LabelWidget(
                            text: 'Leave End Date',
                            isRequired: true,
                            child: CustomTextField(
                              borderType: TextFieldBorderType.full,
                              contentPaddingHeight: 2,
                              radius: 12,
                              fillColor: gBgColor,
                              prefixIcon: Icons.event_busy_outlined,
                              suffixIcon: Icons.calendar_today,
                              controller: provider.leaveEndDateController,
                              hintText: 'yyyy-MM-dd',
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return 'Please Select a End Date';
                                }
                                return null;
                              },
                              onTap: () async {
                                provider.pickEndDate(context);
                              },
                            ),
                          ),
                          SizedBox(height: 2.h),
                          LabelWidget(
                            text: 'Full/Half Day',
                            isRequired: true,
                            child: Row(
                              children: ['Full Day', 'Half Day'].map((e) {
                                final isSelected = provider.leaveType == e;

                                return Padding(
                                  padding: EdgeInsets.only(right: 3.w),
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () {
                                      provider.updateLeaveType(e);
                                    },
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 0.5.w,
                                        vertical: 0.5.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? gSecondaryColor.withAlpha(15)
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Transform.scale(
                                            scale: 0.85, // smaller radio
                                            child: Radio<String>(
                                              value: e,
                                              groupValue: provider.leaveType,
                                              activeColor: gSecondaryColor,
                                              materialTapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                              visualDensity:
                                                  VisualDensity.compact,
                                              onChanged: (value) {
                                                provider
                                                    .updateLeaveType(value!);
                                              },
                                            ),
                                          ),
                                          SizedBox(width: 0.3.w),
                                          Text(
                                            e,
                                            style: TextStyle(
                                              color: isSelected
                                                  ? gSecondaryColor
                                                  : gBlackColor,
                                              fontSize: fontSize11,
                                              fontFamily: isSelected
                                                  ? fontBold
                                                  : fontBook,
                                            ),
                                          ),
                                          SizedBox(width: 0.5.w),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                          if (provider.leaveType == 'Half Day') ...[
                            SizedBox(height: 2.h),
                            LabelWidget(
                              text: 'Leave Start Time',
                              isRequired: true,
                              child: CustomTextField(
                                borderType: TextFieldBorderType.full,
                                controller: provider.leaveStartTimeController,
                                hintText: '--:-- --',
                                contentPaddingHeight: 2,
                                radius: 12,
                                prefixIcon: Icons.login_outlined,
                                suffixIcon: Icons.access_time,
                                fillColor: gBgColor,
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Please Select a Start Time';
                                  }
                                  return null;
                                },
                                onTap: () async {
                                  provider.pickStartTime(context);
                                },
                              ),
                            ),
                            SizedBox(height: 2.h),
                            LabelWidget(
                              text: 'Leave End Time',
                              isRequired: true,
                              child: CustomTextField(
                                borderType: TextFieldBorderType.full,
                                controller: provider.leaveEndTimeController,
                                hintText: '--:-- --',
                                contentPaddingHeight: 2,
                                radius: 12,
                                prefixIcon: Icons.logout_outlined,
                                suffixIcon: Icons.access_time,
                                fillColor: gBgColor,
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Please Select a End Time';
                                  }
                                  return null;
                                },
                                onTap: () async {
                                  provider.pickEndTime(context);
                                },
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                CommonDivider(verticalMargin: 0, opacity: 80),
                SizedBox(height: 3.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ButtonWidget(
                      text: "Close",
                      onPressed: () => Navigator.pop(context),
                      isLoading: false,
                      radius: 8,
                      color: gGreyColor,
                    ),
                    SizedBox(width: 1.w),
                    ButtonWidget(
                      text: "Submit",
                      onPressed: provider.isLoading(LeaveType.requestLeave)
                          ? () {}
                          : () {
                              if (provider.selectedUser == null) {
                                provider.handleError(
                                    context, "Please select a user");
                                return;
                              }

                              if (formKey.currentState!.validate()) {
                                provider.submitLeaveRequest(context);
                              }
                            },
                      isLoading: provider.isLoading(LeaveType.requestLeave),
                      radius: 8,
                    ),
                    SizedBox(width: 2.w),
                  ],
                ),
                SizedBox(height: 3.h),
              ],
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
