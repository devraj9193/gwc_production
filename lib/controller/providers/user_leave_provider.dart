import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/user_leaves_model/get_user_leaves_model.dart';
import '../model/user_leaves_model/submit_leave_request_model.dart';
import '../../utils/app_config.dart';
import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../../utils/shipping_member_storage.dart';

class UserLeaveProvider extends ChangeNotifier {
  bool isLoading = false;
  bool isSubmitting = false;

  final _pref = GwcApi.preferences;

  TextEditingController leaveReasonController = TextEditingController();
  TextEditingController leaveStartDateController = TextEditingController();
  TextEditingController leaveEndDateController = TextEditingController();
  TextEditingController leaveStartTimeController = TextEditingController();
  TextEditingController leaveEndTimeController = TextEditingController();

  String? leaveType;

  List<Leaves> userLeaves = [];

  /// Fetch user leave history
  Future<void> fetchUserLeaves() async {
    isLoading = true;
    notifyListeners();

    try {
      final data = await NetworkService.get(GwcApi.getUserLeavesApiUrl);
      final model = GetUserLeaves.fromJson(data);
      userLeaves = [
        ...(model.statusWise?.pending ?? []),
        ...(model.statusWise?.approved ?? []),
        ...(model.statusWise?.declined ?? []),
      ];
    } catch (e) {
      debugPrint("Fetch Leave Error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  /// Pick Start Date
  Future<void> pickStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      leaveStartDateController.text = DateFormat('dd-MM-yyyy').format(picked);
      notifyListeners();
    }
  }

  /// Pick End Date
  Future<void> pickEndDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      leaveEndDateController.text = DateFormat('dd-MM-yyyy').format(picked);
      notifyListeners();
    }
  }

  /// Pick Start Time
  Future<void> pickStartTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      leaveStartTimeController.text = _formatTimeOfDay(picked);
      notifyListeners();
    }
  }

  /// Pick End Time
  Future<void> pickEndTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      leaveEndTimeController.text = _formatTimeOfDay(picked);
      notifyListeners();
    }
  }

  /// Helper to format time in hh:mm a
  String _formatTimeOfDay(TimeOfDay time) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('hh:mm a').format(dt);
  }

  /// Submit leave request
  Future<void> submitLeaveRequest(BuildContext context) async {
    isSubmitting = true;
    notifyListeners();

    try {
      if (leaveType == null) {
        AppConfig().showSnackbar(context, "Please select Full Day or Half Day",
            isError: true);
        isSubmitting = false;
        notifyListeners();
        return;
      }

      if (leaveReasonController.text.trim().isEmpty ||
          leaveStartDateController.text.trim().isEmpty ||
          leaveEndDateController.text.trim().isEmpty) {
        AppConfig().showSnackbar(context, "Please fill all required fields",
            isError: true);
        isSubmitting = false;
        notifyListeners();
        return;
      }

      if (leaveType == 'Half Day' &&
          (leaveStartTimeController.text.isEmpty ||
              leaveEndTimeController.text.isEmpty)) {
        AppConfig().showSnackbar(context, "Please select Start and End Time",
            isError: true);
        isSubmitting = false;
        notifyListeners();
        return;
      }

      final body = {
        'user_id': _pref?.getString(ShippingMemberStorage.shippingMemberId),
        "role": "shipping",
        "user_name": _pref?.getString(ShippingMemberStorage.shippingMemberName),
        "user_email": _pref?.getString(ShippingMemberStorage.shippingMemberEmail),
        "shift_id": "12",
        "is_user_leave": "1",
        "reason": leaveReasonController.text.trim(),
        "leave_start_date": leaveStartDateController.text.trim(),
        "leave_end_date": leaveEndDateController.text.trim(),
        // "leave_type": leaveType,
        if (leaveType == 'Half Day') ...{
          "leave_start_time": leaveStartTimeController.text.trim(),
          "leave_end_time": leaveEndTimeController.text.trim(),
        }
      };

      final response = await NetworkService.post(
        GwcApi.submitLeaveRequestApiUrl,
        body,
      );

      final model = SubmitLeaveRequestModel.fromJson(response);

       if (model.success == true) {
      await fetchUserLeaves();
      Navigator.pop(context);
      AppConfig().showSnackbar(context, "Leave request submitted successfully",
          isError: false);
      } else {
        AppConfig().showSnackbar(context, model.message ?? "Failed to submit leave", isError: true);
      }
    } catch (e) {
      debugPrint("Submit Leave Error: $e");
      AppConfig().showSnackbar(
          context, "Failed to submit leave: ${e.toString()}",
          isError: true);
    } finally {
      isSubmitting = false;
      notifyListeners();
    }
  }

  /// Clear all input fields (optional helper)
  void clearFields() {
    leaveReasonController.clear();
    leaveStartDateController.clear();
    leaveEndDateController.clear();
    leaveStartTimeController.clear();
    leaveEndTimeController.clear();
    leaveType = null;
    notifyListeners();
  }

  @override
  void dispose() {
    leaveReasonController.dispose();
    leaveStartDateController.dispose();
    leaveEndDateController.dispose();
    leaveStartTimeController.dispose();
    leaveEndTimeController.dispose();
    super.dispose();
  }
}
