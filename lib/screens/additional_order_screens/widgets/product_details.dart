import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';

class ProductDetails extends StatefulWidget {
  final AdditionalOrders item;
  const ProductDetails({Key? key,
    required this.item,
  }) : super(key: key);

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  // List<Map<String, dynamic>> products = [];
  //
  // @override
  // void initState() {
  //   super.initState();
  //   List<dynamic> productList = jsonDecode(widget.item.productDetails ?? '');
  //   products = List<Map<String, dynamic>>.from(productList);
  //
  //   print(products);
  // }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        // width: double.maxFinite,
        margin: EdgeInsets.symmetric(vertical: 4.h, horizontal: 4.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: gBlackColor.withOpacity(0.3), width: 1),
        ),
        child: DataTable(
          columnSpacing: 5.w,
          headingTextStyle: AllListText().headingText(),
          headingRowHeight: 7.h,
          dataRowMaxHeight: 7.h,
          dataRowMinHeight: 5.h,
          horizontalMargin: 7.w,
          showCheckboxColumn: false,
          columns: const <DataColumn>[
            DataColumn(label: Text('Meal Name')),
            DataColumn(label: Text('Quantity')),
            DataColumn(label: Text('Weight')),
          ],
          rows: List.generate(widget.item.productDetails!.length, (index) {
            ProductDetail products = widget.item.productDetails![index];
            return DataRow(
              // selected: selectedShoppingList.contains(shoppingList[index]),
              // onSelectChanged: (isSelected) {
              //   setState(() {
              //     final isAdding = isSelected != null && isSelected;
              //     isAdding
              //         ? selectedShoppingList.add(shoppingList[index])
              //         : selectedShoppingList.remove(shoppingList[index]);
              //   });
              // },
              // color: WidgetStateColor.resolveWith((states) {
              //   return selectedShoppingList.contains(shoppingList[index])
              //       ? kNumberCircleGreen
              //       : Colors.transparent; //make tha magic!
              // }),
              cells: [
                DataCell(
                  Text(
                    (products.flavorName != null &&
                        products.flavorName!.trim().isNotEmpty &&
                        products.flavorName!.toLowerCase() != "null")
                        ? products.flavorName!
                        : (products.itemName ?? ''),
                    style: AllListText().otherText(),
                  ),
                ),
                DataCell(
                  Container(
                    alignment: Alignment.center,
                    child: Center(
                      child: Text(
                        products.itemQty ?? '',
                        // products[index]['item_qty'].toString(),
                        maxLines: 3,
                        textAlign: TextAlign.start,
                        overflow: TextOverflow.ellipsis,
                        style: AllListText().otherText(),
                      ),
                    ),
                  ),
                  placeholder: true,
                ),
                DataCell(
                  Builder(
                    builder: (_) {
                      final parts = <String>[];

                      if (products.itemWeight != null &&
                          products.itemWeight!.trim().isNotEmpty &&
                          products.itemWeight!.toLowerCase() != "null") {
                        String weight = products.itemWeight!;

                        if (products.itemUnit != null &&
                            products.itemUnit!.trim().isNotEmpty &&
                            products.itemUnit!.toLowerCase() != "null") {
                          weight += " ${products.itemUnit!}";
                        }

                        parts.add(weight);
                      }

                      if (products.itemServings != null &&
                          products.itemServings!.trim().isNotEmpty &&
                          products.itemServings!.toLowerCase() != "null") {
                        parts.add("${products.itemServings}");
                      }

                      if (parts.isEmpty) {
                        return const SizedBox();
                      }

                      return Text(
                        parts.join("  |  "),
                        style: AllListText().otherText(),
                      );
                    },
                  ),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
