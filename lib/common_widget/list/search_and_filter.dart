import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:intl/intl.dart';

import '../../controller/providers/search_filter_provider.dart';
import '../../screens/profile_screens/purchase_list_screens/create_purchase_request/widgets/common_drop_down.dart';
import '../../utils/constants.dart';
import '../../utils/opacity_to_alpha.dart';

class SearchFilterBar<T> extends StatelessWidget {
  final SearchFilterProvider<T> provider;
  final bool isPending;
  final VoidCallback? isOnSummary;
  const SearchFilterBar({
    Key? key,
    required this.provider,
    this.isPending = false,
    this.isOnSummary,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 2.h, left: 2.w, right: 2.w),
      child: Row(
        children: [
          Expanded(
            child: provider.isSearchMode
                ? Container(
                    height: 6.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.white,
                      border: Border.all(
                        color:
                            gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.3)),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: gGreyColor
                              .withAlpha(AlphaHelper.fromOpacity(0.3)),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: TextFormField(
                        cursorColor: gBlackColor,
                        cursorHeight: 2.h,
                        decoration: InputDecoration(
                          prefixIcon: Icon(
                            Icons.search,
                            size: 2.5.h,
                            color: gHintTextColor,
                          ),
                          hintText: "Search...",
                          suffixIcon: provider.searchText.isNotEmpty
                              ? IconButton(
                                  icon: Icon(
                                    Icons.close_outlined,
                                    size: 2.5.h,
                                    color: gHintTextColor,
                                  ),
                                  onPressed: () {
                                    provider.searchController.clear();
                                  },
                                )
                              : null,
                          hintStyle: TextStyle(
                            fontSize: 12.dp,
                            color: gHintTextColor,
                            fontFamily: fontMedium,
                          ),
                          border: InputBorder.none,
                        ),
                        controller: provider.searchController,
                        autofocus: true,
                        style: fieldTextStyle(),
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      (!isPending)
                          ? Text(
                              provider.selectedCourier,
                              style: TextStyle(
                                fontSize: 14.dp,
                                fontFamily: fontMedium,
                                color: gBlackColor,
                              ),
                            )
                          : Text(
                              provider.selectedDate == null
                                  ? 'All'
                                  : DateFormat('dd MMM yyyy')
                                      .format(provider.selectedDate!),
                              style: TextStyle(
                                fontSize: fontSize16,
                                fontFamily: fontMedium,
                                color: gBlackColor,
                              ),
                            ),
                      isPending
                          ? Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                (provider.selectedDate != null)
                                    ? GestureDetector(
                                        onTap: () =>
                                            provider.clearSelectedDate(),
                                        child: Container(
                                          padding: const EdgeInsets.all(5),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: gGreyColor.withAlpha(
                                                    AlphaHelper.fromOpacity(
                                                        0.5)),
                                                blurRadius: 8,
                                                offset: const Offset(2, 3),
                                              ),
                                            ],
                                          ),
                                          child: Icon(Icons.close,
                                              size: 3.h, color: gBlackColor),
                                        ),
                                      )
                                    : Row(
                                      children: [
                                        if (isOnSummary != null) ...[
                                          GestureDetector(
                                            onTap: isOnSummary,
                                            child: Container(
                                              padding: const EdgeInsets.all(5),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                shape: BoxShape.circle,
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                                                    blurRadius: 8,
                                                    offset: const Offset(2, 3),
                                                  ),
                                                ],
                                              ),
                                              child: Icon(Icons.summarize_outlined,
                                                  size: 3.h, color: gBlackColor),
                                            ),
                                          ),
                                          SizedBox(width: 1.w),
                                        ],
                                        GestureDetector(
                                            onTap: () async {
                                              final pickedDate =
                                                  await showDatePicker(
                                                context: context,
                                                initialDate: DateTime.now(),
                                                firstDate: DateTime(2000),
                                                lastDate: DateTime.now(),
                                              );
                                              if (pickedDate != null) {
                                                provider
                                                    .setSelectedDate(pickedDate);
                                              }
                                            },
                                            child: Container(
                                              padding: const EdgeInsets.all(5),
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                shape: BoxShape.circle,
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: gGreyColor.withAlpha(
                                                        AlphaHelper.fromOpacity(
                                                            0.5)),
                                                    blurRadius: 8,
                                                    offset: const Offset(2, 3),
                                                  ),
                                                ],
                                              ),
                                              child: Icon(Icons.date_range_outlined,
                                                  size: 3.h, color: gBlackColor),
                                            ),
                                          ),
                                      ],
                                    ),
                              ],
                            )
                          : SizedBox(
                              width:
                                  MediaQuery.of(context).size.shortestSide < 600
                                      ? 40.w
                                      : 20.w,
                              child: CommonDropdown(
                                label: '',
                                value: provider.selectedCourier,
                                priority: provider.courierNames,
                                showCheckIcon: false,
                                isFullBorder: true,
                                onChanged: (val) {
                                  if (val != null) {
                                    provider.setSelectedCourier(val);
                                  }
                                },
                              ),
                            ),
                    ],
                  ),
          ),
          SizedBox(width: 1.w),
          GestureDetector(
            onTap: () => provider.toggleSearchMode(),
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
                    blurRadius: 8,
                    offset: const Offset(2, 3),
                  ),
                ],
              ),
              child: Icon(provider.searchIcon, size: 3.h, color: gBlackColor),
            ),
          ),
        ],
      ),
    );
  }
}

// class SearchFilterBar<T> extends StatelessWidget {
//   final SearchFilterProvider<T> provider;
//
//   const SearchFilterBar({Key? key, required this.provider}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.only(top: 2.h, left: 1.w, right: 1.w),
//       child: Row(
//         children: [
//           Expanded(
//             child: provider.isSearchMode
//                 ? Container(
//                     height: 6.h,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(8),
//                       color: Colors.white,
//                       border: Border.all(
//                         color:
//                             gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.3)),
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                             color: gGreyColor
//                                 .withAlpha(AlphaHelper.fromOpacity(0.3)),
//                             blurRadius: 2)
//                       ],
//                     ),
//                     child: Center(
//                       child: TextFormField(
//                         cursorColor: gBlackColor,
//                         cursorHeight: 2.h,
//                         decoration: InputDecoration(
//                           prefixIcon: Icon(
//                             Icons.search,
//                             size: 2.5.h,
//                             color: gHintTextColor,
//                           ),
//                           hintText: "Search...",
//                           suffixIcon: provider.searchText.isNotEmpty
//                               ? IconButton(
//                                   icon: Icon(
//                                     Icons.close_outlined,
//                                     size: 2.h,
//                                     color: gHintTextColor,
//                                   ),
//                                   onPressed: () {
//                                     provider.searchController.clear();
//                                   },
//                                 )
//                               : null,
//                           hintStyle: TextStyle(
//                             fontSize: 12.dp,
//                             color: gHintTextColor,
//                             fontFamily: fontMedium,
//                           ),
//                           border: InputBorder.none,
//                         ),
//                         controller: provider.searchController,
//                         autofocus: true,
//                         style: fieldTextStyle(),
//                       ),
//                     ),
//                   )
//                 : Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         provider.selectedCourier,
//                         style: TextStyle(
//                           fontSize: 12.dp,
//                           fontFamily: fontMedium,
//                           color: gBlackColor,
//                         ),
//                       ),
//                       SizedBox(width:MediaQuery.of(context).size.shortestSide < 600
//                           ? 40.w
//                           : 20.w,
//                         child: CommonDropdown(
//                           label: '',
//                           value: provider.selectedCourier,
//                           priority: provider.courierNames,
//                           showCheckIcon: false,
//                           isFullBorder: true,
//                           onChanged: (val) {
//                             if (val != null) provider.setSelectedCourier(val);
//                           },
//                         ),
//                       ),
//                     ],
//                   ),
//           ),
//           SizedBox(width: 1.w),
//           GestureDetector(
//             onTap: () => provider.toggleSearchMode(),
//             child: Container(
//               padding: const EdgeInsets.all(5),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 shape: BoxShape.circle,
//                 boxShadow: [
//                   BoxShadow(
//                     color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5)),
//                     blurRadius: 8,
//                     offset: const Offset(2, 3),
//                   ),
//                 ],
//               ),
//               child: Icon(provider.searchIcon, size: 2.5.h, color: gBlackColor),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
