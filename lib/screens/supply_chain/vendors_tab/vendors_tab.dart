import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/model/supply_chain_models/vendors_model/get_vendor_list_model.dart';
import '../../../controller/providers/supply_chain_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/action_buttons/common_action_row.dart';
import '../../../widgets/action_buttons/common_item_buttons.dart';
import '../../../widgets/common_search_bar.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';
import '../../../widgets/text_field_widgets/common_drop_down.dart';
import 'vendor_details_popup.dart';

enum LicenseStatus { valid, expired, missing }

class VendorsTab extends StatefulWidget {
  final List<VendorList> vendors;
  final UserDetails? userDetails;
  const VendorsTab({super.key, required this.vendors, this.userDetails});

  @override
  State<VendorsTab> createState() => _VendorsTabState();
}

class _VendorsTabState extends State<VendorsTab> {
  final TextEditingController searchController = TextEditingController();
  Map<int, bool> switchStates = {};
  bool _initialized = false;
  List vendorTypes = ["Approved", "Pending"];
  String? selectedTypes;

  @override
  void initState() {
    super.initState();
    selectedTypes = vendorTypes.first;
  }

  bool matchesVendorType(VendorList item) {
    final status = item.isApproved?.trim();

    if (selectedTypes == "Pending") {
      return status == null || status.isEmpty || status == "0";
    }

    if (selectedTypes == "Approved") {
      return status == "1";
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper(context).isDesktop;
    final provider = Provider.of<SupplyChainProvider>(context);

    // 🔹 Initialize toggle states from API (once)
    if (!_initialized && widget.vendors.isNotEmpty) {
      for (final item in widget.vendors) {
        if (item.id != null) {
          switchStates[item.id!] = item.isArchived == "1";
        }
      }
      _initialized = true;
    }

    final List<VendorList> filteredList = widget.vendors.where((item) {
      final search = searchController.text.toLowerCase();

      final matchesSearch = search.isEmpty ||
          (item.vendorName ?? '').toLowerCase().contains(search);

      final matchesCategory =
          provider.selectedVendorCategory == 'All Category' ||
              (item.vendorCategory?.categoryName ==
                  provider.selectedVendorCategory);

      final matchesType = matchesVendorType(item);

      return matchesSearch && matchesCategory && matchesType;
    }).toList();

    /// ✅ GROUP BY CATEGORY NAME
    final Map<String, List<VendorList>> grouped = {};
    for (final item in filteredList) {
      final category = item.vendorCategory?.categoryName ?? 'Others';
      grouped.putIfAbsent(category, () => []);
      grouped[category]!.add(item);
    }

    int pendingCount = widget.vendors.where((item) {
      final search = searchController.text.toLowerCase();

      final matchesSearch = search.isEmpty ||
          (item.vendorName ?? '').toLowerCase().contains(search);

      final matchesCategory =
          provider.selectedVendorCategory == 'All Category' ||
              (item.vendorCategory?.categoryName ==
                  provider.selectedVendorCategory);

      return matchesSearch && matchesCategory && item.isApproved == "0";
    }).length;

    int approvedCount = widget.vendors.where((item) {
      final search = searchController.text.toLowerCase();

      final matchesSearch = search.isEmpty ||
          (item.vendorName ?? '').toLowerCase().contains(search);

      final matchesCategory =
          provider.selectedVendorCategory == 'All Category' ||
              (item.vendorCategory?.categoryName ==
                  provider.selectedVendorCategory);

      return matchesSearch && matchesCategory && item.isApproved == "1";
    }).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return isDesktop

                /// 🖥 DESKTOP → SAME ROW
                ? Padding(
                    padding: EdgeInsets.symmetric(horizontal: 1.w),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          flex: 2,
                          child: _vendorTypeTabs(approvedCount, pendingCount),
                        ),
                        SizedBox(width: 1.w),
                        Expanded(
                          flex: 5,
                          child: _actionBar(provider, isDesktop),
                        ),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _actionBar(provider, isDesktop),
                      _vendorTypeTabs(approvedCount, pendingCount),
                    ],
                  );
          },
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 1.5.w),
            // Inside your ListView.builder or groupedByCategory.entries.map:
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
                      color: Colors
                          .blue, // optional: show category name in same color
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

  Widget _vendorTypeTabs(int approvedCount, int pendingCount) {
    return SizedBox(
      height: 6.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: vendorTypes.length,
        // padding: EdgeInsets.only(left: 1.w, top: 1.h),
        itemBuilder: (context, index) {
          final category = vendorTypes[index];
          final isSelected = selectedTypes == category;
          final count = category == "Pending" ? pendingCount : approvedCount;

          return InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () {
              setState(() {
                selectedTypes = category;
              });
            },
            child: Container(
              margin: EdgeInsets.only(right: 1.w),
              padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? kNumberCircleRed.withAlpha(AlphaHelper.fromOpacity(0.1))
                    : gWhiteColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  "$category ($count)",
                  style: TextStyle(
                    fontSize: fontSize11,
                    fontFamily: isSelected ? fontMedium : fontBook,
                    color: isSelected ? gSecondaryColor : gBlackColor,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _actionBar(SupplyChainProvider provider,  bool isDesktop) {
    return CommonTopActionBar(
      dropdown1: CommonDropdown(
        label: "All Category",
        fullWidth: isDesktop ? 25.w : 40.w,
        contentPaddingHeight: isDesktop ? 1.5 : 0.6,
        isFullBorder: true,
        showCheckIcon: false,
        value: provider.selectedVendorCategory,
        priority: provider.vendorCategoryNames,
        onChanged: provider.setVendorCategory,
      ),
      searchWidget: CommonSearchBar(
        topPadding: 0,
        controller: searchController,
        onChanged: (_) => setState(() {}),
        onClear: () => searchController.clear(),
      ),
    );
  }

  Widget productView(SupplyChainProvider provider, List<VendorList> items,
      bool isDesktop) {
    // fixed palette
    final List<Color> categoryColors = [
      // Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.indigo,
      Colors.brown,
    ];

    // map to keep same color for same sub-category
    final Map<String, Color> subCategoryColorMap = {};
    int colorIndex = 0;

    Color getColorForSubCategory(String name) {
      if (!subCategoryColorMap.containsKey(name)) {
        subCategoryColorMap[name] =
            categoryColors[colorIndex++ % categoryColors.length];
      }
      return subCategoryColorMap[name]!;
    }

    return items.isEmpty
        ? const Center(child: Text('No Vendors available.'))
        : Wrap(
            spacing: 1.w,
            runSpacing: 2.h,
            children: List.generate(items.length, (idx) {
              final product = items[idx];
              // check archived
              final bool isArchived = product.isArchived == "1";

              final subCategoryName =
                  product.vendorSubCategory?.subCategoryName ?? 'Uncategorized';

              // ✅ SAME sub-category → SAME color
              final categoryColor = getColorForSubCategory(subCategoryName);

              return SizedBox(
                width: isDesktop
                    ? (100.w - 2.w) / 3.3 :double.maxFinite,
                child: GestureDetector(
                  onTap: () {},
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 0.5.w, vertical: 1.5.h),
                    decoration: BoxDecoration(
                      color: isArchived ? gBgColor : gWhiteColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border(
                        left: BorderSide(
                          color: categoryColor,
                          width: 5,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: gGreyColor
                              .withAlpha(AlphaHelper.fromOpacity(0.3)),
                          blurRadius: 3,
                          offset: Offset(1, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ThumbnailView(
                              context: context,
                              imageUrl: product.thumbnail ?? '',
                              fileName: product.vendorName ?? '',
                              width: 2.5.w,
                              height: 2.5.w,
                            ),
                            SizedBox(width: 1.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.vendorName ?? '',
                                    style: TextStyle(
                                      fontFamily: fontMedium,
                                      fontSize: fontSize12,
                                      color: gBlackColor,
                                    ),
                                  ),
                                  Text(
                                    product.vendorSubCategory
                                            ?.subCategoryName ??
                                        '',
                                    style: TextStyle(
                                      fontFamily: fontBook,
                                      fontSize: fontSize10,
                                      color: gBlackColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 1.h),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            licenseExpiryRow(
                              product.licenseExpiryDate ?? '',
                            ),
                            Text(
                              [
                                if (product.creditPeriodDays != null)
                                  "${product.creditPeriodDays} Days",
                                if (product.creditThresholdRs != null)
                                  "Rs.${product.creditThresholdRs}",
                              ].join(" | "),
                              style: TextStyle(
                                fontFamily: fontBook,
                                fontSize: fontSize09,
                                color: gBlackColor,
                              ),
                            ),
                            Consumer<SupplyChainProvider>(
                              builder: (context, p, _) => CommonItemButtons(
                                vendorDetails: () {
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (_) =>
                                        VendorDetailsPopup(product: product),
                                  );
                                },
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                ),
              );
            }),
          );
  }

  LicenseStatus getLicenseStatus(String? expiryDate) {
    if (expiryDate == null || expiryDate.isEmpty) {
      return LicenseStatus.missing;
    }

    try {
      final expiry = DateTime.parse(expiryDate);
      final today = DateTime.now();

      if (expiry.isAfter(DateTime(today.year, today.month, today.day))) {
        return LicenseStatus.valid;
      } else {
        return LicenseStatus.expired;
      }
    } catch (e) {
      return LicenseStatus.missing;
    }
  }

  Widget licenseExpiryRow(String expiryDate) {
    final status = getLicenseStatus(expiryDate);

    IconData icon;
    Color color;

    switch (status) {
      case LicenseStatus.valid:
        icon = Icons.check_circle;
        color = gPrimaryColor;
        break;

      case LicenseStatus.expired:
        icon = Icons.error;
        color = gSecondaryColor;
        break;

      case LicenseStatus.missing:
        icon = Icons.error; // !
        color = gSecondaryColor;
    }

    return Row(
      children: [
        if (expiryDate != "null" && expiryDate.isNotEmpty)
          Text(
            expiryDate,
            style: TextStyle(
              fontFamily: fontBook,
              fontSize: fontSize09,
              color: gBlackColor,
            ),
          ),
        SizedBox(width: 0.3.w),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Icon(icon, color: gWhiteColor, size: 1.5.h),
        ),
      ],
    );
  }
}
