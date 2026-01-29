import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:gwc_shipping_web/screens/orders_screens/order_screen.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:gwc_shipping_web/utils/responsive_helper.dart';
import 'package:provider/provider.dart';
import 'package:sidebarx/sidebarx.dart';
import 'controller/model/login_model/login_model.dart';
import 'screens/custom_orders_temp/custom_orders_lists.dart';
import 'screens/repeat_analysis_screens/repeat_analysis_screen.dart';
import 'utils/constants.dart';
import 'utils/gwc_apis.dart';
import 'utils/shipping_member_storage.dart';
import 'widgets/app_bar_widgets/dashboard_app_bar.dart';
import 'screens/additional_order_screens/additional_orders_list.dart';
import 'screens/profile_screens/profile_screen.dart';
import 'controller/providers/profile_provider.dart';
import 'notification_screen.dart';

class DashboardScreen extends StatefulWidget {
  final int index;
  final int tapIndex;
  final String? repeatProduct;
  const DashboardScreen({
    Key? key,
    required this.index,
    required this.tapIndex, this.repeatProduct,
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

    _controller = SidebarXController(
      selectedIndex: widget.index, // 👈 from route
      extended: false,
    );

    _controller!.addListener(() => setState(() {}));

    loadUser();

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

  final List<String> dashboardTitles = [
    'Shipping Orders',
    'Additional Orders',
    'Custom Orders',
    // 'Repeat Analysis',
    'Profile',
  ];

  Widget _buildPage(int index) {
    final screens = [
      OrderScreen(tapIndex: widget.tapIndex),
      AdditionalOrdersList(tapIndex: widget.tapIndex),
      // CustomAdditionalOrdersList(tapIndex: widget.tapIndex),
      // ShipRocketOrderListScreen(tapIndex: widget.tapIndex),
      CustomOrdersLists(tapIndex: widget.tapIndex, userDetails: userDetails),
      // RepeatAnalysisScreen(
      //   userDetails: userDetails,
      //   selectedProduct: widget.repeatProduct,
      // ),
      ProfileScreen(userDetails: userDetails),
    ];
    return screens[index];
  }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);
    final wallet = context.watch<ProfileProvider>().walletBalance;

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;

        // 🔒 Prevent browser back on web
        debugPrint("Back navigation blocked on Dashboard");
      },
      child: Scaffold(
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
                        image:
                            AssetImage("assets/images/Gut wellness logo.png"),
                      ),
                    ),
                  ],
                ),
                actions: [
                  _buildBalanceCard(wallet, responsive),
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
                titles: dashboardTitles,
                controller: _controller!,
                onItemSelected: () => Navigator.of(context).pop(),
              )
            : null,
        body: responsive.isMobile
            ? _buildPage(_controller!.selectedIndex)
            : Row(
                children: [
                  ExampleSidebarX(
                    controller: _controller!,
                    titles: dashboardTitles,
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: gWhiteColor,
                        border: Border(
                          left: BorderSide(
                            color: kLineColor
                                .withAlpha(AlphaHelper.fromOpacity(0.2)),
                            width: 2,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DashboardAppBar(
                            title: dashboardTitles[_controller!.selectedIndex],
                            isDrawer: true,
                            onDrawerTap: () {
                              _controller?.setExtended(!_controller!.extended);
                            },
                            child: _buildBalanceCard(wallet, responsive),
                          ),
                          Expanded(
                              child: _buildPage(_controller!.selectedIndex)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildBalanceCard(String wallet, ResponsiveHelper responsive) {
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
          padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.h),
          margin: EdgeInsets.only(right: 0.5.w),
          decoration: BoxDecoration(
            color: Colors.blueAccent.withAlpha(AlphaHelper.fromOpacity(0.1)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              SelectableText(
                "Balance : ",
                style: TextStyle(
                  fontFamily: fontBook,
                  color: gBlackColor,
                  fontSize: fontSize11,
                ),
              ),
              SelectableText(
                wallet.isNotEmpty ? wallet : "Loading...",
                style: TextStyle(
                  fontFamily: fontMedium,
                  color: gBlackColor,
                  fontSize: fontSize12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ExampleSidebarX extends StatelessWidget {
  final SidebarXController _controller;
  final VoidCallback? onItemSelected;
  final List<String> titles;
  const ExampleSidebarX({
    super.key,
    required SidebarXController controller,
    this.onItemSelected,
    required this.titles,
  }) : _controller = controller;

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final List<IconData> icons = [
      Icons.local_shipping_outlined,
      Icons.add_box_outlined,
      Icons.design_services_outlined,
      // Icons.repeat,
      // Icons.build_outlined,
      Icons.person_outline,
    ];

    return SidebarX(
      controller: _controller,
      theme: SidebarXTheme(
        // width:responsive.isMobile ? 14.w: 6.w,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        // margin: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(responsive.isMobile ? 8 : 0),
          boxShadow: responsive.isMobile
              ? [
                  BoxShadow(
                    color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.08)),
                    blurRadius: 12,
                    offset: const Offset(4, 4),
                  ),
                ]
              : [],
        ),
        hoverColor: gBgColor,
        textStyle: TextStyle(
          color: gBlackColor,
          fontSize: fontSize12,
          fontFamily: fontMedium,
          overflow: TextOverflow.ellipsis,
        ),
        selectedTextStyle: TextStyle(
          color: gWhiteColor,
          fontSize: fontSize14,
          fontFamily: fontMedium,
          overflow: TextOverflow.ellipsis,
        ),
        hoverTextStyle: TextStyle(
          color: gSecondaryColor,
          fontSize: fontSize14,
          fontFamily: fontMedium,
          overflow: TextOverflow.ellipsis,
        ),
        // itemMargin: EdgeInsets.symmetric(horizontal: 1.w),
        // itemPadding:EdgeInsets.symmetric(horizontal: 1.w,vertical: 1.h),
        // selectedItemPadding: EdgeInsets.symmetric(horizontal: 1.w,vertical: 1.h),
        // selectedItemMargin: EdgeInsets.symmetric(horizontal: 1.w),
        itemTextPadding: EdgeInsets.only(left: 1.w),
        selectedItemTextPadding: EdgeInsets.only(left: 1.w),
        itemDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: gWhiteColor),
        ),
        selectedItemDecoration: BoxDecoration(
          color: gSecondaryColor,
          borderRadius: BorderRadius.circular(8),
        ),
        iconTheme: const IconThemeData(color: gBlackColor),
        selectedIconTheme: const IconThemeData(color: gWhiteColor),
      ),
      extendedTheme: SidebarXTheme(width: responsive.isMobile ? 50.w : 17.w),
      footerDivider: const Divider(
        color: Color(0xffFCF5FD),
        thickness: 2,
        height: 1,
      ),
      headerBuilder: (context, extended) {
        return Padding(
          padding: EdgeInsets.only(top: 2.h, bottom: 4.h),
          child: Image.asset(
            extended
                ? 'assets/images/Gut wellness logo.png'
                : 'assets/images/progress_logo.png',
            height: extended ? 10.h : 8.h,
          ),
        );
      },
      items: List.generate(titles.length, (index) {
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
              size: 3.h,
            );
          },
          label: titles[index],
          onTap: () {
            _controller.selectIndex(index);

            final routes = [
              '/shipping/approved',
              '/additional/pending',
              '/custom/orders',
              '/repeat',
              '/profile',
            ];

            context.go(routes[index]);
            onItemSelected?.call();
          },
        );
      }),
    );
  }
}

// class ExampleSidebarX extends StatelessWidget {
//   final SidebarXController _controller;
//   final VoidCallback? onItemSelected;
//
//   const ExampleSidebarX({
//     Key? key,
//     required SidebarXController controller,
//     this.onItemSelected,
//   })  : _controller = controller,
//         super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final List<IconData> icons = [
//       Icons.local_shipping_outlined,
//       Icons.add_box_outlined,
//       Icons.design_services_outlined,
//       // Icons.rocket_launch_outlined,
//       // Icons.build_outlined,
//       Icons.person_outline,
//     ];
//
//     final List<String> labels = [
//       'Shipping Orders',
//       'Additional Orders',
//       // 'Custom Additional Orders',
//       // 'Ship Rocket Orders',
//       'Custom Order',
//       'Profile',
//     ];
//
//     return SidebarX(
//       controller: _controller,
//       theme: SidebarXTheme(
//         margin: const EdgeInsets.all(10),
//         decoration: BoxDecoration(
//           color: gWhiteColor,
//           borderRadius: BorderRadius.circular(8),
//           boxShadow: [
//             BoxShadow(
//               color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.08)),
//               blurRadius: 12,
//               offset: const Offset(4, 4),
//             ),
//           ],
//         ),
//         hoverColor: gBgColor,
//         textStyle: TextStyle(
//           color: gBlackColor,
//           fontSize: 12.dp,
//           fontFamily: fontBook,
//           overflow: TextOverflow.ellipsis,
//         ),
//         selectedTextStyle: TextStyle(
//           color: gWhiteColor,
//           fontSize: 12.dp,
//           fontFamily: fontMedium,
//           overflow: TextOverflow.ellipsis,
//         ),
//         hoverTextStyle: TextStyle(
//           color: gSecondaryColor,
//           fontSize: 12.dp,
//           fontFamily: fontBook,
//           overflow: TextOverflow.ellipsis,
//         ),
//         // itemMargin: EdgeInsets.symmetric(horizontal: 1.w),
//         // itemPadding:EdgeInsets.symmetric(horizontal: 1.w,vertical: 1.h),
//         // selectedItemPadding: EdgeInsets.symmetric(horizontal: 1.w,vertical: 1.h),
//         // selectedItemMargin: EdgeInsets.symmetric(horizontal: 1.w),
//         itemTextPadding: EdgeInsets.only(left: 1.w),
//         selectedItemTextPadding: EdgeInsets.only(left: 1.w),
//         itemDecoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: gWhiteColor),
//         ),
//         selectedItemDecoration: BoxDecoration(
//           color: gSecondaryColor,
//           borderRadius: BorderRadius.circular(10),
//         ),
//         iconTheme: const IconThemeData(color: gBlackColor),
//         selectedIconTheme: const IconThemeData(color: gWhiteColor),
//       ),
//       extendedTheme: const SidebarXTheme(width: 260),
//       footerDivider: const Divider(
//         color: Color(0xffFCF5FD),
//         thickness: 2,
//         height: 1,
//       ),
//       headerBuilder: (context, extended) {
//         return Padding(
//           padding: const EdgeInsets.all(16),
//           child: Image.asset(
//             extended
//                 ? 'assets/images/Gut wellness logo.png'
//                 : 'assets/images/progress_logo.png',
//             height: extended ? 10.h : 8.h,
//           ),
//         );
//       },
//       items: List.generate(labels.length, (index) {
//         return SidebarXItem(
//           iconBuilder: (isSelected, isHovered) {
//             final color = isSelected
//                 ? gWhiteColor
//                 : isHovered
//                     ? gSecondaryColor
//                     : gBlackColor;
//             return Icon(
//               icons[index],
//               color: color,
//             );
//           },
//           label: labels[index],
//           onTap: () {
//             _controller.selectIndex(index);
//             onItemSelected?.call(); // ✅ Close drawer if on mobile
//           },
//         );
//       }),
//     );
//   }
// }
