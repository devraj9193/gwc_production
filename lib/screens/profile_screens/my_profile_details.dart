import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:go_router/go_router.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';
import 'package:provider/provider.dart';
import '../../controller/providers/profile_provider.dart';
import '../../controller/model/profile_screens_model/user_profile_model.dart';

import '../../utils/common_screen_widget.dart';
import '../../utils/constants.dart';
import '../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../widgets/widgets.dart';

class MyProfileDetails extends StatefulWidget {
  const MyProfileDetails({Key? key}) : super(key: key);

  @override
  State<MyProfileDetails> createState() => _MyProfileDetailsState();
}

class _MyProfileDetailsState extends State<MyProfileDetails> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<ProfileProvider>(context, listen: false).fetchProfiles();
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildHeader(),
              Consumer<ProfileProvider>(
                builder: (context, provider, _) => provider.isLoading
                    ? buildLoader()
                    : buildUserDetails(provider.getUserModel),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildHeader() {
    return Padding(
      padding: EdgeInsets.only(top: 0.5.h, left: 4.w, right: 4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildAppBar(() => context.go('/profile')),
          SizedBox(height: 1.h),
          SelectableText("My Profile", style: ProfileScreenText().headingText()),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget buildLoader() => Padding(
        padding: EdgeInsets.symmetric(vertical: 30.h),
        child: buildCircularIndicator(),
      );

  Widget buildUserDetails(GetUserModel? model) {
    final data = model?.data;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          bottomRight: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        border: Border.all(color: lightTextColor, width: 1),
      ),
      child: Row(
        children: [
          ThumbnailView(
            context: context,
            imageUrl: data?.profile,
            height: 60.h,
            width: 40.w,
            fit: BoxFit.contain,
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  profileTile("Name : ", data?.name),
                  divider(),
                  profileTile("Age : ", data?.age),
                  divider(),
                  profileTile("Gender : ", data?.gender),
                  divider(),
                  profileTile("Email : ", data?.email),
                  divider(),
                  profileTile("Mobile Number : ", data?.phone),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget profileTile(String title, String? subTitle) {
    return Row(
      children: [
        SelectableText(title, style: ProfileScreenText().nameText()),
        Expanded(
          child: SelectableText(subTitle ?? '', style: ProfileScreenText().otherText()),
        ),
      ],
    );
  }

  Widget divider() => Container(
        margin: EdgeInsets.symmetric(vertical: 2.5.h),
        height: 1,
        color: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
      );
}


