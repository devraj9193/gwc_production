import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../../controller/model/low_stock_models/get_prod_model.dart';
import '../../../../controller/model/low_stock_models/get_raw_material_stock.dart';
import '../../../../controller/providers/production_day_provider.dart';
import '../../../../utils/constants.dart';
import '../../../../widgets/common_card.dart';
import '../../../../widgets/common_divider.dart';

class GetRawMaterialStock extends StatefulWidget {
  final GetProd product;
  const GetRawMaterialStock({super.key, required this.product});

  @override
  State<GetRawMaterialStock> createState() => _GetRawMaterialStockState();
}

class _GetRawMaterialStockState extends State<GetRawMaterialStock> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductionDayProvider>(
      builder: (context, provider, _) {
        if (provider.getRawMaterials.isEmpty) {
          return const Center(child: Text("No deduction history found"));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(20),
          itemCount: provider.getRawMaterials.length,
          separatorBuilder: (_, __) => const SizedBox(height: 20),
          itemBuilder: (context, index) {
            final history = provider.getRawMaterials[index];

            return TweenAnimationBuilder<double>(
              duration: Duration(milliseconds: 250 + (index * 40)),
              tween: Tween(begin: 0, end: 1),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: CommonCard(
                padding: EdgeInsets.zero,
                margin: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 1.5.w, vertical: 2.h),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: gSecondaryColor,
                            child: Text(
                              (history.deductedBy ?? "U")[0].toUpperCase(),
                              style: TextStyle(
                                color: gWhiteColor,
                                fontFamily: fontBold,
                                fontSize: fontSize13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  history.deductedBy ?? "",
                                  style: TextStyle(
                                    color: gBlackColor,
                                    fontFamily: fontBold,
                                    fontSize: fontSize13,
                                  ),
                                ),
                                Text(
                                  history.deductedAt ?? "",
                                  style: TextStyle(
                                    color: gBlackColor,
                                    fontFamily: fontBook,
                                    fontSize: fontSize09,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              "${history.rawMaterials?.length ?? 0} Items",
                              style: TextStyle(
                                color: gBlackColor,
                                fontFamily: fontBold,
                                fontSize: fontSize10,
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    CommonDivider(verticalMargin: 0, color: borderColor),
                    Padding(
                      padding: EdgeInsets.symmetric(
                          horizontal: 1.5.w, vertical: 2.h),
                      child: Column(
                        children: List.generate(
                          history.rawMaterials!.length,
                          (i) {
                            final item = history.rawMaterials![i];

                            return Column(
                              children: [buildMaterialRow(item)],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget buildMaterialRow(RawMaterialStock item) {
    final success = item.status?.toLowerCase() == "success";

    return CommonCard(
      backgroundColor: borderColor.withAlpha(30),
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 1.5.h),
      borderRadius: 12,
      elevation: 0,
      child: Row(
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 18,
            color: gSecondaryColor,
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 3,
            child: Text(
              item.rawMaterialName ?? "",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: fontSize11,
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _stockInfo(
                  title: "Previous",
                  value: item.previousStock ?? "0",
                  color: Colors.blue,
                ),
                Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: Colors.grey.shade400,
                ),
                _stockInfo(
                  title: "Used",
                  value: "-${item.deductedQty ?? "0"}",
                  color: Colors.red,
                ),
                Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: Colors.grey.shade400,
                ),
                _stockInfo(
                  title: "Balance",
                  value: item.newStock ?? "0",
                  color: Colors.green,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stockInfo(
      {required String title, required String value, required Color color}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: fontSize08,
            color: gGreyColor,
            fontFamily: fontBook,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize10,
            color: color,
            fontFamily: fontBold,
          ),
        ),
      ],
    );
  }
}
