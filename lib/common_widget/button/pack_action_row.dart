import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/gwc_apis.dart';
import 'package:provider/provider.dart';

import '../../controller/providers/profile_provider.dart';
import '../../screens/shipping_orders/common_screen/courier_button.dart';
import '../../widgets/widgets.dart';
import 'button_widget.dart';
import 'pack_button_visibility.dart';

class PackActionsRow extends StatelessWidget {
  final bool? isCourier;
  final bool? isPacking;
  final VoidCallback? onPack;
  final VoidCallback? onEditAndPack;
  final String? pinCode;
  final String? weight;
  final String? title;

  const PackActionsRow(
      {Key? key,
      this.isCourier = false,
      this.isPacking = false,
      this.onPack,
      this.onEditAndPack,
      this.pinCode,
      this.weight,
      this.title = "Pack"})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.shortestSide < 600;

    final canShow = Provider.of<ProfileProvider>(context).canShowPackButton;

    return Row(
      children: [
        if (onPack != null)
          (isPacking ?? false)
              ? Center(child: buildCircularIndicator())
              : PackButtonVisibility(
                  child: ButtonWidget(
                    text: title.toString(),
                    onPressed: () {
                      if (canShow) {
                        onPack?.call();
                      } else {
                        GwcApi().showSnackBar(
                            context, "Insufficient Wallet Balance",
                            isError: true);
                      }
                    },
                    isLoading: isPacking ?? false,
                    buttonWidth: isMobile ? 14.w : 6.w,
                    radius: 8,
                  ),
                ),
        if (onPack != null && onEditAndPack != null) SizedBox(width: 1.w),
        if (onEditAndPack != null)
          PackButtonVisibility(
            child: ButtonWidget(
              text: "Edit & Pack",
              onPressed: () {
                if (canShow) {
                  onEditAndPack?.call();
                } else {
                  GwcApi().showSnackBar(context, "Insufficient Wallet Balance",
                      isError: true);
                }
              },
              isLoading: false,
              buttonWidth: isMobile ? 22.w : 10.w,
              radius: 8,
            ),
          ),
        if ((onPack != null || onEditAndPack != null) && isCourier == true)
          SizedBox(width: 1.w),
        if (isCourier ?? false)
          CourierButton(
            pinCode: pinCode ?? '',
            weight: double.tryParse(weight ?? '') ?? 0,
          ),
      ],
    );
  }
}
