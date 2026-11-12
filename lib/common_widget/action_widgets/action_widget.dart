import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/responsive_helper.dart';
import 'package:provider/provider.dart';
import '../../controller/providers/auth_provider.dart';
import '../../utils/constants.dart';

class ActionWidget extends StatelessWidget {
  final VoidCallback? onUpload;
  final VoidCallback? onDeliveryUpdate;
  final VoidCallback? onCookKitTracking;
  final VoidCallback? onShoppingItems;

  const ActionWidget({
    Key? key,
    this.onUpload,
    this.onDeliveryUpdate,
    this.onCookKitTracking,
    this.onShoppingItems,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final isDesktop = ResponsiveHelper(context).isDesktop;

    // Don't render if restricted or tracking not enabled
    if (auth.isRestricted) return const SizedBox.shrink();

    return Row(
      children: [
        if (onShoppingItems != null)
          _icon(
            icon: Icons.shopping_cart_checkout,
            onTap: onShoppingItems!,
            msg: "Shipment Items",
            isDesktop: isDesktop,
          ),
        if (onUpload != null)
          _icon(
            icon: Icons.upload_file_outlined,
            onTap: onUpload!,
            msg: "Upload",
            isDesktop: isDesktop,
          ),
        if (onDeliveryUpdate != null)
          _icon(
            icon: Icons.delivery_dining_sharp,
            onTap: onDeliveryUpdate!,
            msg: "Delivery Update",
            isDesktop: isDesktop,
          ),
        if (onCookKitTracking != null)
          _icon(
            icon: Icons.track_changes,
            onTap: onCookKitTracking!,
            msg: "Tracking",
            isDesktop: isDesktop,
          ),
        SizedBox(width: 1.w),
      ],
    );
  }

  Widget _icon(
      {required String msg,
      required IconData icon,
      required VoidCallback onTap,
      required bool isDesktop}) {
    return Tooltip(
      message: msg,
      child: Row(
        children: [
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: EdgeInsets.all(isDesktop ? 5 : 4),
              decoration: BoxDecoration(
                  color: gWhiteColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: borderColor)),
              child: Icon(
                icon,
                color: gSecondaryColor,
                size: isDesktop ? 2.5.h : 2.h,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }
}

// class ActionWidget extends StatelessWidget {
//   final String? userName;
//   final List<Order>? label;
//   final String? address;
//   final String? addressNo;
//   final String? isManifestSubmitted;
//   final String? userId;
//   final bool isTracking;
//   final bool isOnlyUpload;
//   const ActionWidget({
//     Key? key,
//     this.userName,
//     this.label,
//     this.address,
//     this.addressNo,
//     this.userId,
//     this.isTracking = false,
//     this.isOnlyUpload = true,
//     this.isManifestSubmitted,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final auth = Provider.of<AuthProvider>(context);
//
//     // Don't render if restricted or tracking not enabled
//     if (auth.isRestricted || !isTracking) return const SizedBox.shrink();
//
//     return Row(
//       children: [
//         _icon(
//           icon: Icon(Icons.upload_file_outlined, size: 4.h, color: gBlackColor),
//           onTap: () => _navigateToUploadScreen(context),
//         ),
//        isOnlyUpload ? _icon(
//           icon:
//               Icon(Icons.delivery_dining_sharp, size: 3.h, color: gBlackColor),
//           onTap: () => _navigateToDeliveryUpdate(context),
//         ) :  const SizedBox(),
//         isOnlyUpload ? _icon(
//           icon: Image.asset(
//             'assets/images/Group 62759.png',
//             color: gBlackColor,
//             height: 4.h,
//           ),
//           onTap: () => _navigateToCookKitTracking(context),
//         ):  const SizedBox(),
//       ],
//     );
//   }
//
//   Widget _icon({required Widget icon, required VoidCallback onTap}) {
//     return Row(
//       children: [
//         GestureDetector(onTap: onTap, child: icon),
//         SizedBox(width: 2.w),
//       ],
//     );
//   }
//
//   void _navigateToUploadScreen(BuildContext context) {
//     Navigator.of(context).push(MaterialPageRoute(
//       builder: (_) => UploadScreen(
//         userName: userName,
//         address: address,
//         addressNo: addressNo,
//         label: label,
//         userId: userId,
//       ),
//     ));
//   }
//
//   void _navigateToDeliveryUpdate(BuildContext context) {
//     Navigator.of(context).push(MaterialPageRoute(
//       builder: (_) => isManifestSubmitted == "1"
//           ? GetDeliveryUpdate(userId: userId ?? '')
//           : DeliveryUpdate(
//               userId: userId,
//               userName: userName,
//               address: address,
//               addressNo: addressNo,
//               label: label,
//             ),
//     ));
//   }
//
//   void _navigateToCookKitTracking(BuildContext context) {
//     final awb = (label?.isNotEmpty == true) ? label!.first.awbCode ?? '' : '';
//     Navigator.of(context).push(MaterialPageRoute(
//       builder: (_) => CookKitTracking(
//         awbNumber: awb,
//         userName: userName ?? '',
//       ),
//     ));
//   }
// }
