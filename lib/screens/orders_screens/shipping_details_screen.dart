import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/screens/shipping_orders/shipping_product_screen/old_shipping_product_screen.dart';
import 'package:gwc_shipping_web/utils/navigation_helper.dart';
import 'package:provider/provider.dart';
import '../../common_widget/action_widgets/action_widget.dart';
import '../../common_widget/action_widgets/upload_screens/upload_screen.dart';
import '../../common_widget/delivery_update/delivery_update.dart';
import '../../common_widget/delivery_update/get_delivery_update.dart';
import '../../common_widget/tracking/cook_kit_tracking.dart';
import '../../common_widget/tracking/labels_screen.dart';
import '../../common_widget/tracking/welcome_letter.dart';
import '../../common_widget/details_screen/user_info.dart';
import '../../controller/model/shipping_orders_model/order_lists_model.dart';
import '../../controller/providers/auth_provider.dart';
import '../../utils/constants.dart';
import '../../widgets/shipping_grid_view_data.dart';
import '../../widgets/widgets.dart';
import 'common_screen/shipping_grid_view_widget.dart';
import 'shipping_product_screen/packed_product_details.dart';
import 'shipping_product_screen/paused_packed_details.dart';
import 'shipping_product_screen/shipping_product_screen.dart';

class ShippingDetailsScreen extends StatefulWidget {
  final String? tapIndex,
      userName,
      id,
      address,
      addressNo,
      city,
      state,
      country,
      pinCode,
      status,
      userId,
      patientId,
      isManifestSubmitted,
      notes,
      finalDiagnosis;
  final List<Orders>? label;
  final bool isTracking, isPacked, isJain, isPriority, isRtoAndDelivered,showAddressNo;

  const ShippingDetailsScreen({
    Key? key,
    this.tapIndex,
    this.id,
    this.userName,
    this.address,
    this.addressNo,
    this.status,
    this.userId,
    this.isManifestSubmitted,
    this.city,
    this.state,
    this.country,
    this.pinCode,
    this.patientId,
    this.finalDiagnosis,
    this.notes,
    this.label,
    this.isTracking = false,
    this.isPacked = false,
    this.isJain = false,
    this.isPriority = false,
    this.isRtoAndDelivered = false,
    this.showAddressNo = false,
  }) : super(key: key);

  @override
  State<ShippingDetailsScreen> createState() => _ShippingDetailsScreenState();
}

class _ShippingDetailsScreenState extends State<ShippingDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final isLabelEmpty = widget.label == null || widget.label!.isEmpty;
    final order = isLabelEmpty ? null : widget.label!.first;

    return Scaffold(
      backgroundColor: gWhiteColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: buildAppBar(
                () => NavigationHelper.goBack(
                  context,
                  fallback: '/dash?index=0&tab=${widget.tapIndex ?? 0}',
                ),
                customAction: true,
                actions: [
                  ActionWidget(
                    onShoppingItems: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => OldShippingProductScreen(
                          userId: widget.userId.toString(),
                        ),
                      ));
                    },
                    onUpload: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => UploadScreen(
                          userName: widget.userName,
                          address: widget.address,
                          addressNo: widget.addressNo,
                          label: widget.label,
                          userId: widget.userId,
                        ),
                      ));
                    },
                    onDeliveryUpdate: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => widget.isManifestSubmitted == "1"
                            ? GetDeliveryUpdate(userId: widget.userId ?? '')
                            : DeliveryUpdate(
                                userId: widget.userId,
                                userName: widget.userName,
                                address: widget.address,
                                addressNo: widget.addressNo,
                                label: widget.label,
                              ),
                      ));
                    },
                    onCookKitTracking: () {
                      final awb = (widget.label?.isNotEmpty == true)
                          ? widget.label!.first.awbCode ?? ''
                          : '';
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => CookKitTracking(
                          awbNumber: awb,
                          userName: widget.userName ?? '',
                        ),
                      ));
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(vertical: 1.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CommonProfileTileWidget(
                      title: "Name : ",
                      subTitle: widget.userName,
                      status: widget.status,
                      showJain: widget.isJain,
                      address2: widget.addressNo,
                      city: widget.city,
                      country: widget.country,
                      state: widget.state,
                      pinCode: widget.pinCode,
                      showRepeat: false,
                      showDispatch: false,
                      showPriority: widget.isPriority,
                      order: widget.label ?? [],
                      showAddressNo: widget.showAddressNo,
                    ),
                    SizedBox(height: 1.h),
                    ShippingGrid(
                      items: shippingDetails,
                      onItemTap: isLabelEmpty
                          ? (id) {
                              if (id == "3") {
                                final uri = Uri(
                                  path: '/welcome_letter', // ✅ underscore, not hyphen
                                  queryParameters: {
                                    "userName": widget.userName ?? '',
                                    "from": "details",
                                    "id": widget.id ?? '',
                                  },
                                );

                                NavigationHelper.goReplace(
                                  context,
                                  uri.toString(),
                                );

                                // Navigator.push(
                                //   context,
                                //   MaterialPageRoute(
                                //     builder: (_) => WelcomeLetterScreen(
                                //       userName: widget.userName ?? '',
                                //     ),
                                //   ),
                                // );
                              }
                            }
                          : (id) {
                              switch (id) {
                                case "1":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => LabelsScreen(
                                        label: order?.manifestUrl ?? '',
                                        title: "Manifest",
                                        courierName: order?.courierName ?? '',
                                      ),
                                    ),
                                  );
                                  break;
                                case "2":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => LabelsScreen(
                                        label: order?.labelUrl ?? '',
                                        title: "Shipping Label",
                                        courierName: order?.courierName ?? '',
                                      ),
                                    ),
                                  );
                                  break;
                                case "3":
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => WelcomeLetterScreen(
                                        userName: widget.userName ?? '',
                                      ),
                                    ),
                                  );
                                  break;
                              }
                            },
                      backgroundColor: gSecondaryColor,
                      iconColor: gWhiteColor,
                      showOnlyThirdItem: isLabelEmpty,
                    ),
                    SizedBox(height: 1.h),
                    buildBody(auth),
                    // auth.isRestricted || widget.isRtoAndDelivered
                    //     ? ShippingProductScreen(userId: widget.userId ?? '')
                    //     : widget.isPacked
                    //         ? PackedProductDetails(
                    //             userId: widget.userId ?? '',
                    //             patientId: widget.patientId,
                    //           )
                    //         :
                    //         Column(
                    //             children: [
                    //               ShippingProductScreen(
                    //                   userId: widget.userId ?? ""),
                    //               SizedBox(height: 5.h),
                    //               PausedPackedDetails(
                    //                 id: widget.id.toString(),
                    //                 userId: widget.userId.toString(),
                    //                 userName: widget.userName.toString(),
                    //                 note: widget.notes.toString(),
                    //                 pinCode: widget.pinCode.toString(),
                    //               ),
                    //             ],
                    //           ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBody(AuthProvider auth) {
    if (auth.isRestricted || widget.isRtoAndDelivered) {
      return ShippingProductScreen(
        userId: widget.userId ?? '',
      );
    }

    if (widget.isPacked) {
      return PackedProductDetails(
        userId: widget.userId ?? '',
        patientId: widget.patientId,
      );
    }

    return Column(
      children: [
        ShippingProductScreen(
          userId: widget.userId ?? '',
        ),
        SizedBox(height: 5.h),
        PausedPackedDetails(
          id: widget.id.toString(),
          userId: widget.userId.toString(),
          userName: widget.userName.toString(),
          note: widget.notes.toString(),
          pinCode: widget.pinCode.toString(),
        ),
      ],
    );
  }

}