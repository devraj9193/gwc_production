import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/model/supply_chain_models/raw_materials_model.dart';
import '../../../controller/providers/supply_chain_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/action_buttons/common_action_row.dart';
import '../../../widgets/action_buttons/common_item_buttons.dart';
import '../../../widgets/common_card.dart';
import '../../../widgets/common_dialog.dart';
import '../../../widgets/common_search_bar.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import '../../daily_check_screens/widgets/hover_scale_widget.dart';
import 'vendors_popup.dart';

class RawMaterialsList extends StatefulWidget {
  final List<SubItems> lst;
  final UserDetails? userDetails;

  const RawMaterialsList(
      {super.key, required this.lst, required this.userDetails});

  @override
  State<RawMaterialsList> createState() => _RawMaterialsListState();
}

class _RawMaterialsListState extends State<RawMaterialsList> {
  final TextEditingController searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    final provider = Provider.of<SupplyChainProvider>(context);

    final List<SubItems> filteredList =
        provider.filteredRawMaterials.where((item) {
      final search = searchController.text.toLowerCase();
      final matchesSearch = search.isEmpty ||
          (item.rawMaterialName ?? '').toLowerCase().contains(search);

      return matchesSearch;
    }).toList();

    Map<String, List<SubItems>> grouped = {};

    for (final item in filteredList) {
      final category = item.category?.categoryName ?? 'Others';

      grouped.putIfAbsent(category, () => []);
      grouped[category]!.add(item);
    }

    final bool isEmptyForType = grouped.isEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        actionBar(provider, isDesktop),
        Expanded(
          child: isEmptyForType
              ? _emptyTypeView()
              : ListView(
                  padding: EdgeInsets.symmetric(horizontal: 1.5.w),
                  children: grouped.entries.map((entry) {
                    final categoryName = entry.key;
                    final items = entry.value;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          categoryName,
                          style: TextStyle(
                            fontSize: fontSize12,
                            fontFamily: fontBold,
                            color: Colors.blue,
                          ),
                        ),
                        SizedBox(height: 1.h),
                        productView(
                            provider, items, isDesktop), // ✅ pass single color
                        SizedBox(height: 2.h),
                      ],
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }

  Widget actionBar(SupplyChainProvider provider, bool isDesktop) {
    return Padding(
      padding: EdgeInsets.only(right: 1.w),
      child: CommonTopActionBar(
        dropdown1: CommonDropdown(
          label: "All Category",
          fullWidth: isDesktop ? 20.w : 25.w,
          contentPaddingHeight: isDesktop ? 1.5 : 0.6,
          isFullBorder: true,
          showCheckIcon: false,
          value: provider.selectedCategory,
          priority: ["All Category", ...provider.categories],
          onChanged: provider.setCategory,
        ),
        dropdown2: CommonDropdown(
          label: "Weight Type",
          fullWidth: isDesktop ? 20.w : 25.w,
          contentPaddingHeight: isDesktop ? 1.5 : 0.6,
          isFullBorder: true,
          showCheckIcon: false,
          value: provider.selectedWeightType,
          priority: ["All Weight Type", ...provider.weightTypes],
          onChanged: provider.setWeightType,
        ),
        dropdown3: CommonDropdown(
          label: "Is Archive",
          fullWidth: isDesktop ? 20.w : 25.w,
          contentPaddingHeight: isDesktop ? 1.5 : 0.6,
          isFullBorder: true,
          showCheckIcon: false,
          value: provider.selectedArchive,
          priority: ["All Is Archive", "Yes", "No"],
          onChanged: provider.setArchive,
        ),
        searchWidget: CommonSearchBar(
          topPadding: 0,
          controller: searchController,
          onChanged: (_) => setState(() {}),
          onClear: () => setState(() {
            searchController.clear();
          }),
        ),
      ),
    );
  }

  Widget productView(
    SupplyChainProvider provider,
    List<SubItems> item,
    bool isDesktop,
  ) {
    return Wrap(
      spacing: 1.w,
      runSpacing: 2.h,
      children: List.generate(item.length, (idx) {
        final items = item[idx];
        final int current =
            int.tryParse(items.currentStock?.toString() ?? '0') ?? 0;
        final int threshold =
            int.tryParse(items.thresholdQty?.toString() ?? '0') ?? 0;

        final bool isLowStock = current < threshold;

        return HoverScaleWidget(
          child: SizedBox(
            width: isDesktop ? (100.w - 2.w) / 4.5 : double.infinity,
            child: CommonCard(
              borderClr: borderColor,
              backgroundColor: gWhiteColor,
              elevation: 3,
              shadowClr: gBlackColor,
              padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.5.h),
              margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
              child: Column(
                children: [
                  /// ---------------- Header ----------------
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ThumbnailView(
                        context: context,
                        imageUrl: items.rawMaterialThumbnail ?? '',
                        fileName: items.rawMaterialName ?? '',
                        width: 2.5.w,
                        height: 2.5.w,
                      ),
                      SizedBox(width: 1.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _detailRow(value: items.rawMaterialName ?? ''),
                            _detailRow(
                              value: items.rawMaterialAliasName ?? '',
                              font: fontBook,
                              size: fontSize09,
                              clr: gHintTextColor,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 1.h),

                  /// ---------------- Stock ----------------
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: EdgeInsets.only(left: 1.w),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _detailRow(
                              value: "$current ",
                              size:
                              isDesktop ? fontSize10 : fontSize11,
                              clr: isLowStock ? gSecondaryColor : gBlackColor,
                            ),
                            Row(
                              children: [
                                _detailRow(
                                  value: items.weightType?.unit ?? '',
                                  font: fontBook,
                                  size: isDesktop
                                      ? fontSize09
                                      : fontSize10,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      /// ---------------- Actions ----------------
                      Consumer<SupplyChainProvider>(
                        builder: (context, p, _) => CommonItemButtons(
                          vendorDetails: () {
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (context) => CommonDialog(
                                title: items.rawMaterialName ?? '',
                                width: 80,
                                isButtons: false,
                                content: RawMaterialVendorsPopup(items: items),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _detailRow({
    String? value,
    String? font = fontMedium,
    double? size,
    Color clr = gBlackColor,
  }) {
    return Text(
      value ?? '',
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: font ?? fontMedium,
        fontSize: size ?? fontSize12,
        color: clr,
      ),
    );
  }

  Widget _emptyTypeView() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 6.h,
            color: gHintTextColor,
          ),
          SizedBox(height: 1.5.h),
          Text(
            'No Raw Materials found',
            style: TextStyle(
              fontFamily: fontMedium,
              fontSize: fontSize14,
              color: gHintTextColor,
            ),
          ),
          SizedBox(height: 0.8.h),
          Text(
            'This category does not have any items yet',
            style: TextStyle(
              fontFamily: fontBook,
              fontSize: fontSize12,
              color: newLightGreyColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
