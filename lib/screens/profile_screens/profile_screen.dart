import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/profile_screens/check_pincode_screens/check_pincode_screen.dart';
import 'package:gwc_shipping_web/utils/navigation_helper.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import '../../controller/model/login_model/login_model.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/gwc_apis.dart';
import 'package:image_network/image_network.dart';
import '../../utils/shipping_member_storage.dart';
import '../login_screens/shipping_login.dart';
import 'available_couriers/available_couriers.dart';
import 'check_order_status_screens/order_status.dart';
import 'ingredient_screens/ingredient_screen.dart';
import 'logistics_screens/logistics_screen.dart';
import 'my_profile_details.dart';
import 'po_stock_in_screen/po_stock_in.dart';
import 'pre_processing_screens/pre_processing_screen.dart';
import 'product_screens/product_screen.dart';
import 'purchase_list_screens/purchase_list_screen.dart';
import 'user_leaves_screen/leaves.dart';

class ProfileScreen extends StatefulWidget {
  final UserDetails? userDetails;
  const ProfileScreen({Key? key, this.userDetails}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _pref = GwcApi.preferences!;

  @override
  Widget build(BuildContext context) {
    final profileImg =
        _pref.getString(ShippingMemberStorage.shippingMemberProfile) ?? "";
    final userName =
        _pref.getString(ShippingMemberStorage.shippingMemberName) ?? "";
    final phone =
        _pref.getString(ShippingMemberStorage.shippingMemberPhone) ?? "";

    return SafeArea(
      child: Scaffold(
        backgroundColor: gWhiteColor,
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildProfileImage(profileImg),
                    SizedBox(width: 1.5.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(userName, style: AllListText().headingText()),
                          Text(phone, style: AllListText().otherText()),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 3.h),
                ..._buildTiles(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildTiles() {
    final tiles = <Map<String, dynamic>>[
      {
        'icon': Icons.person_outline,
        'title': 'My Profile',
        'widget': const MyProfileDetails()
      },
      // {
      //   'icon': Icons.inventory_2_outlined,
      //   'title': 'Products',
      //   'widget': const ProductScreen()
      // },
      // {
      //   'icon': Icons.shopping_cart_outlined,
      //   'title': 'Purchase Request',
      //   'widget': const PurchaseListScreen(tapIndex: 0)
      // },
      // {
      //   'icon': Icons.local_shipping   ,
      //   'title': 'Dispatch and Logistics',
      //   'widget': const LogisticsScreen(tapIndex: 0)
      // },
      {
        'icon': Icons.location_on_outlined,
        'title': 'Check Pincode',
        'widget': const CheckPinCodeScreen()
      },
      {
        'icon': Icons.local_shipping_outlined,
        'title': 'Check Order Status',
        'widget': const OrderStatusScreen()
      },
      // {
      //   'icon': Icons.inventory_2_outlined,
      //   'title': 'PO Stock In',
      //   'widget': const PoStockIn()
      // },
      // {
      //   'icon': Icons.precision_manufacturing_outlined,
      //   'title': 'Pre Processing',
      //   'widget': const PreProcessingScreen(tapIndex: 0)
      // },
      // {
      //   'icon': Icons.restaurant,
      //   'title': 'Ingredients',
      //   'widget': const IngredientScreen(tapIndex: 0)
      // },
      {
        'icon': Icons.delivery_dining_outlined,
        'title': 'Check Available Couriers',
        'widget': const AvailableCouriers()
      },
      {
        'icon': Icons.event_note_outlined,
        'title': 'User Leaves',
        'widget': const Leaves()
      },
    ];

    return [
      for (var tile in tiles) ...[
        _buildProfileTile(
            tile['icon'], tile['title'], () => _navigateTo(tile['widget'])),
        _divider(),
      ],
      _buildProfileTile(Icons.logout, 'Logout', showLogoutDialog),
    ];
  }

  Widget _buildProfileImage(String url) {
    return Container(
      margin: EdgeInsets.only(left: 1.w), // Optional margin
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
            blurRadius: 5,
            offset: const Offset(2, 3), // horizontal, vertical offset
          ),
        ],
      ),
      child: ImageNetwork(
        image: url,
        height: 60,
        width: 60,
        duration: 1000,
        curve: Curves.easeIn,
      ),
    );
  }

  Widget _buildProfileTile(IconData icon, String title, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.5.h),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.05)),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Icon(icon, size: 3.5.h, color: gBlackColor),
              ),
              SizedBox(width: 3.w),
              Expanded(
                  child:
                      Text(title, style: ProfileScreenText().subHeadingText())),
              Icon(Icons.arrow_forward_ios, color: gBlackColor, size: 3.5.h),
            ],
          ),
        ),
      );

  Widget _divider() => Container(
        height: 1,
        margin: EdgeInsets.symmetric(vertical: 1.h),
        color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.3)),
      );

  void _navigateTo(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void showLogoutDialog() {
    showDialog(
      barrierDismissible: false,
      barrierColor: gWhiteColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
      context: context,
      builder: (context) => Center(
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 8.w),
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: gWhiteColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: lightTextColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Log Out ?",
                  style: TextStyle(
                      color: newBlackColor,
                      fontFamily: fontBold,
                      fontSize: fontSize15)),
              SizedBox(height: 2.h),
              Text('Are you sure you want to log out?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: fontBook, fontSize: fontSize12)),
              SizedBox(height: 5.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildDialogButton("Cancel", () => Navigator.pop(context),
                      border: true),
                  SizedBox(width: 5.w),
                  _buildDialogButton("Log Out", _logOut, filled: true),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDialogButton(String label, VoidCallback onTap,
          {bool filled = false, bool border = false}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
          decoration: BoxDecoration(
            color: filled ? gSecondaryColor : gWhiteColor,
            borderRadius: BorderRadius.circular(8),
            border: border ? Border.all(color: lightTextColor) : null,
          ),
          child: Text(label,
              style: TextStyle(
                color: filled ? whiteTextColor : newBlackColor,
                fontFamily: fontMedium,
                fontSize: fontSize12,
              )),
        ),
      );

  void _logOut() async {
    await _pref.clear();
    NavigationHelper.goReplace(context, "/login");
    // Navigator.pushReplacement(
    //     context, MaterialPageRoute(builder: (_) => const ShippingLogin()));
  }
}

// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({Key? key}) : super(key: key);
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen> {
//   final _pref = GwcApi.preferences!;
//
//   @override
//   Widget build(BuildContext context) {
//     final profileImg =
//         _pref.getString(ShippingMemberStorage.shippingMemberProfile) ?? "";
//     final userName =
//         _pref.getString(ShippingMemberStorage.shippingMemberName) ?? "";
//     final phone =
//         _pref.getString(ShippingMemberStorage.shippingMemberPhone) ?? "";
//
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: gWhiteColor,
//         body: Padding(
//           padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
//           child: SingleChildScrollView(
//             physics: const BouncingScrollPhysics(),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text("My Profile", style: ProfileScreenText().headingText()),
//                 SizedBox(height: 2.h),
//                 Row(
//                   children: [
//                     buildProfileImage(profileImg),
//                     SizedBox(width: 3.w),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(userName, style: AllListText().headingText()),
//                           Text(phone, style: AllListText().otherText()),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: 8.h),
//                 buildProfileTile(Icons.person_outline, "My Profile", () {
//                   Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                           builder: (_) => const MyProfileDetails()));
//                 }),
//                 divider(),
//                 buildProfileTile(Icons.location_on_outlined, "Check Pincode",
//                     () {
//                   Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                           builder: (_) => const CheckPinCodeScreen()));
//                 }),
//                 divider(),
//                 buildProfileTile(
//                     Icons.shopping_cart_outlined, "Purchase Request", () {
//                   Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                           builder: (_) =>
//                               const PurchaseListScreen(tapIndex: 0)));
//                 }),
//                 divider(),
//                 buildProfileTile(Icons.event_note_outlined, "User Leaves", () {
//                   Navigator.push(context,
//                       MaterialPageRoute(builder: (_) => const Leaves()));
//                 }),
//                 divider(),
//                 buildProfileTile(
//                     Icons.local_shipping_outlined, "Check Order Status", () {
//                   Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                           builder: (_) => const OrderStatusScreen()));
//                 }),
//                 divider(),
//                 buildProfileTile(Icons.logout, "Logout", () {
//                   showLogoutDialog();
//                 }),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget buildProfileImage(String url) {
//     return Container(
//       padding: EdgeInsets.only(left: 1.w),
//       decoration: BoxDecoration(
//         color: gWhiteColor,
//         boxShadow: [
//           BoxShadow(
//             color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.3)),
//             blurRadius: 5,
//             offset: const Offset(2, 3),
//           )
//         ],
//       ),
//       child: ImageNetwork(
//         image: url,
//         height: 60,
//         width: 60,
//         duration: 1000,
//         curve: Curves.easeIn,
//       ),
//     );
//   }
//
//   Widget buildProfileTile(IconData icon, String title, VoidCallback onTap) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.5.h),
//         child: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.05)),
//                 borderRadius: BorderRadius.circular(5),
//               ),
//               child: Icon(
//                 icon,
//                 size: 5.h, // responsive sizing via flutter_sizer
//                 color: gBlackColor,
//               ),
//             ),
//             SizedBox(width: 3.w),
//             Expanded(
//               child: Text(title, style: ProfileScreenText().subHeadingText()),
//             ),
//             Icon(Icons.arrow_forward_ios, color: gBlackColor, size: 4.h),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget divider() => Container(
//         height: 1,
//         margin: EdgeInsets.symmetric(vertical: 1.h),
//         color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.3)),
//       );
//
//   void showLogoutDialog() {
//     showDialog(
//       barrierDismissible: false,
//       barrierColor: gWhiteColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (_, setState) {
//             return Center(
//               child: Container(
//                 margin: EdgeInsets.symmetric(horizontal: 8.w),
//                 padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 6.h),
//                 decoration: BoxDecoration(
//                   color: gWhiteColor,
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(color: lightTextColor),
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Text("Log Out ?",
//                         style: TextStyle(
//                             color: newBlackColor,
//                             fontFamily: fontBold,
//                             fontSize: fontSize15)),
//                     SizedBox(height: 2.h),
//                     Text('Are you sure you want to log out?',
//                         textAlign: TextAlign.center,
//                         style: TextStyle(
//                             fontFamily: fontBook, fontSize: fontSize12)),
//                     SizedBox(height: 5.h),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         buildDialogButton(
//                             "Cancel", () => Navigator.pop(context),
//                             border: true),
//                         SizedBox(width: 5.w),
//                         buildDialogButton("Log Out", logOut, filled: true),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
//
//   Widget buildDialogButton(String label, VoidCallback onTap,
//       {bool filled = false, bool border = false}) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.5.h),
//         decoration: BoxDecoration(
//           color: filled ? gSecondaryColor : gWhiteColor,
//           borderRadius: BorderRadius.circular(8),
//           border: border ? Border.all(color: lightTextColor) : null,
//         ),
//         child: Text(
//           label,
//           style: TextStyle(
//             color: filled ? whiteTextColor : newBlackColor,
//             fontFamily: fontMedium,
//             fontSize: fontSize12,
//           ),
//         ),
//       ),
//     );
//   }
//
//   void logOut() async {
//     clearUserData();
//     Navigator.pushReplacement(
//         context, MaterialPageRoute(builder: (_) => const ShippingLogin()));
//   }
//
//   void clearUserData() async {
//     await _pref.clear(); // This will remove all keys in SharedPreferences
//   }
//
//   // void clearUserData() {
//   //   _pref.setBool(GwcApi.isLogin, false);
//   //   _pref.remove("token");
//   //   _pref.remove(ShippingMemberStorage.shippingMemberName);
//   //   _pref.remove(ShippingMemberStorage.shippingMemberPhone);
//   //   _pref.clear();
//   // }
// }
