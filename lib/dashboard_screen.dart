import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:get/get.dart';
import 'package:gwc_shipping_web/common_widget/button/button_widget.dart';
import 'package:gwc_shipping_web/screens/orders_screens/order_screen.dart';
import 'package:gwc_shipping_web/utils/navigation_helper.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:gwc_shipping_web/utils/responsive_helper.dart';
import 'package:provider/provider.dart';
import 'package:sidebarx/sidebarx.dart';
import 'controller/model/login_model/login_model.dart';
import 'screens/summary_screens/summary_screen.dart';
import 'utils/constants.dart';
import 'utils/gwc_apis.dart';
import 'utils/shipping_member_storage.dart';
import 'widgets/widgets.dart';
import 'screens/additional_order_screens/additional_orders_list.dart';
import 'screens/custom_additional_orders/custom_additional_orders_list.dart';
import 'screens/custom_orders_temp/custom_orders_lists.dart';
import 'screens/profile_screens/profile_screen.dart';
import 'screens/ship_rocket_order_list_screens/ship_rocket_order_list_screen.dart';
import 'controller/providers/profile_provider.dart';
import 'notification_screen.dart';

class DashboardScreen extends StatefulWidget {
  final int index;
  final int tapIndex;

  const DashboardScreen({
    Key? key,
    required this.index,
    required this.tapIndex,
  }) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  SidebarXController? _controller;
  final _key = GlobalKey<ScaffoldState>();
  UserDetails? userDetails;
  final pref = GwcApi.preferences;

  @override
  void initState() {
    super.initState();
    loadUser();
    _controller = SidebarXController(
      selectedIndex: widget.index,
      extended: false,
    );

    _controller!.addListener(() => setState(() {}));

    Future.microtask(() {
      Provider.of<ProfileProvider>(context, listen: false)
          .startWalletAutoRefresh();
    });
  }

  void loadUser() async {
    final userString = pref?.getString(ShippingMemberStorage.userDetails);
    if (userString != null) {
      final userMap = jsonDecode(userString);
      userDetails = UserDetails.fromJson(userMap);
      setState(() {});
    }
  }

  Widget _buildPage(int index) {
    final screens = [
      OrderScreen(tapIndex: widget.tapIndex),
      AdditionalOrdersList(tapIndex: widget.tapIndex),
      // CustomAdditionalOrdersList(tapIndex: widget.tapIndex),
      // ShipRocketOrderListScreen(tapIndex: widget.tapIndex),
      CustomOrdersLists(tapIndex: widget.tapIndex,userDetails: userDetails),
      ProfileScreen(userDetails: userDetails),
    ];
    return screens[index];
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final wallet = context.watch<ProfileProvider>().walletBalance;

    return Scaffold(
      key: _key,
      backgroundColor: responsive.isMobile ? gWhiteColor : Colors.transparent,
      appBar: responsive.isMobile
          ? AppBar(
              backgroundColor: gWhiteColor,
              automaticallyImplyLeading: false,
              title: Row(
                children: [
                  InkWell(
                    onTap: () => _key.currentState?.openDrawer(),
                    child: const Icon(Icons.menu),
                  ),
                  SizedBox(width: 2.w),
                  SizedBox(
                    height: 7.h,
                    child: const Image(
                      image: AssetImage("assets/images/Gut wellness logo.png"),
                    ),
                  ),
                ],
              ),
              actions: [
                _buildBalanceCard(wallet,responsive),
                IconButton(
                  onPressed: () => Get.to(() => const NotificationScreen()),
                  icon: Icon(Icons.notifications_outlined,
                      color: newBlackColor, size: 3.5.h),
                ),
              ],
            )
          : null,
      drawer: responsive.isMobile
          ? ExampleSidebarX(
              controller: _controller!,
              onItemSelected: () => Navigator.of(context).pop(),
            )
          : null,
      body: responsive.isMobile
          ? _buildPage(_controller!.selectedIndex)
          : Row(
              children: [
                ExampleSidebarX(controller: _controller!),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: gWhiteColor,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: gBlackColor
                              .withAlpha(AlphaHelper.fromOpacity(0.08)),
                          blurRadius: 12,
                          offset: const Offset(4, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        buildDashboardAppBar(
                          context,
                          isDrawer: true,
                          func: () =>
                              _controller?.setExtended(!_controller!.extended),
                          child: _buildBalanceCard(wallet,responsive),
                        ),
                        Expanded(child: _buildPage(_controller!.selectedIndex)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildBalanceCard(String wallet,ResponsiveHelper responsive) {
    return Row(
      children: [
        // ButtonWidget(
        //   text: "Summary",
        //   onPressed: () {
        //     NavigationHelper.push(context, const SummaryScreen());
        //   },
        //   isLoading: false,
        //   radius: 8,
        //   buttonWidth: responsive.isMobile ? 20.w : 8.w,
        //   color: gSecondaryColor,
        // ),
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blueAccent.withAlpha(AlphaHelper.fromOpacity(0.1)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            "Balance : ${wallet.isNotEmpty ? wallet : "Loading..."}",
            style: TextStyle(
              fontFamily: fontMedium,
              color: gBlackColor,
              fontSize: fontSize13,
            ),
          ),
        ),
      ],
    );
  }
}

class ExampleSidebarX extends StatelessWidget {
  final SidebarXController _controller;
  final VoidCallback? onItemSelected;

  const ExampleSidebarX({
    Key? key,
    required SidebarXController controller,
    this.onItemSelected,
  })  : _controller = controller,
        super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<IconData> icons = [
      Icons.local_shipping_outlined,
      Icons.add_box_outlined,
      Icons.design_services_outlined,
      // Icons.rocket_launch_outlined,
      // Icons.build_outlined,
      Icons.person_outline,
    ];

    final List<String> labels = [
      'Shipping Orders',
      'Additional Orders',
      // 'Custom Additional Orders',
      // 'Ship Rocket Orders',
      'Custom Order',
      'Profile',
    ];

    return SidebarX(
      controller: _controller,
      theme: SidebarXTheme(
        margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.08)),
              blurRadius: 12,
              offset: const Offset(4, 4),
            ),
          ],
        ),
        hoverColor: gBgColor,
        textStyle: TextStyle(
          color: gBlackColor,
          fontSize: 12.dp,
          fontFamily: fontBook,
          overflow: TextOverflow.ellipsis,
        ),
        selectedTextStyle: TextStyle(
          color: gWhiteColor,
          fontSize: 12.dp,
          fontFamily: fontMedium,
          overflow: TextOverflow.ellipsis,
        ),
        hoverTextStyle: TextStyle(
          color: gSecondaryColor,
          fontSize: 12.dp,
          fontFamily: fontBook,
          overflow: TextOverflow.ellipsis,
        ),
        // itemMargin: EdgeInsets.symmetric(horizontal: 1.w),
        // itemPadding:EdgeInsets.symmetric(horizontal: 1.w,vertical: 1.h),
        // selectedItemPadding: EdgeInsets.symmetric(horizontal: 1.w,vertical: 1.h),
        // selectedItemMargin: EdgeInsets.symmetric(horizontal: 1.w),
        itemTextPadding: EdgeInsets.only(left: 1.w),
        selectedItemTextPadding: EdgeInsets.only(left: 1.w),
        itemDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: gWhiteColor),
        ),
        selectedItemDecoration: BoxDecoration(
          color: gSecondaryColor,
          borderRadius: BorderRadius.circular(10),
        ),
        iconTheme: const IconThemeData(color: gBlackColor),
        selectedIconTheme: const IconThemeData(color: gWhiteColor),
      ),
      extendedTheme: const SidebarXTheme(width: 260),
      footerDivider: const Divider(
        color: Color(0xffFCF5FD),
        thickness: 2,
        height: 1,
      ),
      headerBuilder: (context, extended) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Image.asset(
            extended
                ? 'assets/images/Gut wellness logo.png'
                : 'assets/images/progress_logo.png',
            height: extended ? 10.h : 8.h,
          ),
        );
      },
      items: List.generate(labels.length, (index) {
        return SidebarXItem(
          iconBuilder: (isSelected, isHovered) {
            final color = isSelected
                ? gWhiteColor
                : isHovered
                    ? gSecondaryColor
                    : gBlackColor;
            return Icon(
              icons[index],
              color: color,
            );
          },
          label: labels[index],
          onTap: () {
            _controller.selectIndex(index);
            onItemSelected?.call(); // ✅ Close drawer if on mobile
          },
        );
      }),
    );
  }
}
