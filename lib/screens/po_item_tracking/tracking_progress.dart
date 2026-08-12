import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../controller/model/po_item_tracking_model/po_item_tracking_model.dart';
import '../../utils/constants.dart';
import '../../widgets/no_data.dart';
import '../../widgets/table_widgets/cell_widget.dart';
import '../../widgets/table_widgets/common_table.dart';

class ItemTrackingProgress extends StatefulWidget {
  final List<OrderedItems> ordered;
  final List<DispatchedItems> dispatched;
  final List<ReceivedItems> received;
  final List<QcItems> qc;

  const ItemTrackingProgress({
    super.key,
    required this.ordered,
    required this.dispatched,
    required this.received,
    required this.qc,
  });

  @override
  State<ItemTrackingProgress> createState() => _ItemTrackingProgressState();
}

class _ItemTrackingProgressState extends State<ItemTrackingProgress> {
  final double rowHeight = 60;

  int getCurrentStep(String dispatched, String received, String qc) {
    if (qc != "0") return 3;
    if (received != "0") return 2;
    if (dispatched != "0") return 1;
    return 0;
  }

  Color getStepColor(int index, int activeStep) {
    if (index < activeStep) {
      return gPrimaryColor; // completed
    } else if (index == activeStep) {
      return dashboardTextColor; // active
    } else {
      return lightTextColor; // pending
    }
  }

  int getGlobalStep(List<OrderedItems> items) {
    int maxStep = 0;

    for (var item in items) {
      final dispatchedQty = widget.dispatched
          .firstWhere(
            (e) => e.rawMaterialId == item.rawMaterialId,
        orElse: () => DispatchedItems(),
      )
          .receivedQty ??
          "0";

      final receivedQty = widget.received
          .firstWhere(
            (e) => e.rawMaterialId == item.rawMaterialId,
        orElse: () => ReceivedItems(),
      )
          .receivedQty ??
          "0";

      final qcQty = widget.qc
          .firstWhere(
            (e) => e.rawMaterialId == item.rawMaterialId,
        orElse: () => QcItems(),
      )
          .receivedQty ??
          "0";

      int step = getCurrentStep(dispatchedQty, receivedQty, qcQty);

      if (step > maxStep) {
        maxStep = step;
      }
    }

    return maxStep;
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.ordered;

    if (items.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: NoData()),
      );
    }

    return purchaseExpandableTable();
  }

  Widget purchaseExpandableTable() {
    final items = widget.ordered;

    // Calculate dynamic height
    final tableHeight = (items.length * rowHeight) + rowHeight; // rows + header

    final globalStep = getGlobalStep(items);

    return SizedBox(
      height: tableHeight.clamp(0, 400),
      child: Padding(
        padding: EdgeInsets.only(bottom: 2.h),
        child: IntrinsicWidth(
          child: CommonTable(
            headerColors: [
              gBlackColor,
              getStepColor(0, globalStep),
              getStepColor(1, globalStep),
              getStepColor(2, globalStep),
              getStepColor(3, globalStep),
            ],
            border: true,
            headers: const [
              "📦 Item",
              "🛒 Ordered",
              "🚚 Dispatched",
              "📥 Received",
              "✅ QC",
            ],
            columnWidths: const [
              240,
              120,
              120,
              120,
              120,
            ],
            rows: items.map((item) {

              final dispatchedQty = widget.dispatched
                  .firstWhere(
                    (e) => e.rawMaterialId == item.rawMaterialId,
                orElse: () => DispatchedItems(),
              )
                  .receivedQty ?? "0";

              final receivedQty = widget.received
                  .firstWhere(
                    (e) => e.rawMaterialId == item.rawMaterialId,
                orElse: () => ReceivedItems(),
              )
                  .receivedQty ?? "0";

              final qcQty = widget.qc
                  .firstWhere(
                    (e) => e.rawMaterialId == item.rawMaterialId,
                orElse: () => QcItems(),
              )
                  .receivedQty ?? "0";

              int activeStep = getCurrentStep(dispatchedQty, receivedQty, qcQty);

              return [
                CellWidget(
                  text: item.name ?? '',
                  font: fontMedium,
                ),

                CellWidget(
                  text: item.orderedQty ?? "0",
                  textClr: getStepColor(0, activeStep),font: fontMedium,
                ),

                CellWidget(
                  text: dispatchedQty,
                  textClr: getStepColor(1, activeStep),font: fontMedium,
                ),

                CellWidget(
                  text: receivedQty,
                  textClr: getStepColor(2, activeStep),font: fontMedium,
                ),

                CellWidget(
                  text: qcQty,
                  textClr: getStepColor(3, activeStep),font: fontMedium,
                ),
              ];
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// {
//   int getCurrentStep() {
//     if (widget.qc != "0") return 3;
//     if (widget.received != "0") return 2;
//     if (widget.dispatched != "0") return 1;
//     return 0;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     int activeStep = getCurrentStep();
//
//     return Card(
//       color: gWhiteColor,
//       elevation: 1,
//       shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
//       margin: EdgeInsets.only(bottom: 2.h),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(8),
//         side: BorderSide(
//           color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
//           width: 1,
//         ),
//       ),
//       child: Padding(
//         padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 2.h),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               widget.name,
//               style: TextStyle(
//                 fontSize: fontSize12,
//                 fontFamily: fontMedium,
//                 color: gBlackColor,
//               ),
//             ),
//             EasyStepper(
//               activeStep: activeStep,
//               fitWidth: true,
//               stepShape: StepShape.rRectangle,
//               stepBorderRadius: 12,
//               borderThickness: 2,
//               stepRadius: 20,
//               internalPadding: 10,
//               lineStyle: LineStyle(
//                 lineThickness: 1.5,
//                 lineLength: 100,
//                 finishedLineColor: kNumberCircleGreen,
//                 unreachedLineColor: lightTextColor,
//               ),
//               finishedStepBorderColor: kNumberCircleGreen,
//               finishedStepBackgroundColor: kNumberCircleGreen
//                   .withAlpha(AlphaHelper.fromOpacity(0.1)),
//               activeStepBorderColor: kNumberCircleAmber,
//               activeStepBackgroundColor: kNumberCircleAmber
//                   .withAlpha(AlphaHelper.fromOpacity(0.1)),
//               unreachedStepBorderColor: lightTextColor,
//               unreachedStepBackgroundColor:
//               lightTextColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
//               showLoadingAnimation: false,
//               steps: [
//                 EasyStep(
//                   customStep: stepIcon(
//                     icon: Icons.shopping_cart_outlined,
//                     index: 0,
//                     activeStep: activeStep,
//                   ),
//                   customTitle: stepLabel("Ordered", widget.ordered),
//                 ),
//                 EasyStep(
//                   customStep: stepIcon(
//                     icon: Icons.local_shipping_outlined,
//                     index: 1,
//                     activeStep: activeStep,
//                   ),
//                   customTitle: stepLabel("Dispatched", widget.dispatched),
//                 ),
//                 EasyStep(
//                   customStep: stepIcon(
//                     icon: Icons.inventory_2_outlined,
//                     index: 2,
//                     activeStep: activeStep,
//                   ),
//                   customTitle: stepLabel("Received", widget.received),
//                 ),
//                 EasyStep(
//                   customStep: stepIcon(
//                     icon: Icons.verified_outlined,
//                     index: 3,
//                     activeStep: activeStep,
//                   ),
//                   customTitle: stepLabel("QC", widget.qc),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget stepIcon({
//     required IconData icon,
//     required int index,
//     required int activeStep,
//   }) {
//     Color color;
//
//     if (index < activeStep) {
//       color = kNumberCircleGreen; // completed
//     } else if (index == activeStep) {
//       color = kNumberCircleAmber; // active
//     } else {
//       color = lightTextColor; // pending
//     }
//
//     return Icon(
//       icon,
//       size: 18,
//       color: color,
//     );
//   }
//
//   /// LABEL + QTY
//   Widget stepLabel(String label, String qty) {
//     return Column(
//       children: [
//         const SizedBox(height: 2),
//         Text(
//           label,
//           style: TextStyle(
//             fontSize: fontSize10,
//             fontFamily: fontMedium,
//             color: gHintTextColor,
//           ),
//         ),
//         const SizedBox(height: 2),
//         Text(
//           qty,
//           style: TextStyle(
//             fontSize: fontSize11,
//             fontFamily: fontMedium,
//             color: gBlackColor,
//           ),
//         ),
//       ],
//     );
//   }
// }
