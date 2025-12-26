import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/widgets/no_data.dart';
import 'package:provider/provider.dart';

import '../../../controller/providers/shipping_orders_provider.dart';
import '../../../controller/model/shipping_product_model/shipping_product_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../widgets/widgets.dart';

class ShippingProductScreen extends StatefulWidget {
  final String userId;
  const ShippingProductScreen({Key? key, required this.userId})
      : super(key: key);

  @override
  State<ShippingProductScreen> createState() => _ShippingProductScreenState();
}

class _ShippingProductScreenState extends State<ShippingProductScreen>
    with SingleTickerProviderStateMixin {
  List<Item> selectedItems = [];
  late ShippingOrdersProvider provider;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      provider = Provider.of<ShippingOrdersProvider>(context, listen: false);
      provider.getShippingItems(widget.userId, this);
    });
  }

  @override
  void dispose() {
    provider.disposeTabController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ShippingOrdersProvider>(context);

    if (provider.isItemLoading || provider.tabController == null) {
      return buildCircularIndicator();
    }

    // if (provider.isItemLoading) {
    //   return buildCircularIndicator();
    // }

    if (provider.shippingProductList.isEmpty) {
      return const Center(child: NoData());
    }

    return Column(
      children: [
        SizedBox(height: 2.h),
        _buildTabBar(provider),
        SizedBox(
          height: 50.h,
          child: TabBarView(
            controller: provider.tabController,
            children: provider.shippingProductList
                .map((e) => _buildItemTable(e.items))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar(ShippingOrdersProvider provider) {
    return Container(
      height: 30,
      margin: EdgeInsets.symmetric(horizontal: 3.w),
      child: TabBar(
        controller: provider.tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        indicator: const BoxDecoration(
          color: kNumberCircleGreen,
          borderRadius: BorderRadius.only(
            topRight: Radius.circular(15),
            bottomLeft: Radius.circular(15),
          ),
        ),
        labelStyle: TextStyle(
            fontFamily: fontMedium, fontSize: 15.dp, color: gWhiteColor),
        unselectedLabelStyle: TextStyle(
            fontFamily: fontBook, fontSize: 13.dp, color: gHintTextColor),
        labelPadding: EdgeInsets.only(left: 3.w, right: 3.w, top: 0.5.h),
        indicatorPadding: EdgeInsets.symmetric(horizontal: -2.w),
        tabs: provider.shippingProductList
            .map((e) => Tab(child: Text(e.category ?? '')))
            .toList(),
      ),
    );
  }

  Widget _buildItemTable(List<Item>? items) {
    if (items == null || items.isEmpty) return const SizedBox.shrink();
    for (final item in items) {
      print("Meal: ${item.name} Flavours: ${item.flavours?.length}");
      item.flavours?.forEach((f) => print("---Flavour name: ${f.flavourName}"));
    }

    return Center(
      child: Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(10),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 40,
            headingRowColor: MaterialStateProperty.all(Colors.grey.shade200),
            border: TableBorder.symmetric(
              inside: BorderSide(color: Colors.grey.shade300),
            ),
            columns: const [
              DataColumn(
                  label: Text("Meal Nameee",
                      style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(
                  label: Text("Weight",
                      style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: [
              for (final item in items) ...[
                // Main meal row
                DataRow(
                  cells: [
                    DataCell(Text(
                      item.name ?? '',
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15
                      ),
                    )),
                    DataCell(Text(
                      "${item.totalWeight ?? ''} ${item.unit ?? ''}",
                    )),
                  ],
                ),
                // Ingredient/Flavour rows
                if (item.flavours != null && item.flavours!.isNotEmpty)
                  ...item.flavours!.map((f) => DataRow(
                    cells: [
                      DataCell(
                        Padding(
                          padding: const EdgeInsets.only(left: 20.0),
                          child: Text(
                            "- ${f.flavourDetails?.finalProductName ?? f.flavourName ?? ''}",
                            style: const TextStyle(
                              color: Colors.black87, fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      DataCell(Text("${f.individualWeight ?? ''} g")),
                    ],
                  )),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// {
//   // TabController? _tabController;
//   //
//   // bool isLoading = false;
//   //
//   // @override
//   // void initState() {
//   //   super.initState();
//   //   getShipmentList();
//   // }
//   //
//   // List<ShippingProductList>? shippingProductList;
//   //
//   // int shoppingTapLength = 0;
//   //
//   // // List<Item> shoppingList = [];
//   //
//   // getShipmentList() async {
//   //   setState(() {
//   //     isLoading = true;
//   //   });
//   //
//   //   print("--- Shopping Item ---");
//   //
//   //   final result = await repository.getShoppingItemRepo(widget.userId);
//   //   print("result: $result");
//   //
//   //   if (result.runtimeType == ShippingProductModel) {
//   //     print("Shipment List");
//   //     ShippingProductModel model = result as ShippingProductModel;
//   //
//   //     shippingProductList = model.data?.shippingProductList;
//   //
//   //     shoppingTapLength = shippingProductList!.length;
//   //
//   //     print("shoppingTapLength : $shoppingTapLength");
//   //
//   //     _tabController = TabController(length: shoppingTapLength, vsync: this);
//   //   } else {
//   //     ErrorModel model = result as ErrorModel;
//   //     print("error: ${model.message}");
//   //     setState(() {
//   //       isLoading = false;
//   //     });
//   //   }
//   //   setState(() {
//   //     isLoading = false;
//   //   });
//   //   print(result);
//   // }
//   //
//   // @override
//   // void dispose() {
//   //   _tabController?.dispose();
//   //   super.dispose();
//   // }
//
//   TabController? _tabController;
//   List<Item> selectedShoppingList = [];
//
//   @override
//   void initState() {
//     super.initState();
//     final provider =
//     Provider.of<ShippingOrdersProvider>(context, listen: false);
//
//     provider.getShippingItems(widget.userId).then((_) {
//       if (provider.shoppingTapLength > 0) {
//         _tabController = TabController(
//           length: provider.shoppingTapLength,
//           vsync: this,
//         );
//         setState(() {}); // to rebuild with TabController
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _tabController?.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final provider = Provider.of<ShippingOrdersProvider>(context);
//     return (provider.itemLoading)
//         ? buildCircularIndicator()
//         : (provider.shippingProductList!.isNotEmpty)
//             ? Column(
//                 children: [
//                   SizedBox(height: 2.h),
//                   Container(
//                     height: 30,
//                     margin: EdgeInsets.symmetric(horizontal: 3.w),
//                     child: TabBar(
//                       isScrollable: true,
//                       tabAlignment: TabAlignment.start,
//                       // unselectedLabelColor: Colors.red,
//                       // labelColor: gWhiteColor,
//                       controller: _tabController,
//                       dividerColor: Colors.transparent,
//                       unselectedLabelStyle: TextStyle(
//                           fontFamily: fontBook,
//                           color: gHintTextColor,
//                           fontSize: 13.dp),
//                       labelStyle: TextStyle(
//                           fontFamily: fontMedium,
//                           color: gWhiteColor,
//                           fontSize: 15.dp),
//                       labelPadding: EdgeInsets.only(left: 3.w,right: 3.w),
//                       indicatorPadding: EdgeInsets.symmetric(horizontal: -2.w),
//                       indicator: const BoxDecoration(
//                         color: kNumberCircleGreen,
//                         borderRadius: BorderRadius.only(
//                           topRight: Radius.circular(15),
//                           bottomLeft: Radius.circular(15),
//                         ),
//                       ),
//                       onTap: (index) {
//                         print("ontap: $index");
//                         // _buildList(index);
//                       },
//                       tabs: provider.shippingProductList!.map((e) {
//                         return Tab(
//                           child: Text(e.category ?? ''),
//                         );
//                       }).toList(),
//                     ),
//                   ),
//                   SizedBox(
//                     height: 50.h,
//                     child: TabBarView(
//                       controller: _tabController,
//                       children: [
//                         ...provider.shippingProductList!.map((e) {
//                           return buildTable(e.items);
//                         }).toList(),
//                       ],
//                     ),
//                   ),
//                 ],
//               )
//             : Padding(
//                 padding: EdgeInsets.symmetric(vertical: 10.h),
//                 child: Image(
//                   image: const AssetImage("assets/images/Group 5295.png"),
//                   height: 40.h,
//                 ),
//               );
//   }
//
//   buildTable(List<Item>? shoppingList) {
//     return Center(
//       child: SingleChildScrollView(
//         child: Container(
//           // width: double.maxFinite,
//            margin: EdgeInsets.symmetric(vertical: 2.h, horizontal: 0.w),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(10),
//             border: Border.all(color: gBlackColor.withOpacity(0.3), width: 1),
//           ),
//           child: DataTable(
//             columnSpacing: 10.w,
//             headingTextStyle: AllListText().headingText(),
//             headingRowHeight: 7.h,
//             horizontalMargin: 7.w,
//             showCheckboxColumn: false,
//             columns: const <DataColumn>[
//               DataColumn(label: Text('Meal Name')),
//               DataColumn(label: Text('Weight')),
//             ],
//             rows: List.generate(shoppingList!.length, (index) {
//               print("Unit : ${shoppingList[index].unit}");
//
//               return DataRow(
//                 selected: selectedShoppingList.contains(shoppingList[index]),
//                 onSelectChanged: (isSelected) {
//                   setState(() {
//                     final isAdding = isSelected != null && isSelected;
//                     isAdding
//                         ? selectedShoppingList.add(shoppingList[index])
//                         : selectedShoppingList.remove(shoppingList[index]);
//                   });
//                 },
//                 color: WidgetStateColor.resolveWith((states) {
//                   return selectedShoppingList.contains(shoppingList[index])
//                       ? kNumberCircleGreen
//                       : Colors.transparent; //make tha magic!
//                 }),
//                 cells: [
//                   DataCell(
//                     Text(
//                       shoppingList[index].name ?? '',
//                       style: AllListText().otherText(),
//                     ),
//                   ),
//                   DataCell(
//                     Text(
//                       "${shoppingList[index].totalWeight} ${shoppingList[index].unit}",
//                       maxLines: 3,
//                       textAlign: TextAlign.start,
//                       overflow: TextOverflow.ellipsis,
//                       style: AllListText().otherText(),
//                     ),
//                     placeholder: true,
//                   ),
//                 ],
//               );
//             }),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // final CustomerStatusRepo repository = CustomerStatusRepo(
//   //   apiClient: ApiClient(
//   //     httpClient: http.Client(),
//   //   ),
//   // );
// }
