import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../utils/gwc_apis.dart';
import '../../utils/network_service.dart';
import '../model/user_leaves_model/get_user_leaves_model.dart';
import '../model/user_leaves_model/get_user_list_model.dart';
import '../model/user_leaves_model/submit_leave_request_model.dart';

enum LeaveType { getLeaves, getUsers, requestLeave }

class LeaveProvider extends ChangeNotifier {
  static final prefs = GwcApi.preferences;

  final Set<LeaveType> _loadingTypes = {};

  bool isLoading(LeaveType type) {
    return _loadingTypes.contains(type);
  }

  void setLoading(LeaveType type, bool value) {
    value ? _loadingTypes.add(type) : _loadingTypes.remove(type);

    if (hasListeners) {
      notifyListeners();
    }
  }

  /// ERROR
  void handleError(BuildContext context, Object error) {
    GwcApi().showSnackBar(context, "Error: $error", isError: true);
  }

  /// Fetch user leave history
  List<Leaves> userLeaves = [];

  List<Leaves> approvedLeaves = [];

  Future<void> fetchUserLeaves(BuildContext context) async {
    setLoading(LeaveType.getLeaves, true);

    try {
      final data = await NetworkService.get(GwcApi.getUserLeavesApiUrl);

      if (data["success"] == true) {
        final model = GetUserLeaves.fromJson(data);

        approvedLeaves = model.statusWise?.approved ?? [];

        userLeaves = [
          ...(model.statusWise?.pending ?? []),
          ...approvedLeaves,
          ...(model.statusWise?.declined ?? []),
        ];

        userLeaves.sort((a, b) {
          final aDate = DateTime.tryParse(a.createdAt ?? '') ?? DateTime(1970);
          final bDate = DateTime.tryParse(b.createdAt ?? '') ?? DateTime(1970);

          return bDate.compareTo(aDate);
        });

        notifyListeners();
      }
    } catch (e) {
      debugPrint("Fetch Leave Error: $e");
    } finally {
      setLoading(LeaveType.getLeaves, false);
    }
  }

  /// Request Leave
  List<UserList> usersList = [];

  Future<void> fetchUserList(BuildContext context) async {
    setLoading(LeaveType.getUsers, true);

    try {
      final data = await NetworkService.get(GwcApi.getUserListsApiUrl);
      if (data["status"] == true) {
        final model = GetUserListModel.fromJson(data);
        usersList = model.data ?? [];
      }
    } catch (e) {
      debugPrint("Fetch Leave Error: $e");
    } finally {
      setLoading(LeaveType.getUsers, false);
    }
  }

  UserList? selectedUser;

  void selectUser(UserList user) {
    selectedUser = user;
    notifyListeners();
  }
  String? selectedLeaveMode;

  void selectLeaveMode(String mode) {
    selectedLeaveMode = mode;
    notifyListeners();
  }

  TextEditingController leaveReasonController = TextEditingController();
  TextEditingController leaveStartDateController = TextEditingController();
  TextEditingController leaveEndDateController = TextEditingController();
  TextEditingController leaveStartTimeController = TextEditingController();
  TextEditingController leaveEndTimeController = TextEditingController();

  String? leaveType;

  void updateLeaveType(String value) {
    leaveType = value;
    notifyListeners();
  }

  /// Pick Start Date
  Future<void> pickStartDate(BuildContext context) async {
    final today = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: DateTime(today.year - 2),
      lastDate: DateTime(today.year + 2),
    );

    if (picked != null) {
      leaveStartDateController.text = DateFormat('yyyy-MM-dd').format(picked);

      /// Clear end date if start date changes
      leaveEndDateController.clear();

      notifyListeners();
    }
  }

  /// Pick End Date
  Future<void> pickEndDate(BuildContext context) async {
    if (leaveStartDateController.text.isEmpty) {
      handleError(context, "Please select Start Date first");
      return;
    }

    final startDate =
        DateFormat('yyyy-MM-dd').parse(leaveStartDateController.text);

    final picked = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: startDate,
      lastDate: DateTime(startDate.year + 2),
    );

    if (picked != null) {
      leaveEndDateController.text = DateFormat('yyyy-MM-dd').format(picked);

      notifyListeners();
    }
  }

  /// Pick Start Time
  Future<void> pickStartTime(BuildContext context) async {
    final picked =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());

    if (picked != null) {
      leaveStartTimeController.text = _formatTimeOfDay(picked);

      /// Clear end time when start time changes
      leaveEndTimeController.clear();

      notifyListeners();
    }
  }

  /// Pick End Time
  Future<void> pickEndTime(BuildContext context) async {
    if (leaveStartTimeController.text.isEmpty) {
      handleError(context, "Please select Start Time first");
      return;
    }

    final startDateTime =
        DateFormat('hh:mm a').parse(leaveStartTimeController.text);

    final startTime = TimeOfDay(
      hour: startDateTime.hour,
      minute: startDateTime.minute,
    );

    final picked = await showTimePicker(
      context: context,
      initialTime: startTime,
    );

    if (picked != null) {
      final pickedMinutes = picked.hour * 60 + picked.minute;
      final startMinutes = startTime.hour * 60 + startTime.minute;

      if (pickedMinutes < startMinutes) {
        handleError(context, "End Time cannot be earlier than Start Time");
        return;
      }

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

  String convertTo24Hour(String time) {
    try {
      final parsedTime = DateFormat('hh:mm a').parse(time);

      return DateFormat('HH:mm:ss').format(parsedTime);
    } catch (e) {
      return "";
    }
  }

  /// Submit leave request
  Future<void> submitLeaveRequest(BuildContext context) async {
    setLoading(LeaveType.requestLeave, true);

    try {
      if (leaveType == null) {
        handleError(context, "Please select Full Day or Half Day");
        setLoading(LeaveType.requestLeave, false);
        return;
      }

      if (leaveReasonController.text.trim().isEmpty ||
          leaveStartDateController.text.trim().isEmpty ||
          leaveEndDateController.text.trim().isEmpty) {
        handleError(context, "Please fill all required fields");
        setLoading(LeaveType.requestLeave, false);
        return;
      }

      if (leaveType == 'Half Day' &&
          (leaveStartTimeController.text.isEmpty ||
              leaveEndTimeController.text.isEmpty)) {
        handleError(context, "Please select Start and End Time");
        setLoading(LeaveType.requestLeave, false);
        return;
      }

      final body = {
        "user_id": selectedUser?.userId,
        "role": "shipping",
        "reason": leaveReasonController.text.trim(),
        "leave_start_date": leaveStartDateController.text.trim(),
        "leave_end_date": leaveEndDateController.text.trim(),
        "leave_type": selectedLeaveMode,
        "is_user_leave": leaveType == "Full Day" ? 1 : 0,
        if (leaveType == "Half Day") ...{
          "leave_start_time":
              convertTo24Hour(leaveStartTimeController.text.trim()),
          "leave_end_time": convertTo24Hour(leaveEndTimeController.text.trim()),
        }
      };

      final response = await NetworkService.post(
        GwcApi.submitLeaveRequestApiUrl,
        body,
      );

      final model = SubmitLeaveRequestModel.fromJson(response);

      if (model.success == true) {
        clearFields();

        await fetchUserLeaves(context);

        if (!context.mounted) return;

        Navigator.pop(context);

        GwcApi().showSnackBar(context, "Leave request submitted successfully");
      } else {
        handleError(context, model.message ?? "Failed to submit leave");
      }
    } catch (e) {
      handleError(context, "Failed to submit leave: ${e.toString()}");
      debugPrint("Submit Leave Error: $e");
    } finally {
      setLoading(LeaveType.requestLeave, false);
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
    selectedUser = null;
    selectedLeaveMode = null;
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
