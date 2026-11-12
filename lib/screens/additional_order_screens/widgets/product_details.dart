import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../controller/model/additional_order_models/get_additional_order_model.dart';
import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../widgets/table_widgets/common_table.dart';

class ProductDetails extends StatefulWidget {
  final AdditionalOrders item;

  const ProductDetails({
    Key? key,
    required this.item,
  }) : super(key: key);

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails> {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 600;
    final products = widget.item.productDetails ?? [];

    if (products.isEmpty) {
      return const SizedBox.shrink();
    }

    final rows = products.map((product) {
      final flavorName = product.flavorName?.trim() ?? '';

      final mealName = flavorName.isNotEmpty &&
          flavorName.toLowerCase() != 'null'
          ? flavorName
          : product.itemName ?? '';

      final weight = product.itemWeight?.trim() ?? '';
      final unit = product.itemUnit?.trim() ?? '';
      final servings = product.itemServings?.trim() ?? '';

      final weightParts = <String>[];

      if (weight.isNotEmpty && weight.toLowerCase() != 'null') {
        weightParts.add(
          unit.isNotEmpty && unit.toLowerCase() != 'null'
              ? '$weight $unit'
              : weight,
        );
      }

      if (servings.isNotEmpty && servings.toLowerCase() != 'null') {
        weightParts.add(servings);
      }

      return <Widget>[
        Text(
          mealName,
          maxLines: isMobile ? 2 : 3,
          overflow: TextOverflow.ellipsis,
          style: AllListText().otherText().copyWith(
            fontSize: isMobile ? 11 : null,
          ),
        ),
        Center(
          child: Text(
            product.itemQty ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AllListText().otherText().copyWith(
              fontSize: isMobile ? 11 : null,
            ),
          ),
        ),
        Text(
          weightParts.isEmpty ? '-' : weightParts.join(' | '),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: AllListText().otherText().copyWith(
            fontSize: isMobile ? 10 : null,
            height: 1.25,
          ),
        ),
      ];
    }).toList();

    final rowHeight = isMobile ? 52.0 : 56.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 1.w,vertical: 2.h),
      child: Center(
        child: IntrinsicWidth(
          child:  SizedBox.expand(
            child: CommonTable(
              headers: const [
                'Meal Name',
                'Qty',
                'Weight',
              ],
              rows: rows,
              columnWidths: isMobile
                  ? const [150, 80, 140]
                  : const [300, 100, 250],
              rowHeight: rowHeight,
              headerColor: gBgColor,
              border: false,
              hasBottomRadius: true,
            ),
          ),
        ),
      ),
    );
  }
}