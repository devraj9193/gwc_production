import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/gwc_apis.dart';
import 'package:provider/provider.dart';

import '../../controller/providers/profile_provider.dart';
import '../../screens/shipping_orders/common_screen/courier_button.dart';
import '../../utils/shipping_member_storage.dart';
import '../../widgets/widgets.dart';
import 'common_circle_icon_button.dart';
import 'pack_button_visibility.dart';

class PackActionsRow extends StatelessWidget {
  final bool? isCourier;
  final bool? isPacking;
  final VoidCallback? onAddress;
  final VoidCallback? onPack;
  final VoidCallback? onEditAndPack;
  final VoidCallback? onAwb;
  final VoidCallback? onNotes;
  final VoidCallback? onUpdatePinCode;
  final VoidCallback? onUploadPhotos;
  final String? pinCode;
  final String? weight;

  const PackActionsRow({
    super.key,
    this.isCourier = false,
    this.isPacking = false,
    this.onAddress,
    this.onPack,
    this.onEditAndPack,this.onNotes,this.onAwb,this.onUpdatePinCode,this.onUploadPhotos,
    this.pinCode,
    this.weight,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        /// ADDRESS
        if (onAddress != null) ...[
          SizedBox(width: 0.6.w),
          PackButtonVisibility(
            child: CommonCircleIconButton(
              icon: Icons.location_city_sharp,
              tooltip: "Address",
              onTap: onAddress,
            ),
          ),
        ],

        /// PACK
        if (!ShippingMemberStorage.isAnitaUser && onPack != null) ...[
          SizedBox(width: 0.6.w),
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
        ],

        /// EDIT & PACK
        if (!ShippingMemberStorage.isAnitaUser &&
            onEditAndPack != null) ...[
          SizedBox(width: 0.6.w),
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
        ],

        if (onAwb != null)...[
          SizedBox(width: 0.6.w),
          CommonCircleIconButton(
            icon: Icons.local_shipping_outlined,
            tooltip: "AWB Details",
            onTap: onAwb,
          ),],
        if (onNotes != null) ...[
          SizedBox(width: 0.6.w),
           CommonCircleIconButton(
             icon: Icons.edit_note_outlined,
             tooltip: "Notes",
             onTap: onNotes,
           ),
        ],
        if (onUpdatePinCode != null) ...[
          SizedBox(width: 0.6.w),
          CommonCircleIconButton(
            icon: Icons.location_on_outlined,
            tooltip: "Update PinCode",
            onTap: onUpdatePinCode,
          ),
        ],
        if (onUploadPhotos != null) ...[
          SizedBox(width: 0.6.w),
          CommonCircleIconButton(
            icon: Icons.upload_file_outlined,
            tooltip: "Upload Package Photos",
            onTap: onUploadPhotos,
          ),
        ],
        /// COURIER
        if (isCourier ?? false) ...[
          SizedBox(width: 0.6.w),
          CourierButton(
            pinCode: pinCode ?? '',
            weight: double.tryParse(weight ?? '') ?? 0,
          ),
        ],
      ],
    );
  }
}
