import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/custom_orders_temp_models/previous_order_model.dart';
import '../../../controller/model/repeat_analysis_model/repeat_analysis_model.dart';
import '../../../controller/providers/custom_order_temp_providers.dart';
import '../../../utils/app_config.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/common_divider.dart';
import '../../../widgets/widgets.dart';
import '../../summary_screens/widgets/custom_order_count.dart';
import 'order_time_line.dart';

/// ──────────────────────────────────────────────
/// PUBLIC FUNCTION (USE EVERYWHERE)
void showPreviousOrdersPopup(
  BuildContext context, {
  required String title,
  required String phone,
  List<PreviousOrders>? previousOrders,
  List<OrderDetails>? orderDetails,
  bool isFromProduct = false,
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => CommonDialog(
      title: title,
      width: 70,
      content: _PreviousOrdersList(
        title: title,
        phone: phone,
        previousOrders: previousOrders,
        orderDetails: orderDetails,
        isFromProduct: isFromProduct,
      ),
    ),
  );
}

/// ──────────────────────────────────────────────
/// INTERNAL LIST WIDGET
class _PreviousOrdersList extends StatelessWidget {
  final String title;
  final String phone;
  final List<PreviousOrders>? previousOrders;
  final List<OrderDetails>? orderDetails;
  final bool isFromProduct;

  const _PreviousOrdersList({
    required this.title,
    required this.phone,
    required this.isFromProduct,
    this.previousOrders,
    this.orderDetails,
  });

  @override
  Widget build(BuildContext context) {
    /// 🔥 PRODUCT TAB → USE OrderDetails
    if (isFromProduct) {
      final list = orderDetails ?? [];
      if (list.isEmpty) return _emptyView();
      return _orderDetailsListView(context, list);
    }

    /// 🔥 ALL TAB → USE PreviousOrders
    if (previousOrders != null) {
      if (previousOrders!.isEmpty) return _emptyView();
      return _previousOrdersListView(context, previousOrders!);
    }

    /// 🔥 FETCH FROM API IF NOT PROVIDED
    return FutureBuilder(
      future: Provider.of<CustomOrderTempProviders>(
        context,
        listen: false,
      ).fetchPreviousOrder(
        context: context,
        phone: phone,
      ),
      builder: (_, __) {
        return Consumer<CustomOrderTempProviders>(
          builder: (_, provider, __) {
            if (provider.isLoading(LoadingType.getPreviousOrder)) {
              return buildCircularIndicator();
            }

            if (provider.previousOrders.isEmpty) {
              return _emptyView();
            }

            return _previousOrdersListView(
              context,
              provider.previousOrders,
            );
          },
        );
      },
    );
  }

  /// ──────────────────────────────────────────────
  /// PREVIOUS ORDERS LIST
  Widget _previousOrdersListView(
    BuildContext context,
    List<PreviousOrders> list,
  ) {
    final itemCounts = buildItemCount(list.map((e) => e.itemName).toList());

    return Column(
      children: [
        if (itemCounts.isNotEmpty) _summaryWrap(itemCounts),
        const CommonDivider(),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.only(bottom: 2.h),
            itemCount: list.length,
            itemBuilder: (_, i) {
              return _PreviousOrderCard(data: list[i]);
            },
          ),
        ),
      ],
    );
  }

  /// ──────────────────────────────────────────────
  /// ORDER DETAILS LIST (PRODUCT TAB)
  Widget _orderDetailsListView(BuildContext context, List<OrderDetails> list) {
    final itemCounts = buildItemCount(list.map((e) => e.itemName).toList());

    return Column(
      children: [
        if (itemCounts.isNotEmpty) _summaryWrap(itemCounts),
        const CommonDivider(),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.only(bottom: 2.h),
            itemCount: list.length,
            itemBuilder: (_, i) {
              return _OrderDetailsCard(
                data: list[i]
              );
            },
          ),
        ),
      ],
    );
  }

  /// ──────────────────────────────────────────────
  Widget _summaryWrap(Map<String, int> itemCounts) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: Wrap(
        spacing: 0.5.w,
        runSpacing: 1.h,
        children: itemCounts.entries.map((e) {
          return SizedBox(
            width: 15.w,
            child: Card(
              color: gWhiteColor,
              elevation: 1,
              shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
                side: BorderSide(
                  color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
                  width: 1,
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 1.w),
                child: Column(
                  children: [
                    SelectableText(
                      e.value.toString(),
                      style: TextStyle(
                        fontFamily: fontMedium,
                        fontSize: fontSize12,
                      ),
                    ),
                    SelectableText(
                      e.key,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: fontBook,
                        fontSize: fontSize10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _emptyView() {
    return Center(
      child: SelectableText(
        'No orders found',
        style: TextStyle(
          fontFamily: fontBook,
          fontSize: fontSize15,
        ),
      ),
    );
  }
}

/// ──────────────────────────────────────────────
/// PREVIOUS ORDER CARD
class _PreviousOrderCard extends StatelessWidget {
  final PreviousOrders data;

  const _PreviousOrderCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return _baseCard(
      context,
      itemName: data.itemName,
      courierPartner: data.courierPartner,
      awbNumber: data.awbNumber,
      createdAt: data.createdAt,
      approvedDate: data.approvedDate,
      packedDate: data.packedDate,
      dispatchedDate: data.dispatchedDate,
    );
  }
}

/// ──────────────────────────────────────────────
/// ORDER DETAILS CARD
class _OrderDetailsCard extends StatelessWidget {
  final OrderDetails data;

  const _OrderDetailsCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return _baseCard(
      context,
      itemName: data.itemName,
      courierPartner: "",
      awbNumber: "",
      createdAt: "",
      approvedDate: "",
      packedDate: "",
      dispatchedDate: data.date,
    );
  }
}

/// ──────────────────────────────────────────────
/// SHARED CARD UI
Widget _baseCard(
  BuildContext context, {
  String? itemName,
  String? courierPartner,
  String? awbNumber,
  String? createdAt,
  String? approvedDate,
  String? packedDate,
  String? dispatchedDate,
}) {
  return Card(
    color: gWhiteColor,
    elevation: 1,
    shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(6),
      side: BorderSide(
        color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
        width: 1,
      ),
    ),
    margin: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 1.h),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            itemName ?? '-',
            style: AllListText().subHeadingText(
              clr: gSecondaryColor,
            ),
          ),
            if (hasValue(courierPartner))
              _keyValueRow("Courier Partner", courierPartner!),
            if (hasValue(awbNumber)) _awbRow(context, awbNumber!),
            const CommonDivider(),
            SizedBox(height: 0.5.h),
            OrderTimeline(
              createdAt: createdAt,
              approvedDate: approvedDate,
              packedDate: packedDate,
              dispatchedDate: dispatchedDate,
            ),

        ],
      ),
    ),
  );
}

/// ──────────────────────────────────────────────
Widget _keyValueRow(String label, String value) {
  return Row(
    children: [
      SelectableText("$label: ", style: AllListText().otherText()),
      Text(value, style: AllListText().subHeadingText()),
    ],
  );
}

Widget _awbRow(BuildContext context, String awb) {
  return Row(
    children: [
      SelectableText("Awb Number: ", style: AllListText().otherText()),
      SelectableText(awb, style: AllListText().subHeadingText()),
      SizedBox(width: 0.5.w),
      GestureDetector(
        onTap: () {
          Clipboard.setData(ClipboardData(text: awb));
          AppConfig().showSnackbar(context, "AWB Number Copied");
        },
        child: Icon(Icons.copy_sharp, size: 2.h),
      ),
    ],
  );
}
