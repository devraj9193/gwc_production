import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import 'icon_button.dart';

enum TopAction { none, search }

class CommonTopActionBar extends StatefulWidget {
  final Widget? searchWidget;
  final VoidCallback? onAdd;
  final VoidCallback? onUpload;
  final VoidCallback? onDate;
  final VoidCallback? onSearchClose;

  final Widget? dropdown1;
  final Widget? dropdown2;
  final Widget? dropdown3;

  const CommonTopActionBar({
    super.key,
    this.onAdd,
    this.onUpload,
    this.onDate,
    this.searchWidget,
    this.dropdown1,
    this.dropdown2,
    this.dropdown3,
    this.onSearchClose,
  });

  @override
  State<CommonTopActionBar> createState() => _CommonTopActionBarState();
}

class _CommonTopActionBarState extends State<CommonTopActionBar> {
  TopAction activeAction = TopAction.none;

  void toggleSearch() {
    setState(() {
      if (activeAction == TopAction.search) {
        // 🔥 closing search
        activeAction = TopAction.none;
        widget.onSearchClose?.call(); // 👈 CLEAR SEARCH
      } else {
        activeAction = TopAction.search;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [

          /// 🔥 SEARCH FIELD (NO EXPANDED)
          if (activeAction == TopAction.search &&
              widget.searchWidget != null)
            widget.searchWidget!,

          /// RIGHT SIDE CONTROLS
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              /// DROPDOWNS (hide when searching)
              if (activeAction != TopAction.search &&
                  (widget.dropdown1 != null ||
                      widget.dropdown2 != null ||
                      widget.dropdown3 != null))
                _dropdownRow(),

              if (widget.searchWidget != null) ...[
                const SizedBox(width: 8),
                IconButtonWidget(
                  msg: "Search",
                  icon: activeAction == TopAction.search
                      ? Icons.close
                      : Icons.search,
                  onTap: toggleSearch,
                ),
              ],

              if (widget.onUpload != null) ...[
                const SizedBox(width: 8),
                IconButtonWidget(
                  msg: "Upload File",
                  icon: Icons.upload_file,
                  onTap: widget.onUpload!,
                ),
              ],

              if (widget.onDate != null) ...[
                const SizedBox(width: 8),
                IconButtonWidget(
                  msg: "Date",
                  icon: Icons.date_range_outlined,
                  onTap: widget.onDate!,
                ),
              ],

              if (widget.onAdd != null) ...[
                const SizedBox(width: 8),
                IconButtonWidget(
                  msg: "Create",
                  icon: Icons.add,
                  onTap: widget.onAdd!,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  /// ---------------- DROPDOWNS (RIGHT SIDE) ----------------
  Widget _dropdownRow() {
    final dropdowns = [
      widget.dropdown1,
      widget.dropdown2,
      widget.dropdown3,
    ].where((e) => e != null).toList();

    if (dropdowns.isEmpty) return const SizedBox();

    // ✅ single dropdown
    if (dropdowns.length == 1) {
      return dropdowns.first!;
    }

    // ✅ multiple dropdowns (NO Expanded)
    return Row(
      mainAxisSize: MainAxisSize.min, // ⭐ VERY IMPORTANT
      children: [
        for (int i = 0; i < dropdowns.length; i++) ...[
          Flexible(
            fit: FlexFit.loose,
            child: dropdowns[i]!,
          ),
          if (i != dropdowns.length - 1) const SizedBox(width: 8),
        ]
      ],
    );
  }
}
