import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controller/model/login_model/login_model.dart';
import '../../controller/providers/supply_chain_provider.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/shipping_member_storage.dart';
import '../../widgets/customers_list_widgets.dart';
import '../../widgets/loading_indicator.dart';
import 'raw_material_tap/raw_materials_list.dart';
import 'vendors_tab/vendors_tab.dart';

class SupplyChainScreen extends StatefulWidget {
  final int tapIndex;
  final UserDetails? userDetails;

  const SupplyChainScreen(
      {super.key, required this.tapIndex, this.userDetails});

  @override
  State<SupplyChainScreen> createState() => _SupplyChainScreenState();
}

class _SupplyChainScreenState extends State<SupplyChainScreen>
    with SingleTickerProviderStateMixin {
  TabController? tabController;

  bool get isPriceUser => ShippingMemberStorage.isShowPriceUser;

  @override
  void initState() {
    super.initState();

    tabController = TabController(
      initialIndex: isPriceUser ? widget.tapIndex.clamp(0, 1) : 0,
      length: isPriceUser ? 2 : 1,
      vsync: this,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<SupplyChainProvider>(context, listen: false);

      await provider.fetchRawMaterials(context);

      if (isPriceUser) {
        await provider.fetchVendors(context);
      }
    });
  }

  @override
  void dispose() {
    tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<SupplyChainProvider>(context);

    final isLoading = provider.isLoading(SupplyChainLoadingType.rawMaterials) ||
        (isPriceUser && provider.isLoading(SupplyChainLoadingType.vendors));

    if (isLoading) {
      return const LoadingIndicator();
    }

    return Column(
      children: [
        Container(
          color: gWhiteColor,
          child: TabBar(
            tabAlignment: TabAlignment.start,
            controller: tabController,
            labelColor: tapSelectedColor,
            unselectedLabelColor:
                gTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
            isScrollable: true,
            labelPadding: EdgeInsets.only(
                left: 1.5.w, right: 3.w, top: 1.5.h, bottom: 1.5.h),
            labelStyle: TabBarText(context).selectedText(),
            unselectedLabelStyle: TabBarText(context).unSelectedText(),
            indicatorColor: tapIndicatorColor,
            tabs: [
              buildTapCount('Raw Materials', provider.rawMaterialsList.length),
              if (isPriceUser)
                buildTapCount('Vendors', provider.vendorList.length),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: gTapColor,
            child: TabBarView(
              controller: tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                RawMaterialsList(
                    lst: provider.rawMaterialsList,
                    userDetails: widget.userDetails),
                if (isPriceUser)
                  VendorsTab(
                      vendors: provider.vendorList,
                      userDetails: widget.userDetails),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
