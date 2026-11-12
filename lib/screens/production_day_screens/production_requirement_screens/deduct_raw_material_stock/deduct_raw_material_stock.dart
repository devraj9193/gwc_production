import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/production_day_screens/production_requirement_screens/deduct_raw_material_stock/program%20consumption_tab.dart';
import 'package:provider/provider.dart';

import '../../../../controller/model/low_stock_models/get_prod_model.dart';
import '../../../../controller/providers/production_day_provider.dart';
import '../../../../utils/common_screen_widget.dart';
import '../../../../utils/common_utils.dart';
import '../../../../utils/constants.dart';
import '../../../../utils/opacity_to_alpha.dart';
import '../../../../widgets/common_add_edit_new_screen_widget.dart';
import '../../../../widgets/customers_list_widgets.dart';
import '../../../../widgets/loading_indicator.dart';
import 'get_raw_material_stock.dart';

class DeductRawMaterialStock extends StatefulWidget {
  final GetProd product;
  const DeductRawMaterialStock({super.key, required this.product});

  @override
  State<DeductRawMaterialStock> createState() => _DeductRawMaterialStockState();
}

class _DeductRawMaterialStockState extends State<DeductRawMaterialStock>
    with SingleTickerProviderStateMixin {
  final formKey1 = GlobalKey<FormState>();
  final formKey2 = GlobalKey<FormState>();

  TabController? tabController;

  @override
  void initState() {
    super.initState();
    tabController = TabController(initialIndex: 0, length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<ProductionDayProvider>();

      await provider.getRawMaterialStock(context, widget.product.id.toString());

      setState(() {});
    });
  }

  @override
  void dispose() {
    tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductionDayProvider>();

    return CommonAddEditNewScreenWidget(
      title:
          "Raw Material Stock - ${SafeString().formatProdDate(widget.product.prodDate)}",
      isButtons: false,
      child: provider.isLoading(LoadingType.getRawMaterialStock)
          ? Center(child: LoadingIndicator())
          : Column(
              children: [
                TabBar(
                  tabAlignment: TabAlignment.start,
                  controller: tabController,
                  labelColor: tapSelectedColor,
                  unselectedLabelColor:
                      gTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                  isScrollable: true,
                  labelPadding: EdgeInsets.only(
                      left: 1.5.w, right: 3.w, top: 1.h, bottom: 1.h),
                  labelStyle: TabBarText(context).selectedText(),
                  unselectedLabelStyle: TabBarText(context).unSelectedText(),
                  indicatorColor: tapIndicatorColor,
                  tabs: [
                    buildTapCount("Deduct Raw Material Stock", 0),
                    buildTapCount("Raw Material Stock", 0),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: tabController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      ProgramConsumptionTab(product: widget.product),
                      GetRawMaterialStock(product: widget.product),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
