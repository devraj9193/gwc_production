import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/controller/providers/products_provider.dart';
import 'package:provider/provider.dart';

import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/loading_indicator.dart';
import '../../controller/model/product_models/get_raw_item_model.dart';
import '../../controller/model/product_models/products_model.dart';
import '../../widgets/table_widgets/cell_widget.dart';
import '../../widgets/table_widgets/common_table.dart';

class LinkedRawMaterialsPopup extends StatefulWidget {
  final ProductsList items;
  const LinkedRawMaterialsPopup({super.key, required this.items});

  @override
  State<LinkedRawMaterialsPopup> createState() =>
      _LinkedRawMaterialsPopupState();
}

class _LinkedRawMaterialsPopupState extends State<LinkedRawMaterialsPopup> {
  final double rowHeight = 56;
  double calculateProgramTableHeight = 0;
  double calculateRetailTableHeight = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<ProductsProvider>(context, listen: false);

      await provider.fetchProductsRawLink(context, widget.items.id.toString());

      const double headerHeight = 56;
      calculateProgramTableHeight =
          headerHeight + (provider.programRawItems.length * rowHeight);

      calculateRetailTableHeight =
          headerHeight + (provider.retailRawItems.length * rowHeight);

      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductsProvider>(
      builder: (context, provider, child) {

        if (provider.isLoading(ProductsType.getRawLinks)) {
          return SizedBox(
            height: 40.h,
            child: const Center(
              child: LoadingIndicator(),
            ),
          );
        }

        if (provider.programRawItems.isEmpty &&
            provider.retailRawItems.isEmpty) {
          return SizedBox(
            height: 40.h,
            child: const Center(
              child: Text("No Linked Raw Materials found"),
            ),
          );
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              if (provider.programRawItems.isNotEmpty) ...[
                _sectionTitle("Program Raw Materials"),
                const SizedBox(height: 12),
                Container(
                  height: calculateProgramTableHeight,
                  margin: EdgeInsets.only(bottom: 2.h),
                  child: purchaseExpandableTable(provider.programRawItems),
                ),
              ],

              if (provider.retailRawItems.isNotEmpty) ...[
                _sectionTitle("Retail Raw Materials"),
                const SizedBox(height: 12),
                Container(
                  height: calculateRetailTableHeight,
                  margin: EdgeInsets.only(bottom: 4.h),
                  child: purchaseExpandableTable(provider.retailRawItems),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: fontSize14,
        fontFamily: fontBold,
        color: gSecondaryColor,
      ),
    );
  }

  Widget purchaseExpandableTable(List<RawItem> items) {
    return Center(
      child: IntrinsicWidth(
        child: CommonTable(
          headerColor: gSecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
          headers: const [
            "Raw Material",
            "Qty",
            "Unit",
          ],
          columnWidths: const [260, 140, 140],
          rows: items.map((item) {
            return [
              CellWidget(text: item.rawMaterial?.name),
              CellWidget(text: item.rawMaterialQty),
              CellWidget(text: item.rawMaterial?.weightTypeId),
            ];
          }).toList(),
        ),
      ),
    );
  }
}
