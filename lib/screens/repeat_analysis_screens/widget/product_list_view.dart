import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:get/get.dart';
import 'package:horizontal_data_table/horizontal_data_table.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../common_widget/list/search_and_filter.dart';
import '../../../controller/model/login_model/login_model.dart';
import '../../../controller/model/repeat_analysis_model/repeat_analysis_model.dart';
import '../../../controller/providers/search_filter_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/opacity_to_alpha.dart';
import '../../../widgets/no_data.dart';
import '../../custom_orders_temp/widgets/previous_order_card.dart';

class ProductsListView extends StatefulWidget {
  final RepeatAnalysis products;
  final UserDetails? userDetails;

  const ProductsListView({
    super.key,
    required this.products,
    this.userDetails,
  });

  @override
  State<ProductsListView> createState() => _ProductsListViewState();
}

class _ProductsListViewState extends State<ProductsListView> {
  final double rowHeight = 6.h;

  @override
  Widget build(BuildContext context) {
    final searchProvider =
    Provider.of<SearchFilterProvider<RepeatBuyersDetails>>(context);

    List<RepeatBuyersDetails> filteredList =
    widget.products.repeatBuyersDetails!.where((item) {
      final searchText = searchProvider.searchText.toLowerCase();

      final nameMatch =
      (item.name ?? '').toLowerCase().contains(searchText);

      final matchesSearch =
      searchText.isEmpty ? true : nameMatch;

      final matchesDate = searchProvider.selectedDate == null
          ? true
          : DateFormat('dd/MM/yyyy')
          .format(DateTime.parse(item.firstOrderDate ?? '')) ==
          DateFormat('dd/MM/yyyy')
              .format(searchProvider.selectedDate!);

      return matchesSearch && matchesDate;
    }).toList()

    // 🔥 SORT BY HIGHEST REPEAT
      ..sort((a, b) {
        final aCount = a.orderDetails?.length ?? 0;
        final bCount = b.orderDetails?.length ?? 0;
        return bCount.compareTo(aCount);
      });

    return Column(
      children: [
        /// 🔍 SEARCH
        SearchFilterBar<RepeatBuyersDetails>(
          provider: searchProvider,
          isPending: true,
        ),

        /// 📊 TABLE
        Expanded(
          child: filteredList.isEmpty
              ? const Center(child: NoData())
              : LayoutBuilder(
            builder: (context, constraints) {
              final double screenWidth = constraints.maxWidth;

              const int nameFlex = 3;
              const int placeFlex = 3;
              const int timesFlex = 2;
              const int actionFlex = 2;

              const int totalFlex =
                  nameFlex + placeFlex + timesFlex + actionFlex;

              final double nameWidth =
                  screenWidth * (nameFlex / totalFlex);
              final double placeWidth =
                  screenWidth * (placeFlex / totalFlex);
              final double timesWidth =
                  screenWidth * (timesFlex / totalFlex);
              final double actionWidth =
                  screenWidth * (actionFlex / totalFlex);

              final double rightWidth =
                  placeWidth + timesWidth + actionWidth;

              return Container(
                margin: EdgeInsets.symmetric(
                  horizontal: 2.w,
                  vertical: 1.h,
                ),
                decoration: BoxDecoration(
                  color: gWhiteColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: gHintTextColor.withAlpha(
                      AlphaHelper.fromOpacity(0.3),
                    ),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: HorizontalDataTable(
                    leftHandSideColumnWidth: nameWidth,
                    rightHandSideColumnWidth: rightWidth,
                    itemCount: filteredList.length,
                    itemExtent: rowHeight,
                    isFixedHeader: true,
                    headerWidgets: _buildHeaders(
                      nameWidth,
                      placeWidth,
                      timesWidth,
                      actionWidth,
                    ),
                    leftSideItemBuilder: (c, i) =>
                        _buildLeftRow(filteredList[i], nameWidth),
                    rightSideItemBuilder: (c, i) =>
                        _buildRightRow(
                          context,
                          filteredList[i],
                          placeWidth,
                          timesWidth,
                          actionWidth,
                        ),
                    leftHandSideColBackgroundColor: gWhiteColor,
                    rightHandSideColBackgroundColor: gWhiteColor,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// 🔹 HEADERS
  List<Widget> _buildHeaders(
      double name,
      double place,
      double times,
      double action,
      ) {
    return [
      _header('Name', name),
      _header('Place', place),
      _header('No. of times', times),
      _header('Action', action, showDivider: false),
    ];
  }

  Widget _header(
      String text,
      double width, {
        bool showDivider = true,
      }) {
    return Container(
      width: width,
      height: rowHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: gBgColor,
        border: Border(
          bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
          right: showDivider
              ? BorderSide(color: gHintTextColor.withAlpha(40))
              : BorderSide.none,
        ),
      ),
      child: SelectableText(
        text,
        style: TextStyle(
          fontFamily: fontMedium,
          fontSize: fontSize13,
        ),
      ),
    );
  }

  /// 🔹 LEFT COLUMN
  Widget _buildLeftRow(RepeatBuyersDetails data, double width) {
    return Container(
      width: width,
      height: rowHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
          right: BorderSide(color: gHintTextColor.withAlpha(40)),
        ),
      ),
      child: SelectableText(
        data.name ?? '-',
        maxLines: 1,
        style: TextStyle(
          fontSize: fontSize12,
          fontFamily: fontMedium,
        ),
      ),
    );
  }

  /// 🔹 RIGHT COLUMNS
  Widget _buildRightRow(
      BuildContext context,
      RepeatBuyersDetails data,
      double place,
      double times,
      double action,
      ) {
    final repeatCount = data.orderDetails?.length ?? 0;

    return Row(
      children: [
        _cell(
          place,
          SelectableText(
            "${data.city ?? '-'}, ${data.state ?? '-'}",
            style: TextStyle(
              fontSize: fontSize10,
              fontFamily: fontBook,
            ),
          ),
        ),
        _cell(
          times,
          repeatCount > 1
              ? buildRepeatBadge(repeatCount)
              : const SizedBox(),
        ),
        _cell(
          action,
          Tooltip(
            message: 'Previous Orders',
            child: IconButton(
              icon: Icon(
                Icons.history,
                size: 3.h,
                color: gSecondaryColor,
              ),
              onPressed: () {
                showPreviousOrdersPopup(
                  context,
                  title: data.name ?? '',
                  phone: data.phone ?? '',
                  orderDetails: data.orderDetails,
                  isFromProduct: true,
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _cell(double width, Widget child) {
    return Container(
      width: width,
      height: rowHeight,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
          right: BorderSide(color: gHintTextColor.withAlpha(40)),
        ),
      ),
      child: child,
    );
  }

  Widget buildRepeatBadge(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: kNumberCircleRed,
        borderRadius: BorderRadius.circular(20),
      ),
      child: SelectableText(
        count.toString(),
        style: TextStyle(
          fontSize: fontSize10,
          fontFamily: fontMedium,
          color: gWhiteColor,
        ),
      ),
    );
  }
}



// class ProductsListView extends StatefulWidget {
//   final RepeatAnalysis products;
//   final UserDetails? userDetails;
//   const ProductsListView({super.key, required this.products, this.userDetails});
//
//   @override
//   State<ProductsListView> createState() => _ProductsListViewState();
// }
//
// class _ProductsListViewState extends State<ProductsListView> {
//
//   @override
//   Widget build(BuildContext context) {
//     final searchProvider =
//     Provider.of<SearchFilterProvider<RepeatBuyersDetails>>(context);
//
//     List<RepeatBuyersDetails> filteredList = widget.products.repeatBuyersDetails!.where((item) {
//       final searchText = searchProvider.searchText.toLowerCase();
//
//       final nameMatch = (item.name ?? '').toLowerCase().contains(searchText);
//
//       final matchesSearch =
//       searchText.isEmpty ? true : (nameMatch);
//
//       final matchesDate = searchProvider.selectedDate == null
//           ? true
//           : DateFormat('dd/MM/yyyy')
//           .format(DateTime.parse(item.firstOrderDate ?? '')) ==
//           DateFormat('dd/MM/yyyy').format(searchProvider.selectedDate!);
//
//       return matchesSearch && matchesDate;
//     }).toList();
//
//     return Column(
//       children: [
//         SearchFilterBar<RepeatBuyersDetails>(
//           provider: searchProvider,
//           isPending: true,
//         ),
//         Expanded(
//           child: SingleChildScrollView(
//             child: filteredList.isNotEmpty
//                 ? buildGroupedList(filteredList)
//                 : const NoData(),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget buildGroupedList(List<RepeatBuyersDetails> list) {
//
//     return ListView.builder(
//       itemCount: list.length,
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       itemBuilder: (context, index) {
//         return buildMainView(list[index]);
//       },
//     );
//   }
//
//   Widget buildMainView(RepeatBuyersDetails data) {
//     return GestureDetector(
//       onTap: () {
//       },
//       child: Card(
//         color: gWhiteColor,
//         elevation: 1,
//         shadowColor: gBlackColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
//         margin: EdgeInsets.only(left: 1.5.w, right: 1.5.w, bottom: 1.5.h),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(6),
//           side: BorderSide(
//             color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.1)),
//             width: 1,
//           ),
//         ),
//         child: Padding(
//           padding: EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 2.h),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                   Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     SelectableText(
//                       data.name ?? "",
//                       style: AllListSelectableText().headingText(),
//                     ),
//                     const SizedBox(width: 6),
//                     Container(
//                       height: 20,
//                       width: 20,
//                       alignment: Alignment.center,
//                       decoration: const BoxDecoration(
//                         color: kNumberCircleRed,
//                         shape: BoxShape.circle,
//                       ),
//                       child: SelectableText(
//                         '${data.orderDetails?.length ?? 0}',
//                         style: TextStyle(
//                           fontSize: fontSize10,
//                           fontFamily: fontMedium,
//                           color: gWhiteColor,
//                           height: 1, // 🔥 IMPORTANT
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 SelectableText(
//                       "${data.city ?? "-"}, ${data.state ?? "-"} - ${data.pincode}.",
//                       style: AllListText().subHeadingText(),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }