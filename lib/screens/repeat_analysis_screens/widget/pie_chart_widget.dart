import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';

import '../../../common_widget/list/common_rich_label.dart';
import '../../../controller/model/repeat_analysis_model/repeat_analysis_model.dart';
import '../../../utils/constants.dart';

class PieChartWidget extends StatefulWidget {
  final List<RepeatAnalysis> products;

  /// 🔥 callback to switch tab
  final ValueChanged<int>? onProductTap;

  const PieChartWidget({
    super.key,
    required this.products,
    this.onProductTap,
  });

  @override
  State<PieChartWidget> createState() => _PieChartWidgetState();
}

class _PieChartWidgetState extends State<PieChartWidget> {
  int touchedIndexPercent = -1;
  int touchedIndexCount = -1;

  List<Color> generateColors(int count) {
    return List.generate(count, (index) {
      final hue = (360 / count) * index;
      return HSLColor.fromAHSL(1.0, hue, 0.6, 0.55).toColor();
    });
  }

  @override
  Widget build(BuildContext context) {
    final validProducts = widget.products
        .where((p) => _parsePercent(p.repeatPurchaseRate) > 0)
        .toList();

    if (validProducts.isEmpty) {
      return const Center(child: Text("No repeat data"));
    }

    final chartColors = generateColors(validProducts.length);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // 🔵 PIE 1 — REPEAT PURCHASE %
        Expanded(
          child: Column(
            children: [
              SizedBox(height: 1.h),
              Text(
                "Repeat Purchase %",
                style: TextStyle(
                  fontSize: fontSize12,
                  fontFamily: fontMedium,
                  color: gBlackColor,
                ),
              ),
              SizedBox(height: 1.h),
              _buildPie(
                products: validProducts,
                colors: chartColors,
                isPercent: true,
              ),
            ],
          ),
        ),

        // 🔴 PIE 2 — REPEAT ORDER COUNT
        Expanded(
          child: Column(
            children: [
              SizedBox(height: 1.h),
              Text(
                "Repeat Purchase Count",
                style: TextStyle(
                  fontSize: fontSize12,
                  fontFamily: fontMedium,
                  color: gBlackColor,
                ),
              ),
              SizedBox(height: 1.h),
              _buildPie(
                products: validProducts,
                colors: chartColors,
                isPercent: false,
              ),
            ],
          ),
        ),

        SizedBox(width: 1.w),
        Expanded(
          flex: 3,
          child: _buildLegend(validProducts, chartColors),
        ),
      ],
    );
  }

  Widget _buildPie({
    required List<RepeatAnalysis> products,
    required List<Color> colors,
    required bool isPercent,
  }) {
    final touchedIndex = isPercent ? touchedIndexPercent : touchedIndexCount;

    return SizedBox(
      height: 28.h,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sections: _buildSections(
                products,
                colors,
                isPercent,
                touchedIndex,
              ),
              centerSpaceRadius: 38,
              sectionsSpace: 3,
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  if (response?.touchedSection != null) {
                    final index = response!.touchedSection!.touchedSectionIndex;
                    setState(() {
                      if (isPercent) {
                        touchedIndexPercent = index;
                      } else {
                        touchedIndexCount = index;
                      }
                    });
                    widget.onProductTap?.call(index);
                  }
                },
              ),
            ),
          ),
          if (touchedIndex != -1)
            Text(
              isPercent
                  ? "${_parsePercent(products[touchedIndex].repeatPurchaseRate).toStringAsFixed(1)}%"
                  : "${products[touchedIndex].repeatOrders}",
              style: TextStyle(
                fontSize: fontSize13,
                fontFamily: fontMedium,
                color: gBlackColor,
              ),
            ),
        ],
      ),
    );
  }

  /// 🔢 PIE SECTIONS (NO TEXT ON PIE)
  List<PieChartSectionData> _buildSections(
    List<RepeatAnalysis> products,
    List<Color> chartColors,
    bool isPercent,
    int touchedIndex,
  ) {
    return List.generate(products.length, (index) {
      final value = isPercent
          ? _parsePercent(products[index].repeatPurchaseRate)
          : (products[index].repeatOrders ?? 0).toDouble();

      return PieChartSectionData(
        value: value,
        color: chartColors[index],
        radius: touchedIndex == index ? 70 : 60,
        title: '',
      );
    });
  }

  /// 📋 LEGEND (WRAP, 2 ITEMS PER ROW)
  Widget _buildLegend(
    List<RepeatAnalysis> products,
    List<Color> chartColors,
  ) {
    return Wrap(
      spacing: 1.w,
      runSpacing: 2.h,
      children: List.generate(products.length, (index) {
        final product = products[index];
        final percent = _parsePercent(product.repeatPurchaseRate);
        final isActive =
            index == touchedIndexPercent || index == touchedIndexCount;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          width: 16.w,
          padding: EdgeInsets.all(isActive ? 6 : 0),
          decoration: BoxDecoration(
            color: isActive
                ? chartColors[index].withAlpha(AlphaHelper.fromOpacity(0.12))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 12,
                height: 12,
                margin: EdgeInsets.only(top: 1.h),
                decoration: BoxDecoration(
                  color: chartColors[index],
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 1.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${product.baseProductName} (${percent.toStringAsFixed(1)}%)",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: fontSize12,
                        fontFamily: fontMedium,
                        color: gBlackColor,
                      ),
                    ),
                    CommonRichText.labelValue(
                      label: "Total Orders",
                      value: "${product.totalOrders}",
                    ),
                    CommonRichText.labelValue(
                      label: "Total Repeat Orders",
                      value: "${product.repeatOrders}",
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  /// 🔧 "14.16%" → 14.16
  double _parsePercent(String? value) {
    if (value == null) return 0;
    return double.tryParse(value.replaceAll('%', '')) ?? 0;
  }
}
