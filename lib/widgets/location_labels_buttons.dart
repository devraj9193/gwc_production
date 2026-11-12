import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../controller/providers/ship_rocket_orders_provider.dart';
import '../common_widget/button/common_circle_icon_button.dart';
import '../common_widget/button/pack_action_row.dart';
import '../common_widget/button/pack_button_visibility.dart';

class LocationLabelsButtons extends StatelessWidget {
  final String? orderId;
  final String? labelOrderId;
  final String? courier;
  final List<int> shipmentIds;
  final String? awb;
  final String from;
  final String tabIndex;
  final bool showAmazonLabel;
  final bool showOtherLabel;
  final bool showAllLabels;
  final bool showTrackIcon;
  final bool showSingleLabel;
  final VoidCallback? onPack;
  final VoidCallback? onSingleLabel;
  final VoidCallback? onAddress;
  final VoidCallback? onAwb;
  final VoidCallback? onNotes;
  final VoidCallback? onUploadPhotos;
  final VoidCallback? onUploadPdf;

  const LocationLabelsButtons({
    super.key,
    this.orderId,
    this.labelOrderId,
    this.courier,
    required this.shipmentIds,
    this.awb,
    this.showAmazonLabel = false,
    this.showOtherLabel = false,
    this.showAllLabels = false,
    this.showTrackIcon = false,
    this.showSingleLabel = false,
    required this.tabIndex,
    required this.from,
    this.onSingleLabel,
    this.onPack,
    this.onAddress,
    this.onAwb,
    this.onNotes,
    this.onUploadPhotos,
    this.onUploadPdf,
  });

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ShipRocketOrdersProvider>(context);

    return Row(
      children: [
        /// ADDRESS
        if (onAddress != null)
          CommonCircleIconButton(
            icon: Icons.location_city_sharp,
            tooltip: "Address",
            onTap: onAddress,
          ),
        if (onAwb != null) ...[
          SizedBox(width: 0.6.w),
          CommonCircleIconButton(
            icon: Icons.local_shipping_outlined,
            tooltip: "AWB Details",
            onTap: onAwb,
          ),
        ],
        if (onNotes != null) ...[
          SizedBox(width: 0.6.w),
          CommonCircleIconButton(
            icon: Icons.edit_note_outlined,
            tooltip: "Notes",
            onTap: onNotes,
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
        if (onUploadPdf != null) ...[
          SizedBox(width: 0.6.w),
          CommonCircleIconButton(
            icon: Icons.picture_as_pdf_outlined,
            tooltip: "Upload PDF",
            onTap: onUploadPdf,
          ),
        ],
        /// AMAZON LABEL
        if (showAmazonLabel)
          CommonCircleIconButton(
            icon: Icons.inventory_2_outlined,
            tooltip: "Amazon Label",
            onTap: provider.isLabelLoadingMap["Amazon"] == true
                ? null
                : () async {
                    await provider.fetchLabels(
                      context: context,
                      shipmentId: shipmentIds,
                      id: "Amazon",
                      courier: "Amazon",
                      isAllLabel: true,
                      tabIndex: tabIndex,
                      from: from,
                    );
                  },
          ),

        if (showOtherLabel) SizedBox(width: 0.6.w),

        /// OTHER LABELS
        if (showOtherLabel)
          CommonCircleIconButton(
            icon: Icons.layers_outlined,
            tooltip: "Other Labels",
            onTap: provider.isLabelLoadingMap["Other"] == true
                ? null
                : () async {
                    await provider.fetchLabels(
                      context: context,
                      shipmentId: shipmentIds,
                      id: "Other",
                      courier: "Other",
                      isAllLabel: true,
                      tabIndex: tabIndex,
                      from: from,
                    );
                  },
          ),

        /// ALL LABELS
        if (showAllLabels)
          CommonCircleIconButton(
            icon: Icons.description_outlined,
            tooltip: "All Labels",
            onTap: provider.isLabelLoadingMap[orderId] == true
                ? null
                : () async {
                    await provider.fetchLabels(
                      context: context,
                      shipmentId: shipmentIds,
                      id: orderId.toString(),
                      courier: courier.toString(),
                      isAllLabel: true,
                      tabIndex: tabIndex,
                      from: from,
                    );
                  },
          ),

        if (showSingleLabel) SizedBox(width: 0.6.w),

        /// SINGLE LABEL
        if (onSingleLabel != null) ...[
          SizedBox(width: 0.6.w),
          CommonCircleIconButton(
            icon: Icons.receipt_long_outlined,
            tooltip: "Label",
            onTap: onSingleLabel,
          ),
        ],
        if (showSingleLabel)
          CommonCircleIconButton(
            icon: Icons.receipt_long_outlined,
            tooltip: "Label",
            onTap: provider.isLabelLoadingMap[orderId] == true
                ? null
                : () async {
                    await provider.fetchLabels(
                      context: context,
                      shipmentId: shipmentIds,
                      id: orderId.toString(),
                      courier: courier.toString(),
                      tabIndex: tabIndex,
                      from: from,
                    );
                  },
          ),
        PackActionsRow(
          onPack: onPack,
        ),
        if (showTrackIcon) SizedBox(width: 0.6.w),

        /// TRACK
        if (showTrackIcon)
          CommonCircleIconButton(
            icon: Icons.location_on,
            tooltip: "Track Shipment",
            onTap: () async {
              final trackingAwb = awb!.trim();
              final path = "https://shiprocket.co/tracking/$trackingAwb";
              await launchUrl(Uri.parse(path));
            },
          ),
      ],
    );
  }
}
