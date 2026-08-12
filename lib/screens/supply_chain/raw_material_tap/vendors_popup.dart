import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/supply_chain_models/raw_materials_model.dart';
import '../../../controller/providers/procurement_provider.dart';
import '../../../controller/providers/supply_chain_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/loading_indicator.dart';
import '../../../widgets/table_widgets/cell_widget.dart';
import '../../../widgets/table_widgets/common_table.dart';

class RawMaterialVendorsPopup extends StatefulWidget {
  final SubItems items;
  const RawMaterialVendorsPopup({super.key, required this.items});

  @override
  State<RawMaterialVendorsPopup> createState() =>
      _RawMaterialVendorsPopupState();
}

class _RawMaterialVendorsPopupState extends State<RawMaterialVendorsPopup> {
  final double rowHeight = 56;
  double _calculateTableHeight = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<SupplyChainProvider>(context, listen: false);

      await provider.fetchRawMaterialVendors(
        context,
        widget.items.id.toString(),
      );
      const double headerHeight = 56;
      _calculateTableHeight =
          headerHeight + (provider.rawMaterialVendorsList!.length * rowHeight);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SupplyChainProvider>(
      builder: (context, provider, child) {
        final ordered = provider.rawMaterialVendorsList ?? [];

        if (provider.isLoading(SupplyChainLoadingType.rawMaterialVendors)) {
          return SizedBox(
            height: 40.h,
            child: const Center(child: LoadingIndicator()),
          );
        }

        if (ordered.isEmpty) {
          return SizedBox(
            height: 40.h,
            child: const Center(child: Text("No Vendors found")),
          );
        }
        return Container(
          height: _calculateTableHeight,
          margin: EdgeInsets.only(bottom: 4.h),
          child: purchaseExpandableTable(provider),
        );
      },
    );
  }

  Widget purchaseExpandableTable(SupplyChainProvider provider) {
    return Center(
      child: IntrinsicWidth(
        child: CommonTable(
          headerColor: gSecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
          headers: const [
            "Vendor Name",
            "Price/Unit",
            "Unit",
            "Delivery Days",
            "Shelf Life",
            "MOQ",
            "Action",
          ],
          columnWidths: [
            260,
            140,
            120,
            120,
            120,
            120,
            140,
          ],
          rows: provider.rawMaterialVendorsList!.map((item) {
            return [
              CellWidget(text: item.vendorName ?? ''),
              CellWidget(text: item.pricePerUnit ?? ''),
              CellWidget(text: item.unit),
              CellWidget(text: item.deliveryDays ?? ''),
              CellWidget(text: item.shelfLife ?? ''),
              CellWidget(text: item.moq ?? ''),
              CellWidget(
                showWidget: true,

                isLoading: provider.updatingPrimaryIds
                    .contains(item.mappedId.toString()),

                isPrimary: item.isPrimary == "1",

                onMarkAsPrimary: () async {
                  final newValue = item.isPrimary == "1" ? "0" : "1";

                  final Map<String, String> details = {
                    "id": item.mappedId.toString(),
                    "is_primary": newValue,
                  };

                  await provider.updateRawMaterialVendorPrimary(
                    context: context,
                    details: details,
                    rawMaterialId: item.rawMaterialId.toString(),
                  );
                },

                onCall: () async {
                  final call = Provider.of<ProcurementProvider>(context);
                  call.callVendor(
                    context: context,
                    toNUmber: item.vendorPhone ?? '',
                  );
                },
              ),
            ];
          }).toList(),
          cellColorCondition: (row, col, cell) {
            final item = provider.rawMaterialVendorsList![row];

            if (item.isPrimary == "1") {
              return kNumberCircleGreen; // light green
            }

            return gWhiteColor;
          },
        ),
      ),
    );
  }
}
