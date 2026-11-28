import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:gwc_shipping_web/utils/shipping_member_storage.dart';

import '../../controller/model/login_model/login_model.dart';
import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../utils/responsive_helper.dart';
import '../../widgets/iamge_picker_widget/thumbnail_view.dart';
import 'widgets/hover_menu_tile.dart';
import 'widgets/logout_popup.dart';

class ProfileScreen extends StatefulWidget {
  final UserDetails? userDetails;
  const ProfileScreen({Key? key, this.userDetails}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          profileCard(responsive),
          menuCard(responsive),
        ],
      ),
    );
  }

  Widget profileCard(ResponsiveHelper responsive) {
    final img = widget.userDetails?.profile ?? '';
    final name = widget.userDetails?.name ?? '';
    final phone = widget.userDetails?.phone ?? '';
    final email = widget.userDetails?.email ?? '';
    return Card(
      color: gWhiteColor,
      shadowColor: gHintTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
          width: 1,
        ),
      ),
      margin: EdgeInsets.symmetric(
          horizontal: responsive.isMobile ? 3.w : 15.w, vertical: 2.h),
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.all(2.w),
        child: Row(
          children: [
            Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
              ),
              child: img.isNotEmpty
                  ? ThumbnailView(
                      context: context,
                      imageUrl: img,
                      height: 60,
                      width: 60,
                    )
                  : CircleAvatar(
                      radius: 30,
                      child: Icon(
                        Icons.person,
                        color: gWhiteColor,
                        size: 5.h,
                      ),
                    ),
            ),
            SizedBox(width: 1.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText(name, style: AllListText().headingText()),
                  SizedBox(height: 0.5.h),
                  SelectableText(email, style: AllListText().subHeadingText()),
                  SizedBox(height: 0.5.h),
                  SelectableText(phone, style: AllListText().otherText()),
                ],
              ),
            ),
            Text(
              "V.2.7.1",
              style: TextStyle(
                color: newLightGreyColor,
                fontFamily: fontBook,
                fontSize: fontSize09,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget menuCard(ResponsiveHelper responsive) {
    return Card(
      color: gWhiteColor,
      shadowColor: gHintTextColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
            width: 1),
      ),
      margin: EdgeInsets.symmetric(
          horizontal: responsive.isMobile ? 3.w : 15.w, vertical: 0.h),
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.all(2.w),
        child: Column(
          children: ShippingMemberStorage.isDivyaUser
              ? [
                  HoverMenuTile(
                    icon: Icons.person_outline,
                    title: "My Profile",
                    subtitle: "View and update your profile details",
                    iconColor: Colors.indigo,
                    onTap: () => context.go('/my-profile'),
                  ),
                  HoverMenuTile(
                    icon: Icons.logout_rounded,
                    title: "Logout",
                    subtitle: "Securely sign out of your account",
                    iconColor: gSecondaryColor,
                    suffixIcon: Icons.power_settings_new_outlined,
                    onTap: () {
                      CommonLogoutDialog.show(context: context);
                    },
                  ),
                ]
              : [
                  HoverMenuTile(
                    icon: Icons.person_outline,
                    title: "My Profile",
                    subtitle: "View and update your profile details",
                    iconColor: Colors.indigo,
                    onTap: () => context.go('/my-profile'),
                  ),
                  HoverMenuTile(
                    icon: Icons.location_on_outlined,
                    title: "Check Pincode",
                    subtitle: "Verify service availability by pincode",
                    iconColor: Colors.indigo,
                    onTap: () => context.go('/check-pincode'),
                  ),
                  HoverMenuTile(
                    icon: Icons.local_shipping_outlined,
                    title: "Check Order Status",
                    subtitle: "Track your orders and delivery updates",
                    iconColor: Colors.indigo,
                    onTap: () => context.go('/order-status'),
                  ),
                  HoverMenuTile(
                    icon: Icons.delivery_dining_outlined,
                    title: "Available Couriers",
                    subtitle: "View courier partners available in your area",
                    iconColor: Colors.indigo,
                    onTap: () => context.go('/available-couriers'),
                  ),
                  HoverMenuTile(
                    icon: Icons.event_note_outlined,
                    title: "User Leaves",
                    subtitle: "View leave balances and request history",
                    iconColor: Colors.indigo,
                    onTap: () => context.go('/user-leaves'),
                  ),
                  HoverMenuTile(
                    icon: Icons.logout_rounded,
                    title: "Logout",
                    subtitle: "Securely sign out of your account",
                    iconColor: gSecondaryColor,
                    suffixIcon: Icons.power_settings_new_outlined,
                    onTap: () {
                      CommonLogoutDialog.show(context: context);
                    },
                  ),
                ],
        ),
      ),
    );
  }
}
