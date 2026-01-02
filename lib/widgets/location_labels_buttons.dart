import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../common_widget/button/button_widget.dart';
import '../../utils/constants.dart';
import '../controller/providers/ship_rocket_orders_provider.dart';

class LocationLabelsButtons extends StatelessWidget {
  final String? orderId;
  final String? courier;
  final List<int> shipmentIds;
  final String? awb;
  final String tabIndex;
  final bool showAmazonLabel;
  final bool showOtherLabel;
  final bool showAllLabels;
  final bool showTrackIcon;
  final bool showSingleLabel;

  const LocationLabelsButtons({
    Key? key,
    this.orderId,
    this.courier,
    required this.shipmentIds,
    this.awb,
    this.showAmazonLabel = false,
    this.showOtherLabel = false,
    this.showAllLabels = false,
    this.showTrackIcon = false,
    this.showSingleLabel = false,
    required this.tabIndex,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ShipRocketOrdersProvider>(context);
    final isMobile = MediaQuery.of(context).size.shortestSide < 600;

    return Row(
      children: [
        if (showAmazonLabel)
          ButtonWidget(
            text: "Amazon Label",
            isLabel: true,
            onPressed: provider.isLabelLoadingMap["Amazon"] == true
                ? () {}
                : () async {
                    await provider.fetchLabels(
                      context: context,
                      shipmentId: shipmentIds,
                      id: "Amazon",
                      courier: "Amazon",
                      isAllLabel: true,
                      tabIndex: tabIndex,
                    );
                  },
            isLoading: provider.isLabelLoadingMap["Amazon"] == true,
            // buttonWidth: isMobile ? 25.w : 12.w,
            radius: 6,
          ),
        if (showOtherLabel) SizedBox(width: 1.w),
        if (showOtherLabel)
          ButtonWidget(
            text: "Other Labels",
            isLabel: true,
            onPressed: provider.isLabelLoadingMap["Other"] == true
                ? () {}
                : () async {
                    await provider.fetchLabels(
                      context: context,
                      shipmentId: shipmentIds,
                      id: "Other",
                      courier: "Other",
                      isAllLabel: true,
                      tabIndex: tabIndex,
                    );
                  },
            isLoading: provider.isLabelLoadingMap["Other"] == true,
            // buttonWidth: isMobile ? 24.w : 12.w,
            radius: 6,
          ),
        if (showAllLabels) SizedBox(width: 1.w),
        if (showAllLabels)
          ButtonWidget(
            text: "All Labels",
            isLabel: true,
            onPressed: provider.isLabelLoadingMap[orderId] == true
                ? () {}
                : () async {
                    await provider.fetchLabels(
                      context: context,
                      shipmentId: shipmentIds,
                      id: orderId.toString(),
                      courier: courier.toString(),
                      isAllLabel: true,
                      tabIndex: tabIndex,
                    );
                  },
            isLoading: provider.isLabelLoadingMap[orderId] == true,
            // buttonWidth: isMobile ? 18.w : 10.w,
            radius: 6,
          ),
        if (showSingleLabel)
          ButtonWidget(
            text: "Label",
            isLabel: true,
            onPressed: provider.isLabelLoadingMap[orderId] == true
                ? () {}
                : () async {
                    await provider.fetchLabels(
                      context: context,
                      shipmentId: shipmentIds,
                      id: orderId.toString(),
                      courier: courier.toString(),
                      tabIndex: tabIndex,
                    );
                  },
            isLoading: provider.isLabelLoadingMap[orderId] == true,
            // buttonWidth: isMobile ? 15.w : 7.w,
            radius: 6,
          ),
        SizedBox(width: 1.w),
        if (showTrackIcon)
          GestureDetector(
            onTap: () async {
              if (awb != null && awb!.isNotEmpty) {
                final path = "https://shiprocket.co/tracking/$awb";
                if (!await launchUrl(Uri.parse(path))) {
                  throw Exception('Could not launch $path');
                }
              }
            },
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                  color: gSecondaryColor, shape: BoxShape.circle),
              child: Icon(
                Icons.location_on,
                color: gWhiteColor,
                size: 2.h,
              ),
            ),
          ),
      ],
    );
  }
}
