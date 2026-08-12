import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/routes/app_router.dart';

import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/navigation_helper.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/customers_list_widgets.dart';
import 'grn_screens/grn_screen.dart';
import 'logistics_screens/logistics_screen.dart';

class ProcurementScreen extends StatefulWidget {
  final int tapIndex;

  const ProcurementScreen({super.key, required this.tapIndex});

  @override
  State<ProcurementScreen> createState() => _ProcurementScreenState();
}

class _ProcurementScreenState extends State<ProcurementScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  String _tabNameFromIndex(int index) {
    return procurementTabs.entries
        .firstWhere(
          (e) => e.value == index,
      orElse: () => const MapEntry('dispatch_and_logistics', 0),
    )
        .key;
  }

  @override
  void initState() {
    super.initState();

    tabController = TabController(
      initialIndex: widget.tapIndex,
      length: 2,
      vsync: this,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (tabController.index != widget.tapIndex) {
        tabController.animateTo(widget.tapIndex);
      }
    });

    tabController.addListener(() {
      if (tabController.indexIsChanging) return;

      NavigationHelper.goReplace(
        context,
        '/procurement/${_tabNameFromIndex(tabController.index)}',
      );
    });
  }

  @override
  void didUpdateWidget(covariant ProcurementScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tapIndex != widget.tapIndex) {
      tabController.animateTo(widget.tapIndex);
    }
  }

  @override
  void dispose() async {
    super.dispose();
    tabController.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            labelPadding:
                EdgeInsets.only(left: 1.5.w, right: 3.w, top: 1.5.h, bottom: 1.5.h),
            // indicatorPadding: EdgeInsets.only(right: 25.w),
            labelStyle: TabBarText().selectedText(),
            unselectedLabelStyle: TabBarText().unSelectedText(),
            indicatorColor: tapIndicatorColor,
            tabs: [
              buildTapCount('Dispatch and Logistics', 0),
              buildTapCount('GRN', 0),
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
                LogisticsScreen(tapIndex: widget.tapIndex),
                GrnScreen(tapIndex: widget.tapIndex),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
