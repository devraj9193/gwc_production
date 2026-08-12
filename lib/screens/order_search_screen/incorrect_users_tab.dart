import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/responsive_helper.dart';
import 'package:gwc_shipping_web/widgets/common_card.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../common_widget/button/common_circle_icon_button.dart';
import '../../common_widget/list/group_divider.dart';
import '../../common_widget/list/group_title_row.dart';
import '../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/common_utils.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/common_divider.dart';
import '../custom_orders_temp/widgets/order_time_line.dart';
import '../custom_orders_temp/widgets/previous_order_card.dart';

class IncorrectUsersTab extends StatefulWidget {
  final List<CustomOrdersTempList> item;
  const IncorrectUsersTab({super.key, required this.item});

  @override
  State<IncorrectUsersTab> createState() => _IncorrectUsersTabState();
}

class _IncorrectUsersTabState extends State<IncorrectUsersTab> {
  @override
  Widget build(BuildContext context) {
    final Map<String, List<CustomOrdersTempList>> grouped = {};

    for (var item in widget.item) {
      if (item.approvedDate == null || item.approvedDate == "null") {
        grouped.putIfAbsent("PENDING_APPROVAL", () => []).add(item);
        continue;
      }

      final date = DateTime.tryParse(item.approvedDate!);
      if (date == null) continue;

      final key = DateFormat("dd MMM yyyy").format(date);
      grouped.putIfAbsent(key, () => []).add(item);
    }

    final entries = grouped.entries.toList();

    return ListView.builder(
      itemCount: entries.length,
      padding: EdgeInsets.only(top: 3.h),
      itemBuilder: (context, i) {
        final entry = entries[i];

        final isPending = entry.key == "PENDING_APPROVAL";
        final title = isPending ? "Approval Pending" : entry.key;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DateCountSummaryRow(date: title, count: entry.value.length),
            ...entry.value.map((e) => buildMainView(e)).toList(),
            const CustomGroupDivider(isLastInGroup: true),
            SizedBox(height: 1.h),
          ],
        );
      },
    );
  }

  Widget buildMainView(CustomOrdersTempList data) {
    final isMobile = ResponsiveHelper(context).isMobile;
    return CommonCard(
      elevation: 1,
      margin: EdgeInsets.only(left: 1.5.w, right: 1.5.w, bottom: 1.5.h),
        borderRadius:6,
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 2.w : 1.5.w, vertical: 2.h),

      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText(
                          data.name ?? "",
                          style: AllListText().headingText(),
                        ),
                        SizedBox(width: 0.5.w),
                        if (data.isRepeat == "1")
                          Tooltip(
                            message: "Previous Orders",
                            child: GestureDetector(
                              onTap: () {
                                showPreviousOrdersPopup(
                                  context,
                                  title: data.name ?? '',
                                  phone: data.phone ?? '',
                                );
                              },
                              child: Icon(
                                Icons.history,
                                size: 2.5.h,
                                color: gSecondaryColor,
                              ),
                            ),
                          ),
                      ],
                    ),
                    SelectableText(
                      ItemNameFormatter.format(data.itemName),
                      style:
                          AllListText().subHeadingText(clr: gSecondaryColor),
                    ),
                    SelectableText(
                      "${data.city ?? "-"}, ${data.state ?? "-"} - ${data.pincode}.",
                      style: AllListText().subHeadingText(),
                    ),
                    SelectableText(
                      "${data.phone} | ${data.email}",
                      style: AllListText().subHeadingText(),
                    ),
                    if (data.notes != null &&
                        data.notes!.toLowerCase() != "null" &&
                        data.notes!.trim().isNotEmpty)
                      SelectableText(
                        data.notes!,
                        style:
                            AllListText().subHeadingText(clr: Colors.orange),
                      ),
                  ],
                ),
              ),
              if(isMobile)
              CommonCircleIconButton(
                icon: Icons.call,
                tooltip: "Call",
                onTap:  () async {
                  await makePhoneCall(data.phone ?? '');
                },
              ),
            ],
          ),
          const CommonDivider(),
          OrderTimeline(
            createdAt: data.createdAt,
            approvedDate: data.approvedDate,
            packedDate: data.packedDate,
            dispatchedDate: data.dispatchedDate,
            isPendingList: true,
          ),
        ],
      ),
    );
  }

  String normalizePhone(String phone) {
    return phone.replaceAll(RegExp(r'[^0-9+]'), '');
  }

  Future<void> makePhoneCall(String phone) async {
    final cleaned = normalizePhone(phone);
    final uri = Uri(scheme: 'tel', path: cleaned);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
