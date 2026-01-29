import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/profile_screens/user_leaves_screen/request_leave.dart';
import 'package:provider/provider.dart';

import '../../../controller/providers/user_leave_provider.dart';
import '../../../dashboard_screen.dart';
import '../../../utils/constants.dart';
import '../../../widgets/widgets.dart';

class Leaves extends StatefulWidget {
  const Leaves({Key? key}) : super(key: key);

  @override
  State<Leaves> createState() => _LeavesState();
}

class _LeavesState extends State<Leaves> {
  final formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserLeaveProvider>(context, listen: false).fetchUserLeaves();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<UserLeaveProvider>(context);
    return Scaffold(
      backgroundColor: gWhiteColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            left: 4.w,
            right: 4.w,
            top: 1.h,
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  buildAppBar(
                    () {
                      // context.go('/dash?index=4&tapIndex=0');
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DashboardScreen(
                            index: 5,
                            tapIndex: 0,
                          ),
                        ),
                      );
                      // Navigator.pop(context);
                    },
                    showChild: true,
                    showLogo: false,
                    child: SelectableText(
                      "Leaves",
                      style: TextStyle(
                        color: gBlackColor,
                        fontFamily: fontMedium,
                        fontSize: fontSize15,
                      ),
                    ),
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => RequestLeaveDialog(provider: provider,),
                        );
                      },
                      icon: Icon(
                        Icons.add,
                        color: gSecondaryColor,
                        size: 3.h,
                      ),
                      label: SelectableText(
                        'Request Leave',
                        style: TextStyle(
                          color: gSecondaryColor,
                          fontSize: fontSize13,
                          fontFamily: fontMedium,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: gSecondaryColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                        ),
                        padding: EdgeInsets.symmetric(
                            horizontal: 1.w, vertical: 1.h),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),
              Expanded(
                child: (provider.isLoading)
                    ? Padding(
                        padding: EdgeInsets.symmetric(vertical: 35.h),
                        child: buildCircularIndicator())
                    : LayoutBuilder(
                        builder: (context, constraints) {
                          if (constraints.maxWidth > 600) {
                            return _buildWebTableView(provider);
                          } else {
                            return _buildMobileCardView(provider);
                          }
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Table for Web View
  Widget _buildWebTableView(UserLeaveProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: MediaQuery.of(context).size.width),
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: DataTable(
            columnSpacing: 24.0,
            dataTextStyle: TextStyle(
              fontFamily: fontBook,
              fontSize: fontSize13,
              color: gBlackColor,
            ),
            headingTextStyle: TextStyle(
              fontFamily: fontMedium,
              fontSize: fontSize14,
              color: gBlackColor,
            ),
            columns: const [
              DataColumn(label: SelectableText('Leave Reason')),
              DataColumn(label: SelectableText('Leave Start')),
              DataColumn(label: SelectableText('Leave End')),
              DataColumn(label: SelectableText('Start Time')),
              DataColumn(label: SelectableText('End Time')),
              DataColumn(label: SelectableText('Action')),
            ],
            rows: provider.userLeaves.map((leave) {
              String checkValue(String? val) =>
                  (val == null || val.trim().isEmpty || val.trim().toLowerCase() == 'null') ? '-' : val;

              return DataRow(cells: [
                DataCell(SelectableText(checkValue(leave.reason))),
                DataCell(SelectableText(checkValue(leave.leaveStartDate))),
                DataCell(SelectableText(checkValue(leave.leaveEndDate))),
                DataCell(SelectableText(checkValue(leave.leaveStartTime))),
                DataCell(SelectableText(checkValue(leave.leaveEndTime))),
                DataCell(Row(
                  children: [
                    IconButton(icon: const Icon(Icons.edit), onPressed: () {}),
                    IconButton(icon: const Icon(Icons.delete), onPressed: () {}),
                  ],
                )),
              ]);
            }).toList(),
          ),
        ),
      ),
    );
  }

  // Cards for Mobile View
  Widget _buildMobileCardView(UserLeaveProvider provider) {
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: provider.userLeaves.length,
      itemBuilder: (context, index) {
        final leave = provider.userLeaves[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SelectableText("📅 ${leave.leaveStartDate} - ${leave.leaveEndDate}",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                SelectableText("📝 Reason: ${leave.reason}"),
                const SizedBox(height: 6),
                SelectableText("⏰ Start Time: ${leave.leaveStartTime ?? "-"}"),
                SelectableText("⏰ End Time: ${leave.leaveEndTime ?? "-"}"),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(icon: const Icon(Icons.edit), onPressed: () {}),
                    IconButton(
                        icon: const Icon(Icons.delete), onPressed: () {}),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
