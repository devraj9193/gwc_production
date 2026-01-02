import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/constants.dart';
import 'package:intl/intl.dart';

import '../../../controller/model/custom_orders_temp_models/get_custom_orders_temp_model.dart';
import '../../../utils/app_config.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/common_divider.dart';
import 'order_time_line.dart';

// 🔹 PUBLIC FUNCTION (USE THIS EVERYWHERE)
void showPreviousOrdersPopup(
    BuildContext context, {
      required List<PreviousOrders> orders,
      required String title,
    }) {
  if (orders.isEmpty) return;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => CommonDialog(
      title: title,
      width: 70,
      content: _PreviousOrdersList(orders: orders),
    ),
  );
}

// ──────────────────────────────────────────────
// INTERNAL LIST WIDGET
class _PreviousOrdersList extends StatelessWidget {
  final List<PreviousOrders> orders;

  const _PreviousOrdersList({required this.orders});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.only(bottom: 2.h),
      shrinkWrap: true,
      itemCount: orders.length,
      itemBuilder: (_, index) {
        return _PreviousOrderCard(data: orders[index]);
      },
    );
  }
}

// ──────────────────────────────────────────────
// INTERNAL CARD WIDGET
class _PreviousOrderCard extends StatelessWidget {
  final PreviousOrders data;

  const _PreviousOrderCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: gWhiteColor,
      elevation: 1,
      shadowColor: gBlackColor.withAlpha(
        AlphaHelper.fromOpacity(0.5),
      ),
      margin: EdgeInsets.only(left: 1.5.w, right: 1.5.w, bottom: 1.5.h),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(
          color: gGreyColor.withAlpha(
            AlphaHelper.fromOpacity(0.1),
          ),
          width: 1,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Item Name
            Text(
              data.itemName ?? '-',
              style: AllListText().subHeadingText(
                clr: gSecondaryColor,
              ),
            ),

            if (hasValue(data.courierPartner))
              _keyValueRow(
                "Courier Partner",
                data.courierPartner!,
              ),

            if (hasValue(data.awbNumber))
              _awbRow(context, data.awbNumber!),

            const CommonDivider(),
            SizedBox(height: 0.5.h),

            // Timeline
            OrderTimeline(
              createdAt: data.createdAt,
              approvedDate: data.approvedDate,
              packedDate: data.packedDate,
              dispatchedDate: data.dispatchedDate,
            ),
          ],
        ),
      ),
    );
  }

  // ──────────────────────────────────────────────
  Widget _keyValueRow(String label, String value) {
    return Row(
      children: [
        Text(
          "$label: ",
          style: AllListText().otherText(),
        ),
        Text(
          value,
          style: AllListText().subHeadingText(),
        ),
      ],
    );
  }

  Widget _awbRow(BuildContext context, String awb) {
    return Row(
      children: [
        Text(
          "Awb Number: ",
          style: AllListText().otherText(),
        ),
        Text(
          awb,
          style: AllListText().subHeadingText(),
        ),
        SizedBox(width: 0.5.w),
        GestureDetector(
          onTap: () {
            Clipboard.setData(
              ClipboardData(text: awb),
            );
            AppConfig().showSnackbar(
              context,
              "AWB Number Copied",
            );
          },
          child: Icon(
            Icons.copy_sharp,
            size: 2.h,
            color: gHintTextColor,
          ),
        ),
      ],
    );
  }
}
