import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../controller/model/procurement_models/dl_model.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/table_widgets/cell_widget.dart';
import '../../../widgets/table_widgets/common_table.dart';

class ItemsPopup extends StatefulWidget {
  final List<Items> order;
  const ItemsPopup({super.key, required this.order});

  @override
  State<ItemsPopup> createState() => _ItemsPopupState();
}

class _ItemsPopupState extends State<ItemsPopup> {
  final double rowHeight = 60;

  @override
  Widget build(BuildContext context) {
    final items = widget.order;

    if (items.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text("No Items Available")),
      );
    }

    final tableHeight = (items.length * rowHeight) + rowHeight;

    return SizedBox(
      height: tableHeight.clamp(0, 400).toDouble(),
      child: Padding(
        padding: EdgeInsets.only(bottom: 2.h),
        child: Center(
          child: IntrinsicWidth(
            child: CommonTable(
              headerColor: gSecondaryColor.withAlpha(
                AlphaHelper.fromOpacity(0.1),
              ),
              headers: const [
                "Item",
                "Order Quantity",
                "Received Quantity",
                "Unit",
              ],
              columnWidths: const [
                300,
                160,
                160,
                150,
              ],
              rows: items.map((item) {
                return [
                  CellWidget(text: item.name ?? ''),
                  CellWidget(text: item.quantity ?? ''),
                  CellWidget(text: item.receivedQty ?? ''),
                  CellWidget(text: item.unit ?? ''),
                ];
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}
