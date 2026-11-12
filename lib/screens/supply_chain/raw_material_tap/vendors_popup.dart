import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/supply_chain_models/raw_materials_model.dart';
import '../../../controller/providers/procurement_provider.dart';
import '../../../controller/providers/supply_chain_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/common_empty_state.dart';
import '../../../widgets/loading_indicator.dart';
import '../../../widgets/table_widgets/cell_widget.dart';
import '../../../widgets/table_widgets/common_table.dart';

class RawMaterialVendorsPopup extends StatefulWidget {
  final SubItems items;
  const RawMaterialVendorsPopup({super.key, required this.items});

  @override
  State<RawMaterialVendorsPopup> createState() =>
      _RawMaterialVendorsPopupState();
}

class _RawMaterialVendorsPopupState extends State<RawMaterialVendorsPopup> {
  final double rowHeight = 56;
  double _calculateTableHeight = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = Provider.of<SupplyChainProvider>(context, listen: false);

      await provider.fetchRawMaterialVendors(
        context,
        widget.items.id.toString(),
      );
      const double headerHeight = 56;
      _calculateTableHeight =
          headerHeight + (provider.rawMaterialVendorsList!.length * rowHeight);
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;

    return Consumer<SupplyChainProvider>(
      builder: (context, provider, child) {
        final vendors = provider.rawMaterialVendorsList ?? [];

        if (provider.isLoading(
          SupplyChainLoadingType.rawMaterialVendors,
        )) {
          return SizedBox(
            height: 40.h,
            child: const Center(child: LoadingIndicator()),
          );
        }

        if (vendors.isEmpty) {
          return SizedBox(
            height: 40.h,
            child: const CommonEmptyState(
              title: 'No Vendors Found',
              message:
              'No vendors are currently available for this raw material.',
              icon: Icons.storefront_outlined,
            ),
          );
        }

        return isDesktop ? Container(
          height: _calculateTableHeight,
          margin: EdgeInsets.only(bottom: 4.h),
          child: purchaseExpandableTable(provider),
        ) : Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.75,
          ),
          margin: EdgeInsets.only(bottom: 2.h),
          child:_buildMobileVendorList(provider, vendors),
        );
      },
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Consumer<SupplyChainProvider>(
  //     builder: (context, provider, child) {
  //       final ordered = provider.rawMaterialVendorsList ?? [];
  //
  //       if (provider.isLoading(SupplyChainLoadingType.rawMaterialVendors)) {
  //         return SizedBox(
  //           height: 40.h,
  //           child: const Center(child: LoadingIndicator()),
  //         );
  //       }
  //
  //       if (ordered.isEmpty) {
  //         return SizedBox(
  //           height: 40.h,
  //           child: const Center(child: Text("No Vendors found")),
  //         );
  //       }
  //       return Container(
  //         height: _calculateTableHeight,
  //         margin: EdgeInsets.only(bottom: 4.h),
  //         child: purchaseExpandableTable(provider),
  //       );
  //     },
  //   );
  // }

  Widget purchaseExpandableTable(SupplyChainProvider provider) {
    return Center(
      child: IntrinsicWidth(
        child: CommonTable(
          headerColor: gSecondaryColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
          headers: const [
            "Vendor Name",
            "Price/Unit",
            "Unit",
            "Delivery Days",
            "Shelf Life",
            "MOQ",
            "Action",
          ],
          columnWidths: [
            260,
            140,
            120,
            120,
            120,
            120,
            140,
          ],
          rows: provider.rawMaterialVendorsList!.map((item) {
            return [
              CellWidget(text: item.vendorName ?? ''),
              CellWidget(text: item.pricePerUnit ?? ''),
              CellWidget(text: item.unit),
              CellWidget(text: item.deliveryDays ?? ''),
              CellWidget(text: item.shelfLife ?? ''),
              CellWidget(text: item.moq ?? ''),
              CellWidget(
                showWidget: true,

                isLoading: provider.updatingPrimaryIds
                    .contains(item.mappedId.toString()),

                isPrimary: item.isPrimary == "1",

                onMarkAsPrimary: () async {
                  final newValue = item.isPrimary == "1" ? "0" : "1";

                  final Map<String, String> details = {
                    "id": item.mappedId.toString(),
                    "is_primary": newValue,
                  };

                  await provider.updateRawMaterialVendorPrimary(
                    context: context,
                    details: details,
                    rawMaterialId: item.rawMaterialId.toString(),
                  );
                },

                onCall: () async {
                  final call = Provider.of<ProcurementProvider>(context);
                  call.callVendor(
                    context: context,
                    toNUmber: item.vendorPhone ?? '',
                  );
                },
              ),
            ];
          }).toList(),
          cellColorCondition: (row, col, cell) {
            final item = provider.rawMaterialVendorsList![row];

            if (item.isPrimary == "1") {
              return kNumberCircleGreen; // light green
            }

            return gWhiteColor;
          },
        ),
      ),
    );
  }

  Widget _buildMobileVendorList(
      SupplyChainProvider provider,
      List<dynamic> vendors,
      ) {
    final procurementProvider = Provider.of<ProcurementProvider>(
      context,
      listen: false,
    );

    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
      itemCount: vendors.length,
      separatorBuilder: (_, __) => SizedBox(height: 1.2.h),
      itemBuilder: (context, index) {
        final item = vendors[index];
        final isPrimary = item.isPrimary == '1';
        final isUpdating = provider.updatingPrimaryIds.contains(
          item.mappedId.toString(),
        );

        return TweenAnimationBuilder<double>(
          key: ValueKey(item.mappedId.toString()),
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: 250 + (index % 5) * 60),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 12 * (1 - value)),
                child: child,
              ),
            );
          },
          child: Container(
            padding: EdgeInsets.all(3.5.w),
            decoration: BoxDecoration(
              color: isPrimary ? kNumberCircleGreen : gWhiteColor,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: isPrimary
                    ? Colors.green.withAlpha(100)
                    : borderColor,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(8),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // VENDOR NAME
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(2.5.w),
                      decoration: BoxDecoration(
                        color: Colors.green.withAlpha(20),
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(
                        Icons.storefront_outlined,
                        color: Colors.green.shade700,
                        size: 23,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Text(
                        item.vendorName ?? '-',
                        style: TextStyle(
                          fontSize: fontSize12,
                          fontFamily: fontBold,
                          color: gBlackColor,
                        ),
                      ),
                    ),
                    if (isPrimary)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 2.5.w,
                          vertical: 0.7.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withAlpha(25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              color: Colors.green,
                              size: 14,
                            ),
                            SizedBox(width: 1.w),
                            Text(
                              'Primary',
                              style: TextStyle(
                                fontSize: fontSize09,
                                fontFamily: fontBold,
                                color: Colors.green.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),

                SizedBox(height: 2.h),
                Divider(color: borderColor, height: 1),
                SizedBox(height: 1.5.h),

                // PRICE
                Row(
                  children: [
                    Icon(
                      Icons.currency_rupee_rounded,
                      size: 17,
                      color: gSecondaryColor,
                    ),
                    SizedBox(width: 1.5.w),
                    Text(
                      'Price / Unit',
                      style: TextStyle(
                        fontSize: fontSize10,
                        fontFamily: fontBook,
                        color: gHintTextColor,
                      ),
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        item.pricePerUnit ?? '-',
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          fontSize: fontSize12,
                          fontFamily: fontBold,
                          color: gSecondaryColor,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 1.5.h),

                // VENDOR DETAILS
                Row(
                  children: [
                    Expanded(
                      child: _vendorInfo(
                        Icons.straighten_outlined,
                        'Unit',
                        item.unit?.toString() ?? '-',
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: _vendorInfo(
                        Icons.local_shipping_outlined,
                        'Delivery',
                        '${item.deliveryDays ?? '-'} days',
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 1.5.h),

                Row(
                  children: [
                    Expanded(
                      child: _vendorInfo(
                        Icons.hourglass_bottom_rounded,
                        'Shelf Life',
                        item.shelfLife ?? '-',
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: _vendorInfo(
                        Icons.inventory_2_outlined,
                        'MOQ',
                        item.moq ?? '-',
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 2.h),

                // ACTIONS
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isUpdating
                            ? null
                            : () async {
                          final details = <String, String>{
                            'id': item.mappedId.toString(),
                            'is_primary': isPrimary ? '0' : '1',
                          };

                          await provider.updateRawMaterialVendorPrimary(
                            context: context,
                            details: details,
                            rawMaterialId:
                            item.rawMaterialId.toString(),
                          );
                        },
                        icon: isUpdating
                            ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: gSecondaryColor,
                          ),
                        )
                            : Icon(
                          isPrimary
                              ? Icons.star_outline_rounded
                              : Icons.star_rounded,
                          size: 18,
                        ),
                        label: Text(
                          isPrimary ? 'Remove Primary' : 'Set Primary',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: gSecondaryColor,
                          side: BorderSide(
                            color: gSecondaryColor.withAlpha(100),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 1.2.h),
                        ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await procurementProvider.callVendor(
                            context: context,
                            toNUmber: item.vendorPhone ?? '',
                          );
                        },
                        icon: const Icon(Icons.call_outlined, size: 17),
                        label: const Text('Call Vendor'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: gSecondaryColor,
                          foregroundColor: gWhiteColor,
                          padding: EdgeInsets.symmetric(vertical: 1.2.h),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _vendorInfo(
      IconData icon,
      String label,
      String value,
      ) {
    return Container(
      padding: EdgeInsets.all(2.5.w),
      decoration: BoxDecoration(
        color: gBgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: gSecondaryColor),
              SizedBox(width: 1.w),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: fontSize09,
                    fontFamily: fontMedium,
                    color: gHintTextColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 0.7.h),
          Text(
            value.isEmpty ? '-' : value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: fontSize11,
              fontFamily: fontBold,
              color: gBlackColor,
            ),
          ),
        ],
      ),
    );
  }
}
