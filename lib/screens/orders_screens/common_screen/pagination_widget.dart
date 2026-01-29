import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/constants.dart';
import 'package:gwc_shipping_web/utils/opacity_to_alpha.dart';

class PaginationWidget extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final Function(int) onPageChanged;

  const PaginationWidget({
    Key? key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  }) : super(key: key);

  List<int> _getVisiblePages() {
    final List<int> pages = [];

    // Always add first page
    pages.add(1);

    // Show left dots if needed
    if (currentPage > 4) {
      pages.add(-1); // -1 means "..."
    }

    // Add middle range (current ± 2)
    int start = (currentPage - 2).clamp(2, totalPages - 1);
    int end = (currentPage + 2).clamp(2, totalPages - 1);
    for (int i = start; i <= end; i++) {
      pages.add(i);
    }

    // Show right dots if needed
    if (currentPage < totalPages - 3) {
      pages.add(-1); // -1 means "..."
    }

    // Always add last page if > 1
    if (totalPages > 1) {
      pages.add(totalPages);
    }

    return pages;
  }

  @override
  Widget build(BuildContext context) {
    final pages = _getVisiblePages();

    return Center(
      child: Container(
        decoration: BoxDecoration(color: gWhiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: gGreyColor.withAlpha(AlphaHelper.fromOpacity(0.5),),)
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min, // 👈 only takes needed width
          children: [
            // Prev Button
            IconButton(
              icon: Icon(Icons.chevron_left,size: 3.h,),
              onPressed: currentPage > 1
                  ? () => onPageChanged(currentPage - 1)
                  : null,
            ),

            // Page Numbers + Dots
            ...pages.map((page) {
              if (page == -1) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: SelectableText("..."),
                );
              }

              return GestureDetector(
                onTap: () => onPageChanged(page),
                child: Container(
                  decoration: const BoxDecoration(color: gWhiteColor),
                  padding: const EdgeInsets.all(8),
                  child: SelectableText(
                    "$page",
                    style: TextStyle(
                      color: page == currentPage ? gSecondaryColor : gBlackColor,
                      fontFamily:
                      page == currentPage ? fontBold : fontBook,
                      fontSize: page == currentPage ? fontSize16 : fontSize14,
                    ),
                  ),
                ),
              );
            }).toList(),

            // Next Button
            IconButton(
              icon: Icon(Icons.chevron_right,size: 3.h,),
              onPressed: currentPage < totalPages
                  ? () => onPageChanged(currentPage + 1)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
