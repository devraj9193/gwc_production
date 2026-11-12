import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../controller/model/login_model/login_model.dart';
import '../../../routes/app_router.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/navigation_helper.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/customers_list_widgets.dart';
import '../../utils/shipping_member_storage.dart';
import 'tabs/additional_orders/additional_orders_tab.dart';
import 'tabs/custom_orders/custom_orders_tab.dart';

class OrderSummaryScreen extends StatefulWidget {
  final int tapIndex;
  final UserDetails? userDetails;
  const OrderSummaryScreen(
      {super.key, required this.tapIndex, this.userDetails});

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  bool get isAnita => ShippingMemberStorage.isAnitaUser;

  @override
  void initState() {
    super.initState();

    final tabCount = isAnita ? 1 : 2;

    tabController = TabController(
      length: tabCount,
      initialIndex: isAnita ? 0 : widget.tapIndex,
      vsync: this,
    );

    String tabNameFromIndex(int index) {
      if (isAnita) {
        return 'additional_orders';
      }

      return orderSummaryTabs.entries
          .firstWhere(
            (e) => e.value == index,
        orElse: () => const MapEntry('additional_orders', 0),
      )
          .key;
    }

    tabController.addListener(() {
      if (tabController.indexIsChanging) return;

      final tabName = tabNameFromIndex(tabController.index);
      NavigationHelper.goReplace(
        context,
        '/order-summary/$tabName',
      );
    });
  }

  @override
  void dispose() {
    tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
              left: 2.w,
              right: 3.w,
              top: 1.5.h,
              bottom: 1.5.h,
            ),
            labelStyle: TabBarText(context).selectedText(),
            unselectedLabelStyle: TabBarText(context).unSelectedText(),
            indicatorColor: tapIndicatorColor,
            tabs: [
              buildTapCount('Additional Orders', 0),

              if (!isAnita)
                buildTapCount('Custom Orders', 0),
            ],
          ),
        ),
        Expanded(
          child: Container(
            color: gTapColor,
            child: TabBarView(
              controller: tabController,
              physics: const BouncingScrollPhysics(),
              children: [
                const AdditionalOrdersTab(),

                if (!isAnita)
                  const CustomOrdersTab(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}