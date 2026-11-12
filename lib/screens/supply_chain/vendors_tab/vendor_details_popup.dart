import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../controller/model/supply_chain_models/vendors_model/get_vendor_list_model.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/certificate_viewer.dart';
import '../../../widgets/iamge_picker_widget/thumbnail_view.dart';

class VendorDetailsPopup extends StatefulWidget {
  final VendorList product;
  const VendorDetailsPopup({super.key, required this.product});

  @override
  State<VendorDetailsPopup> createState() => _VendorDetailsPopupState();
}

class _VendorDetailsPopupState extends State<VendorDetailsPopup>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final tabs = const [
    "Profile",
    "Registration Details",
    "Shipping Details",
    "Bank Details",
    "FSSAI Certificate",
    "GST Certificate",
    "Associated Categories",
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final isMobile = screen.width < 600;

    final dialogWidth = screen.width < 1100
        ? screen.width * 0.95
        : 1050.0;

    final dialogHeight = screen.height * 0.90;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: isMobile ? 2.w : 3.w,
        vertical: 2.h,
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        width: dialogWidth,
        height: dialogHeight,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(isMobile ? 18 : 22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 35,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          children: [
            // HEADER
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 4.w : 2.w,
                vertical: isMobile ? 1.8.h : 1.5.h,
              ),
              decoration: BoxDecoration(
                color: gWhiteColor,
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.shade200,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(isMobile ? 2.5.w : 10),
                    decoration: BoxDecoration(
                      color: gSecondaryColor.withAlpha(18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.storefront_rounded,
                      color: gSecondaryColor,
                      size: isMobile ? 22 : 26,
                    ),
                  ),
                  SizedBox(width: isMobile ? 3.w : 1.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Vendor Details',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isMobile ? 15.sp : 16,
                            fontFamily: fontBold,
                            color: gBlackColor,
                          ),
                        ),
                        SizedBox(height: 0.3.h),
                        Text(
                          widget.product.vendorName?.trim().isNotEmpty == true
                              ? widget.product.vendorName!
                              : 'Vendor profile and business information',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: isMobile ? 10.sp : 12,
                            fontFamily: fontBook,
                            color: gHintTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(10),
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          Icons.close_rounded,
                          size: isMobile ? 20 : 22,
                          color: gBlackColor,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // TAB BAR
            Container(
              color: gWhiteColor,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 2.w : 1.w,
                vertical: 1.h,
              ),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                dividerColor: Colors.transparent,
                indicatorColor: Colors.transparent,
                labelPadding: EdgeInsets.only(
                  right: isMobile ? 2.w : 10,
                ),
                onTap: (_) => setState(() {}),
                tabs: List.generate(
                  tabs.length,
                      (index) => _TabItem(
                    title: tabs[index],
                    isActive: _tabController.index == index,
                  ),
                ),
              ),
            ),

            Divider(
              height: 1,
              thickness: 1,
              color: Colors.grey.shade200,
            ),

            // TAB CONTENT
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  profileTab(),
                  regTab(),
                  shippingTab(),
                  bankTab(),
                  certificateTab(),
                  gstTab(),
                  associatedCategoriesTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Dialog(
  //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  //     child: Container(
  //       width: 70.w,
  //       decoration: BoxDecoration(
  //         borderRadius: BorderRadius.circular(8),
  //         color: Colors.white,
  //       ),
  //       child: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           // ---------- TITLE ----------
  //           Padding(
  //             padding: EdgeInsets.only(top: 1.5.h, left: 2.w, right: 1.w),
  //             child: Row(
  //               mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //               children: [
  //                 Text(
  //                   "Product Vendor Details",
  //                   style: TextStyle(
  //                     fontFamily: fontMedium,
  //                     fontSize: fontSize14,
  //                     color: gBlackColor,
  //                   ),
  //                 ),
  //                 IconButton(
  //                   onPressed: () => Navigator.pop(context),
  //                   icon: Icon(Icons.close, color: gBlackColor, size: 3.h),
  //                 ),
  //               ],
  //             ),
  //           ),
  //
  //           Container(
  //             height: 2,
  //             decoration: BoxDecoration(
  //               color: gWhiteColor,
  //               border: Border.all(
  //                 color: kLineColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
  //                 width: 2,
  //               ),
  //             ),
  //           ),
  //
  //           TabBar(
  //             controller: _tabController,
  //             isScrollable: true,
  //             indicatorColor: Colors.transparent,
  //             tabAlignment: TabAlignment.start,
  //             dividerColor: Colors.transparent,
  //             labelPadding: EdgeInsets.only(
  //                 left: 1.5.w, right: 0.w, top: 1.h, bottom: 0.h),
  //             tabs: List.generate(
  //               tabs.length,
  //               (index) => _TabItem(
  //                 title: tabs[index],
  //                 isActive: _tabController.index == index,
  //               ),
  //             ),
  //             onTap: (_) => setState(() {}),
  //           ),
  //           Container(
  //             height: 2,
  //             decoration: BoxDecoration(
  //               color: gWhiteColor,
  //               border: Border.all(
  //                 color: kLineColor.withAlpha(AlphaHelper.fromOpacity(0.2)),
  //                 width: 2,
  //               ),
  //             ),
  //           ),
  //           Expanded(
  //             child: TabBarView(
  //               controller: _tabController,
  //               children: [
  //                 profileTab(),
  //                 regTab(),
  //                 shippingTab(),
  //                 bankTab(),
  //                 certificateTab(),
  //                 gstTab(),
  //                 associatedCategoriesTab(),
  //               ],
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Widget profileTab() {
    return CommonProfileCard(
      title: "Vendor Profile",
      children: [
        CommonInfoRow(
          label: "Vendor Name",
          ans: widget.product.vendorName ?? '',
        ),
        CommonInfoRow(
          label: "Vendor Category",
          ans: widget.product.vendorCategory?.categoryName ?? '',
        ),
        CommonInfoRow(
          label: "Vendor Sub Category",
          ans: widget.product.vendorSubCategory?.subCategoryName ?? '',
        ),
        CommonInfoRow(
          label: "Supplier Code",
          ans: widget.product.supplierCode ?? '',
        ),
        CommonInfoRow(
          label: "Contact Person",
          ans: widget.product.contactPersonName ?? '',
        ),

        /// Phone row with call button
        CommonInfoRow(
          label: "Phone",
          ans: widget.product.phoneNumber ?? '',
          value: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF17A2B8),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Row(
              children: [
                Icon(Icons.call, color: Colors.white, size: 14),
                SizedBox(width: 4),
                Text(
                  "Call",
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          ),
        ),

        CommonInfoRow(
          label: "Email",
          ans: widget.product.emailId ?? '',
        ),
      ],
    );
  }

  Widget regTab() {
    return CommonProfileCard(
      title: "Registration Details",
      children: [
        CommonInfoRow(
          label: "FSSAI License",
          ans: widget.product.fssaiLicenseNumber ?? '',
        ),
        CommonInfoRow(
          label: "License Expiry",
          ans: widget.product.licenseExpiryDate ?? '',
        ),
        CommonInfoRow(
          label: "GST Number",
          ans: widget.product.gstNumber ?? '',
        ),
        CommonInfoRow(
          label: "PAN Number",
          ans: widget.product.panNumber ?? '',
        ),
      ],
    );
  }

  Widget shippingTab() {
    return CommonProfileCard(
      title: "Shipping Details",
      children: [
        CommonInfoRow(
          label: "Shipping Via",
          ans: widget.product.shippingVia ?? '',
        ),
        CommonInfoRow(
          label: "Shipping Terms",
          ans: widget.product.shippingTerms ?? '',
        ),
        CommonInfoRow(
          label: "Terms and Conditions",
          ans: widget.product.termsAndCondition ?? '',
        ),
      ],
    );
  }

  Widget bankTab() {
    return CommonProfileCard(
      title: "Bank Details",
      children: [
        CommonInfoRow(
          label: "Account No",
          ans: widget.product.bankDetails?.accountNo ?? '',
        ),
        CommonInfoRow(
          label: "IFSC Code",
          ans: widget.product.bankDetails?.ifscCode ?? '',
        ),
        CommonInfoRow(
          label: "UPI ID",
          ans: widget.product.bankDetails?.upiId ?? '',
        ),
      ],
    );
  }

  Widget certificateTab() {
    return CommonProfileCard(
      title: "FSSAI Certificate",
      children: [
        CertificateViewer(
          url: widget.product.documents?.fssaiCertificate,
        ),
      ],
    );
  }

  Widget gstTab() {
    return CommonProfileCard(
      title: "GST Certificate",
      children: [
        CertificateViewer(
          url: widget.product.documents?.gstCertificate,
        ),
      ],
    );
  }

  Widget associatedCategoriesTab() {
    final responsive = ResponsiveHelper(context);
    final list = widget.product.associatedCategories ?? [];

    if (list.isEmpty) {
      return const CommonProfileCard(
        title: "Associated Categories",
        children: [
          Center(child: Text("No Associated Categories Found")),
        ],
      );
    }

    return CommonProfileCard(
      title: "Associated Categories",
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 600;

            final crossAxisCount = constraints.maxWidth >= 900
                ? 3
                : constraints.maxWidth >= 560
                ? 2
                : 1;

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: list.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: isMobile ? 92 : 105,
              ),
              itemBuilder: (context, index) {
                final category = list[index];

                return TweenAnimationBuilder<double>(
                  key: ValueKey(category.categoryName ?? index),
                  tween: Tween(begin: 0.92, end: 1),
                  duration: Duration(
                    milliseconds: 250 + (index % 5) * 60,
                  ),
                  curve: Curves.easeOutCubic,
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: child,
                    );
                  },
                  child: Container(
                    padding: EdgeInsets.all(isMobile ? 3.w : 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: Colors.grey.shade200,
                      ),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            width: isMobile ? 54 : 62,
                            height: isMobile ? 54 : 62,
                            child: ThumbnailView(
                              context: context,
                              imageUrl: category.categoryThumbnail ?? '',
                              fileName: category.categoryName ?? '',
                              width: isMobile ? 54 : 62,
                              height: isMobile ? 54 : 62,
                            ),
                          ),
                        ),
                        SizedBox(width: isMobile ? 3.w : 12),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                category.categoryName ?? 'Unnamed Category',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: isMobile ? 11.5.sp : 13,
                                  fontFamily: fontMedium,
                                  color: gBlackColor,
                                ),
                              ),
                              SizedBox(height: 0.5.h),
                              Text(
                                SafeString.value(category.categoryType ?? ''),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: isMobile ? 9.5.sp : 11,
                                  fontFamily: fontBook,
                                  color: gHintTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: gHintTextColor,
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
        // Wrap(
        //   spacing: 0.5.w,
        //   runSpacing: 1.h,
        //   children: List.generate(list.length, (idx) {
        //     final product = list[idx];
        //
        //     return SizedBox(
        //       width: responsive.isMobile ? double.maxFinite : (100.w - 2.w) / 5,
        //       child: Card(
        //         color: gWhiteColor,
        //         elevation: 3,
        //         shadowColor:
        //             gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.8)),
        //         shape: RoundedRectangleBorder(
        //           borderRadius: BorderRadius.circular(12),
        //         ),
        //         child: Padding(
        //           padding:
        //               EdgeInsets.symmetric(horizontal: 0.5.w, vertical: 1.5.h),
        //           child: Row(
        //             crossAxisAlignment: CrossAxisAlignment.center,
        //             children: [
        //               ThumbnailView(
        //                 context: context,
        //                 imageUrl: product.categoryThumbnail ?? '',
        //                 fileName: product.categoryName ?? '',
        //                 width: 2.5.w,
        //                 height: 2.5.w,
        //               ),
        //               SizedBox(width: responsive.isMobile ? 3.w : 1.w),
        //               Expanded(
        //                 child: Column(
        //                   crossAxisAlignment: CrossAxisAlignment.start,
        //                   children: [
        //                     Text(
        //                       product.categoryName ?? '',
        //                       maxLines: 2,
        //                       overflow: TextOverflow.ellipsis,
        //                       style: TextStyle(
        //                         fontSize: responsive.isMobile
        //                             ? fontSize12
        //                             : fontSize11,
        //                         fontFamily: fontMedium,
        //                       ),
        //                     ),
        //                     SizedBox(height: 0.5.h),
        //                     Text(
        //                       SafeString.value(product.categoryType ?? ''),
        //                       style: TextStyle(
        //                         fontSize: fontSize10,
        //                         fontFamily: fontBook,
        //                       ),
        //                     ),
        //                   ],
        //                 ),
        //               ),
        //             ],
        //           ),
        //         ),
        //       ),
        //     );
        //   }),
        // ),
      ],
    );
  }
}

/// ================= TAB ITEM =================
class _TabItem extends StatelessWidget {
  final String title;
  final bool isActive;

  const _TabItem({
    required this.title,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? gSecondaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        title,
        style: TextStyle(
          color: isActive ? gWhiteColor : gHintTextColor,
          fontFamily: isActive ? fontMedium : fontBook,
          fontSize: isActive ? fontSize13 : fontSize11,
        ),
      ),
    );
  }
}

/// ================= COMMON PROFILE CONTAINER =================
class CommonProfileCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const CommonProfileCard({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.all(isMobile ? 3.w : 18),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(isMobile ? 4.w : 24),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.grey.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  decoration: BoxDecoration(
                    color: gSecondaryColor,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                SizedBox(width: isMobile ? 2.5.w : 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: isMobile ? 13.sp : 16,
                      fontFamily: fontBold,
                      color: gBlackColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 1.h),
            Divider(color: Colors.grey.shade200),
            SizedBox(height: 1.h),
            ...children,
          ],
        ),
      ),
    );
  }
}

/// ================= COMMON INFO ROW =================
class CommonInfoRow extends StatelessWidget {
  final String label;
  final String ans;
  final Widget? value;

  const CommonInfoRow({
    super.key,
    required this.label,
    required this.ans,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 600;

    return Container(
      margin: EdgeInsets.only(bottom: isMobile ? 1.2.h : 10),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 3.w : 14,
        vertical: isMobile ? 1.3.h : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey.shade100,
        ),
      ),
      child: isMobile
          ? Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: fontBook,
              color: gHintTextColor,
              fontSize: 10.5.sp,
            ),
          ),
          SizedBox(height: 0.6.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  ans.trim().isEmpty ? '—' : ans,
                  softWrap: true,
                  style: TextStyle(
                    fontFamily: fontMedium,
                    color: gBlackColor,
                    fontSize: 11.5.sp,
                    height: 1.4,
                  ),
                ),
              ),
              if (value != null) ...[
                SizedBox(width: 2.w),
                value!,
              ],
            ],
          ),
        ],
      )
          : Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 170,
            child: Text(
              label,
              style: const TextStyle().copyWith(
                fontFamily: fontBook,
                color: gHintTextColor,
                fontSize: 12,
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text(':'),
          ),
          Expanded(
            child: Text(
              ans.trim().isEmpty ? '—' : ans,
              softWrap: true,
              style: TextStyle(
                fontFamily: fontMedium,
                color: gBlackColor,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
          if (value != null) ...[
            const SizedBox(width: 10),
            value!,
          ],
        ],
      ),
    );
  }
}