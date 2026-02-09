import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/gwc_apis.dart';
import 'package:provider/provider.dart';

import '../../controller/providers/profile_provider.dart';
import '../../screens/shipping_orders/common_screen/courier_button.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';
import '../../widgets/common_tooltip_widget.dart';
import '../../widgets/widgets.dart';
import 'common_circle_icon_button.dart';
import 'pack_button_visibility.dart';

class PackActionsRow extends StatelessWidget {
  final bool? isCourier;
  final bool? isPacking;
  final VoidCallback? onPack;
  final VoidCallback? onEditAndPack;
  final String? pinCode;
  final String? weight;

  const PackActionsRow({
    super.key,
    this.isCourier = false,
    this.isPacking = false,
    this.onPack,
    this.onEditAndPack,
    this.pinCode,
    this.weight,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        /// PACK
        if (onPack != null)
          (isPacking ?? false)
              ? Center(child: buildCircularIndicator())
              : PackButtonVisibility(
                  child: CommonCircleIconButton(
                    icon: Icons.inventory_2_outlined,
                    tooltip: "Pack",
                    onTap: () async {
                      final provider = context.read<ProfileProvider>();

                      final canShow = await provider.canShowPackButtonFresh();
                      if (canShow) {
                        onPack?.call();
                      } else {
                        GwcApi().showSnackBar(
                          context,
                          "Insufficient Wallet Balance",
                          isError: true,
                        );
                      }
                    },
                  ),
                ),

        /// SPACE
        if (onPack != null && onEditAndPack != null) SizedBox(width: 0.6.w),

        /// EDIT & PACK
        if (onEditAndPack != null)
          PackButtonVisibility(
            child: CommonCircleIconButton(
              icon: Icons.edit_note,
              tooltip: "Edit & Pack",
              onTap: () async {
                final provider = context.read<ProfileProvider>();

                final canShow = await provider.canShowPackButtonFresh();
                if (canShow) {
                  onEditAndPack?.call();
                } else {
                  GwcApi().showSnackBar(
                    context,
                    "Insufficient Wallet Balance",
                    isError: true,
                  );
                }
              },
            ),
          ),

        /// SPACE
        if ((onPack != null || onEditAndPack != null) && isCourier == true)
          SizedBox(width: 0.6.w),

        /// COURIER
        if (isCourier ?? false)
          CourierButton(
            pinCode: pinCode ?? '',
            weight: double.tryParse(weight ?? '') ?? 0,
          ),
      ],
    );
  }
}
