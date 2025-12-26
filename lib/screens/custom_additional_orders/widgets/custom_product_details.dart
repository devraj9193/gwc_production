import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../../controller/model/custom_order_model/get_custom_order_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';

class CustomProductDetails extends StatefulWidget {
  final CustomOrder item;
  const CustomProductDetails({
    Key? key,
    required this.item,
  }) : super(key: key);

  @override
  State<CustomProductDetails> createState() => _CustomProductDetailsState();
}

class _CustomProductDetailsState extends State<CustomProductDetails> {
  @override
  Widget build(BuildContext context) {
    List<ProductOptional> filteredItems = widget.item.itemDetails!
        .where((product) => product.value != "0")
        .toList();

    bool showQuantity = filteredItems.any((item) =>
    item.quantity != null &&
        item.quantity != "null" &&
        item.quantity!.trim().isNotEmpty);

    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 4.h, horizontal: 4.w),
        constraints: BoxConstraints(
          maxWidth: showQuantity ? double.infinity : 400,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: gBlackColor.withAlpha(76), width: 1),
        ),
        child: buildCustomTable(filteredItems, showQuantity),
      ),
    );
  }

  Widget buildCustomTable(List<ProductOptional> filteredItems, bool showQuantity) {
    return DataTable(
      columnSpacing: 5.w,
      headingTextStyle: AllListText().headingText(),
      headingRowHeight: 7.h,
      dataRowMaxHeight: 7.h,
      dataRowMinHeight: 5.h,
      horizontalMargin: 3.w,
      dataTextStyle: AllListText().otherText(),
      showCheckboxColumn: false,
      columns: <DataColumn>[
        const DataColumn(
          headingRowAlignment: MainAxisAlignment.center,
          label: Text('Name'),
        ),
        if (showQuantity)
          const DataColumn(headingRowAlignment: MainAxisAlignment.center,
            label: Text('Quantity'),
          ),
      ],
      rows: filteredItems.map((products) {
        return DataRow(
          cells: [
            DataCell(
              Center(
                child: Text(
                  products.title ?? '',
                  textAlign: TextAlign.center,
                  style: AllListText().otherText(),
                ),
              ),
            ),
            if (showQuantity)
              DataCell(
                Center(
                  child: Text(
                    (products.quantity == null || products.quantity == "null")
                        ? ""
                        : products.quantity!,
                    textAlign: TextAlign.center,
                    style: AllListText().otherText(),
                  ),
                ),
              ),
          ],
        );
      }).toList(),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //   return Center(
  //     child: Container(
  //       // width: double.maxFinite,
  //       margin: EdgeInsets.symmetric(vertical: 4.h, horizontal: 4.w),
  //       decoration: BoxDecoration(
  //         borderRadius: BorderRadius.circular(10),
  //         border: Border.all(color: gBlackColor.withAlpha(76), width: 1),
  //       ),
  //       child: buildCustomTable(),
  //     ),
  //   );
  // }
  //
  // buildCustomTable() {
  //   List<ProductOptional> filteredItems = widget.item.itemDetails!
  //       .where((product) => product.value != "0")
  //       .toList();
  //
  //   bool showQuantity = filteredItems.any((item) =>
  //   item.quantity != null &&
  //       item.quantity != "null" &&
  //       item.quantity!.trim().isNotEmpty);
  //
  //   return DataTable(
  //     columnSpacing: 5.w,
  //     headingTextStyle: AllListText().headingText(),
  //     headingRowHeight: 7.h,
  //     dataRowMaxHeight: 7.h,
  //     dataRowMinHeight: 5.h,
  //     horizontalMargin: 7.w,
  //     showCheckboxColumn: false,
  //     columns: <DataColumn>[
  //       DataColumn(
  //         headingRowAlignment: MainAxisAlignment.center,
  //         label: Container(
  //           alignment: Alignment.center,
  //           child: const Center(child: Text('Name')),
  //         ),
  //       ),
  //       if (showQuantity)
  //       DataColumn(
  //         headingRowAlignment: MainAxisAlignment.center,
  //         label: Container(
  //           alignment: Alignment.center,
  //           child: const Center(child: Text('Quantity')),
  //         ),
  //       ),
  //     ],
  //     rows: [
  //       ...List.generate(filteredItems.length, (index) {
  //         ProductOptional products = filteredItems[index];
  //         return DataRow(
  //           cells: [
  //             DataCell(
  //               Container(
  //                 alignment: Alignment.center,
  //                 child: Center(
  //                   child: Text(products.title ?? '',
  //                       style: AllListText().otherText()),
  //                 ),
  //               ),
  //             ),
  //             if (showQuantity)
  //             DataCell(
  //               Container(
  //                 alignment: Alignment.center,
  //                 child: Center(
  //                   child: products.quantity == "null" ? const SizedBox() :Text(products.quantity ?? '',
  //                       style: AllListText().otherText()),
  //                 ),
  //               ),
  //             ),
  //           ],
  //         );
  //       })
  //     ],
  //   );
  // }
}
