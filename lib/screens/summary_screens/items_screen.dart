import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/controller/providers/summary_provider.dart';
import 'package:provider/provider.dart';

import '../../controller/model/shipping_product_model/shipping_product_model.dart';
import '../../utils/constants.dart';
import '../../utils/common_screen_widget.dart';
import '../../widgets/no_data.dart';
import '../../widgets/widgets.dart';

class CombinedProductScreen extends StatefulWidget {
  const CombinedProductScreen({super.key});

  @override
  State<CombinedProductScreen> createState() => _CombinedProductScreenState();
}

class _CombinedProductScreenState extends State<CombinedProductScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;
  late List<ShippingProductList> combinedList;
  List<int> selectedItemIds = [];

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<SummaryProvider>(context, listen: false);

    combinedList = provider.getCombinedCategoryWiseProducts();
    tabController = TabController(length: combinedList.length, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    if (combinedList.isEmpty) {
      return const Scaffold(body: Center(child: NoData()));
    }

    return Scaffold(
      backgroundColor: gWhiteColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(left: 2.w, right: 2.w, top: 1.h,bottom: 0.h),
              child: buildAppBar(
                () => Navigator.pop(context),
                customAction: true,
              ),
            ),
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: tabController,
                children:
                    combinedList.map((e) => _buildItemTable(e.items)).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// CATEGORY TAB BAR
  Widget _buildTabBar() {
    return Container(
      height: 30,
      margin: EdgeInsets.symmetric(horizontal: 2.w,vertical: 1.h),
      child: TabBar(
        controller: tabController,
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
        labelPadding: EdgeInsets.only(left: 2.w, right: 2.w, top: 0.5.h),
        indicatorPadding: EdgeInsets.symmetric(horizontal: -2.w),
        tabs: combinedList
            .map((e) => Tab(child: SelectableText(e.category ?? '')))
            .toList(),
      ),
    );
  }

  /// ITEM TABLE
  Widget _buildItemTable(List<Item>? items) {
    if (items == null || items.isEmpty) return const SizedBox.shrink();

    List<Flavours> combineFlavoursById(List<Flavours> flavours) {
      final Map<int?, Flavours> combinedMap = {};

      for (var flavour in flavours) {
        final id = flavour.flavourId;
        double weight = double.tryParse(flavour.weightAllDays ?? '0') ?? 0;

        if (combinedMap.containsKey(id)) {
          double existing =
              double.tryParse(combinedMap[id]!.weightAllDays ?? '0') ?? 0;
          combinedMap[id]!.weightAllDays = (existing + weight).toString();
        } else {
          combinedMap[id] = Flavours(
            flavourId: flavour.flavourId,
            flavourName: flavour.flavourName,
            finalProductName: flavour.finalProductName,
            weightAllDays: flavour.weightAllDays,
            flavourDetails: flavour.flavourDetails,
          );
        }
      }
      return combinedMap.values.toList();
    }

    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 2.h),
        decoration: BoxDecoration(
          border: Border.all(color: gBlackColor.withAlpha(80)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Scrollbar(
          thumbVisibility: true,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: DataTable(
                columnSpacing: 10.w,
                headingRowHeight: 7.h,
                horizontalMargin: 7.w,
                showCheckboxColumn: false,
                headingTextStyle: AllListText().headingText(),
                dividerThickness: 1,
                columns: const [
                  DataColumn(label: SelectableText('Meal Name')),
                  DataColumn(label: SelectableText('Weight')),
                ],
                rows: [
                  for (final item in items) ...[
                    if (item.flavours != null && item.flavours!.isNotEmpty)
                      ...combineFlavoursById(item.flavours!).map((f) {
                        return DataRow(
                          cells: [
                            DataCell(SelectableText(
                              f.flavourDetails?.finalProductName ??
                                  f.flavourName ??
                                  '',
                              style: AllListText().subHeadingText(),
                            )),
                            DataCell(SelectableText(
                              "${f.weightAllDays ?? ''} g",
                              style: AllListText().subHeadingText(),
                            )),
                          ],
                        );
                      })
                    else
                      DataRow(
                        cells: [
                          DataCell(SelectableText(item.name ?? '',
                              style: AllListText().subHeadingText())),
                          DataCell(SelectableText(
                              "${item.totalWeight ?? ''} ${item.unit ?? ''}",
                              style: AllListText().subHeadingText())),
                        ],
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
