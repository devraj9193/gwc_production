import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:gwc_shipping_web/utils/responsive_helper.dart';

import '../../utils/constants.dart';
import '../common_search_bar.dart';

class DropdownGroupItem {
  final String value;
  final String label;

  DropdownGroupItem({required this.value, required this.label});
}

class CommonDropdown extends StatefulWidget {
  final String label;
  final String? value;
  final bool isApp;
  final List<String>? priority;
  final ValueChanged<String?> onChanged;
  final bool isFullBorder;
  final String? Function(String?)? validator;
  final double? height;
  final IconData? prefixIcon;
  final double? fullWidth;
  final Color? borderClr;
  final Color? focusedBorderColor;
  final Color? errorBorderColor;
  final double? borderWidth;
  final double contentPaddingHeight;
  final bool showCheckIcon;
  final bool enable;
  final Color? fillColor;
  final bool enableSearch;
  final double radius;
  final bool groupBy;
  final Map<String, List<DropdownGroupItem>>? groupedItems;

  const CommonDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.priority,
    this.isFullBorder = false,
    this.isApp = false,
    this.validator,
    this.height,
    this.fullWidth,
    this.prefixIcon,
    this.borderClr,
    this.focusedBorderColor,
    this.errorBorderColor,
    this.contentPaddingHeight = 1.3,
    this.borderWidth,
    this.showCheckIcon = true,
    this.enable = true,
    this.fillColor,
    this.enableSearch = false,
    this.radius = 8,
    this.groupBy = false,
    this.groupedItems,
  });

  @override
  State<CommonDropdown> createState() => _CommonDropdownState();
}

class _CommonDropdownState extends State<CommonDropdown> {
  final TextEditingController searchController = TextEditingController();

  InputBorder getInputBorder(Color color, double width) {
    return widget.isFullBorder
        ? OutlineInputBorder(
            borderRadius: BorderRadius.circular(widget.radius),
            borderSide: BorderSide(color: color, width: width),
          )
        : UnderlineInputBorder(
            borderSide: BorderSide(color: color, width: width),
          );
  }

  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;

  bool _isDropdownOpen = false;

  String get _selectedLabel {
    final groupedItems = widget.groupedItems;

    if (groupedItems != null) {
      for (final List<DropdownGroupItem> items in groupedItems.values) {
        for (final DropdownGroupItem item in items) {
          if (item.value == widget.value) {
            return item.label;
          }
        }
      }
    }

    return widget.value ?? '';
  }

  void _openExpandableMenu(BuildContext context, FormFieldState<String> field) {
    if (_isDropdownOpen) {
      _closeExpandableMenu();
      return;
    }

    final RenderBox renderBox = context.findRenderObject() as RenderBox;

    final Size size = renderBox.size;
    final Offset position = renderBox.localToGlobal(Offset.zero);

    final screenHeight = MediaQuery.of(context).size.height;

    // Available height below dropdown
    final availableHeight = (screenHeight - position.dy - size.height - 16)
        .clamp(150.0, screenHeight - 24);

    _isDropdownOpen = true;

    String? expandedVendor;
    String searchText = '';

    _overlayEntry = OverlayEntry(
      builder: (overlayContext) {
        final vendors = widget.groupedItems ?? {};

        return Stack(
          children: [
            // Outside tap
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _closeExpandableMenu,
                child: const SizedBox.expand(),
              ),
            ),

            CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              targetAnchor: Alignment.bottomLeft,
              followerAnchor: Alignment.topLeft,
              offset: const Offset(0, 6),
              child: Material(
                color: Colors.transparent,
                child: StatefulBuilder(
                  builder: (context, menuSetState) {
                    final filteredVendors = vendors.entries.where((entry) {
                      if (searchText.isEmpty) return true;

                      return entry.key.toLowerCase().contains(
                                searchText.toLowerCase(),
                              ) ||
                          entry.value.any(
                            (po) => po.label.toLowerCase().contains(
                                  searchText.toLowerCase(),
                                ),
                          );
                    }).toList();

                    final expandedPOCount = expandedVendor != null
                        ? vendors[expandedVendor]?.length ?? 0
                        : 0;

                    // Calculate height based on available data
                    final desiredHeight = 16.0 +
                        (widget.enableSearch ? 65.0 : 0.0) +
                        (filteredVendors.length * 58.0) +
                        (expandedPOCount * 44.0);

                    final menuHeight =
                        desiredHeight.clamp(120.0, availableHeight).toDouble();

                    return Container(
                      width: size.width,
                      height: menuHeight,
                      decoration: BoxDecoration(
                        color: gWhiteColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: borderColor.withAlpha(65),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha(22),
                            blurRadius: 24,
                            spreadRadius: 1,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          // SEARCH BAR - FIXED AT TOP
                          if (widget.enableSearch)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                12,
                                12,
                                12,
                                8,
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F7FB),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: Colors.grey.withAlpha(30),
                                  ),
                                ),
                                child: TextField(
                                  controller: searchController,
                                  autofocus: true,
                                  style: TextStyle(
                                    fontSize: fontSize11,
                                    fontFamily: fontMedium,
                                    color: gBlackColor,
                                  ),
                                  onChanged: (value) {
                                    menuSetState(() {
                                      searchText = value;
                                    });
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Search vendor or PO...',
                                    hintStyle: TextStyle(
                                      fontSize: fontSize11,
                                      color: gGreyColor,
                                      fontFamily: fontBook,
                                    ),
                                    prefixIcon: Icon(
                                      Icons.search_rounded,
                                      size: 21,
                                      color: gGreyColor,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: const EdgeInsets.symmetric(
                                      vertical: 15,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                          // VENDOR LIST / SEARCH RESULTS
                          Expanded(
                            child: filteredVendors.isEmpty
                                ? Center(
                                    child: Text(
                                      'No vendors or POs found',
                                      style: TextStyle(
                                        fontSize: fontSize11,
                                        color: gGreyColor,
                                        fontFamily: fontMedium,
                                      ),
                                    ),
                                  )
                                : searchText.trim().isNotEmpty

                                    // 🔍 SEARCH MODE - SHOW DIRECT PO RESULTS
                                    ? ListView(
                                        padding: const EdgeInsets.fromLTRB(
                                            10, 4, 10, 12),
                                        children: [
                                          for (final entry in filteredVendors)
                                            for (final po
                                                in entry.value.where((po) {
                                              return po.label
                                                      .toLowerCase()
                                                      .contains(
                                                        searchText
                                                            .toLowerCase(),
                                                      ) ||
                                                  entry.key
                                                      .toLowerCase()
                                                      .contains(
                                                        searchText
                                                            .toLowerCase(),
                                                      );
                                            }))
                                              InkWell(
                                                onTap: () {
                                                  field.didChange(po.value);
                                                  widget.onChanged(po.value);
                                                  _closeExpandableMenu();
                                                },
                                                child: Container(
                                                  margin: const EdgeInsets.only(
                                                      bottom: 6),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 13,
                                                    vertical: 13,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color:
                                                        widget.value == po.value
                                                            ? gPrimaryColor
                                                                .withAlpha(18)
                                                            : const Color(
                                                                0xFFF6F8FC),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                    border: Border.all(
                                                      color: widget.value ==
                                                              po.value
                                                          ? gPrimaryColor
                                                              .withAlpha(70)
                                                          : Colors.transparent,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      Icon(
                                                        Icons
                                                            .description_outlined,
                                                        color: gPrimaryColor,
                                                        size: 19,
                                                      ),
                                                      const SizedBox(width: 12),
                                                      Expanded(
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              po.label,
                                                              style: TextStyle(
                                                                fontSize:
                                                                    fontSize11,
                                                                fontFamily:
                                                                    fontBold,
                                                                color:
                                                                    gBlackColor,
                                                              ),
                                                            ),
                                                            const SizedBox(
                                                                height: 4),
                                                            Text(
                                                              entry.key,
                                                              style: TextStyle(
                                                                fontSize:
                                                                    fontSize09,
                                                                fontFamily:
                                                                    fontBook,
                                                                color:
                                                                    gGreyColor,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      if (widget.value ==
                                                          po.value)
                                                        Icon(
                                                          Icons.check_circle,
                                                          color: gPrimaryColor,
                                                          size: 19,
                                                        )
                                                      else
                                                        Icon(
                                                          Icons
                                                              .arrow_forward_ios_rounded,
                                                          size: 13,
                                                          color: gGreyColor,
                                                        ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                        ],
                                      )

                                    // NORMAL MODE - VENDOR GROUPING
                                    : ListView.builder(
                                        padding: const EdgeInsets.fromLTRB(
                                          10,
                                          4,
                                          10,
                                          12,
                                        ),
                                        itemCount: filteredVendors.length,
                                        itemBuilder: (context, index) {
                                          final entry = filteredVendors[index];

                                          final vendor = entry.key;
                                          final pos = entry.value;

                                          final isExpanded =
                                              expandedVendor == vendor;

                                          return Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 6),
                                            child: Column(
                                              children: [
                                                // VENDOR HEADER
                                                InkWell(
                                                  borderRadius:
                                                      BorderRadius.circular(11),
                                                  onTap: () {
                                                    menuSetState(() {
                                                      expandedVendor =
                                                          isExpanded
                                                              ? null
                                                              : vendor;
                                                    });
                                                  },
                                                  child: AnimatedContainer(
                                                    duration: const Duration(
                                                      milliseconds: 220,
                                                    ),
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 13,
                                                      vertical: 14,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: isExpanded
                                                          ? gPrimaryColor
                                                              .withAlpha(15)
                                                          : const Color(
                                                              0xFFF6F8FC,
                                                            ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        11,
                                                      ),
                                                      border: Border.all(
                                                        color: isExpanded
                                                            ? gPrimaryColor
                                                                .withAlpha(65)
                                                            : Colors
                                                                .transparent,
                                                      ),
                                                    ),
                                                    child: Row(
                                                      children: [
                                                        Container(
                                                          height: 35,
                                                          width: 35,
                                                          decoration:
                                                              BoxDecoration(
                                                            color: gPrimaryColor
                                                                .withAlpha(18),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        9),
                                                          ),
                                                          child: Icon(
                                                            Icons
                                                                .storefront_rounded,
                                                            size: 19,
                                                            color:
                                                                gPrimaryColor,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 11),
                                                        Expanded(
                                                          child: Text(
                                                            vendor,
                                                            maxLines: 2,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                            style: TextStyle(
                                                              fontSize:
                                                                  fontSize11,
                                                              fontFamily:
                                                                  fontBold,
                                                              color:
                                                                  gBlackColor,
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 6),
                                                        Container(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            horizontal: 9,
                                                            vertical: 5,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            color: gPrimaryColor
                                                                .withAlpha(18),
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        20),
                                                          ),
                                                          child: Text(
                                                            '${pos.length} POs',
                                                            style: TextStyle(
                                                              fontSize:
                                                                  fontSize09,
                                                              fontFamily:
                                                                  fontMedium,
                                                              color:
                                                                  gPrimaryColor,
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 7),
                                                        AnimatedRotation(
                                                          turns: isExpanded
                                                              ? 0.5
                                                              : 0,
                                                          duration:
                                                              const Duration(
                                                            milliseconds: 220,
                                                          ),
                                                          child: Icon(
                                                            Icons
                                                                .keyboard_arrow_down_rounded,
                                                            size: 22,
                                                            color:
                                                                gPrimaryColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),

                                                // EXPANDABLE PO ITEMS
                                                AnimatedSize(
                                                  duration: const Duration(
                                                    milliseconds: 250,
                                                  ),
                                                  curve: Curves.easeInOut,
                                                  alignment:
                                                      Alignment.topCenter,
                                                  child: isExpanded
                                                      ? Container(
                                                          width:
                                                              double.infinity,
                                                          margin:
                                                              const EdgeInsets
                                                                  .only(
                                                            top: 5,
                                                            left: 12,
                                                          ),
                                                          padding:
                                                              const EdgeInsets
                                                                  .only(
                                                            left: 12,
                                                          ),
                                                          decoration:
                                                              BoxDecoration(
                                                            border: Border(
                                                              left: BorderSide(
                                                                color: gPrimaryColor
                                                                    .withAlpha(
                                                                        100),
                                                                width: 2,
                                                              ),
                                                            ),
                                                          ),
                                                          child: Column(
                                                            children:
                                                                pos.where((po) {
                                                              return searchText
                                                                      .isEmpty ||
                                                                  po.label
                                                                      .toLowerCase()
                                                                      .contains(
                                                                        searchText
                                                                            .toLowerCase(),
                                                                      ) ||
                                                                  vendor
                                                                      .toLowerCase()
                                                                      .contains(
                                                                        searchText
                                                                            .toLowerCase(),
                                                                      );
                                                            }).map((po) {
                                                              final isSelected =
                                                                  widget.value ==
                                                                      po.value;

                                                              return InkWell(
                                                                onTap: () {
                                                                  field
                                                                      .didChange(
                                                                    po.value,
                                                                  );

                                                                  widget
                                                                      .onChanged(
                                                                    po.value,
                                                                  );

                                                                  _closeExpandableMenu();
                                                                },
                                                                child:
                                                                    Container(
                                                                  width: double
                                                                      .infinity,
                                                                  margin:
                                                                      const EdgeInsets
                                                                          .only(
                                                                    bottom: 4,
                                                                  ),
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .symmetric(
                                                                    horizontal:
                                                                        12,
                                                                    vertical:
                                                                        12,
                                                                  ),
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    color: isSelected
                                                                        ? gPrimaryColor
                                                                            .withAlpha(
                                                                                18)
                                                                        : Colors
                                                                            .transparent,
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(
                                                                      8,
                                                                    ),
                                                                  ),
                                                                  child: Row(
                                                                    children: [
                                                                      Icon(
                                                                        Icons
                                                                            .description_outlined,
                                                                        size:
                                                                            17,
                                                                        color: isSelected
                                                                            ? gPrimaryColor
                                                                            : gGreyColor,
                                                                      ),
                                                                      const SizedBox(
                                                                        width:
                                                                            10,
                                                                      ),
                                                                      Expanded(
                                                                        child:
                                                                            Text(
                                                                          po.label,
                                                                          maxLines:
                                                                              2,
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                          style:
                                                                              TextStyle(
                                                                            fontSize:
                                                                                fontSize10,
                                                                            fontFamily: isSelected
                                                                                ? fontBold
                                                                                : fontMedium,
                                                                            color:
                                                                                gBlackColor,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      if (isSelected)
                                                                        Icon(
                                                                          Icons
                                                                              .check_circle_rounded,
                                                                          size:
                                                                              18,
                                                                          color:
                                                                              gPrimaryColor,
                                                                        ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              );
                                                            }).toList(),
                                                          ),
                                                        )
                                                      : const SizedBox.shrink(),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _closeExpandableMenu() {
    _overlayEntry?.remove();
    _overlayEntry = null;

    _isDropdownOpen = false;
    searchController.clear();
  }

  Widget _buildExpandableDropdown() {
    return FormField<String>(
      initialValue: widget.value,
      validator: widget.validator ??
          (val) {
            if (val == null || val.isEmpty) {
              return 'Please select ${widget.label}';
            }
            return null;
          },
      builder: (field) {
        return CompositedTransformTarget(
          link: _layerLink,
          child: SizedBox(
            width: widget.fullWidth ??
                (ResponsiveHelper(context).isDesktop ? 20.w : 40.w),
            child: InkWell(
              onTap: widget.enable
                  ? () => _openExpandableMenu(context, field)
                  : null,
              child: InputDecorator(
                isEmpty: _selectedLabel.isEmpty,
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: widget.fillColor ?? gWhiteColor,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 1.w,
                    vertical: widget.isFullBorder
                        ? widget.contentPaddingHeight.h
                        : 0.5.h,
                  ),
                  border: getInputBorder(
                    widget.borderClr ?? borderColor,
                    widget.borderWidth ?? 1.2,
                  ),
                  enabledBorder: getInputBorder(
                    widget.borderClr ?? borderColor,
                    widget.borderWidth ?? 1.2,
                  ),
                  errorBorder: getInputBorder(
                    widget.errorBorderColor ?? borderColor,
                    1.2,
                  ),
                  focusedBorder: getInputBorder(
                    widget.focusedBorderColor ?? borderColor,
                    1.5,
                  ),
                  errorText: field.errorText,
                  prefixIcon: widget.prefixIcon != null
                      ? Icon(
                          widget.prefixIcon,
                          color: gGreyColor,
                          size: 2.5.h,
                        )
                      : null,
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.showCheckIcon &&
                          widget.value != null &&
                          widget.value!.isNotEmpty)
                        Icon(
                          Icons.check_circle,
                          color: gPrimaryColor,
                          size: 2.5.h,
                        ),
                      Icon(
                        _isDropdownOpen
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: gGreyColor,
                        size: 3.h,
                      ),
                      SizedBox(width: 1.w),
                    ],
                  ),
                  suffixIconConstraints: const BoxConstraints(
                    minWidth: 0,
                    minHeight: 0,
                  ),
                ),
                child: Text(
                  _selectedLabel.isNotEmpty ? _selectedLabel : widget.label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: fontSize10,
                    fontFamily:
                        _selectedLabel.isNotEmpty ? fontMedium : fontBook,
                    color: _selectedLabel.isNotEmpty ? gBlackColor : gGreyColor,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _closeExpandableMenu();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.groupBy) {
      return _buildExpandableDropdown();
    }

    // Keep your existing DropdownButtonFormField2 code here.
    final isDesktop = ResponsiveHelper(context).isDesktop;
    final defaultColor = widget.borderClr ?? borderColor;
    final focusColor = widget.focusedBorderColor ?? borderColor;
    final errColor = widget.errorBorderColor ?? borderColor;
    final width = widget.borderWidth ?? 1.2;

    return SizedBox(
      width: widget.fullWidth ?? (isDesktop ? 20.w : 40.w),
      child: DropdownButtonFormField2<String>(
        value: widget.value?.isNotEmpty == true ? widget.value : null,
        isExpanded: true,

        // TEXT STYLE
        style: TextStyle(
          overflow: TextOverflow.ellipsis,
          fontSize: fontSize12,
          color: gBlackColor,
          fontFamily: fontMedium,
        ),

        // REMOVE hintText from decoration
        decoration: InputDecoration(
          isDense: true,
          enabled: widget.enable,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 1.w,
            vertical:
                widget.isFullBorder ? widget.contentPaddingHeight.h : 0.5.h,
          ),
          border: getInputBorder(defaultColor, width),
          filled: true,

          fillColor: widget.fillColor ?? gWhiteColor, // ✅ FIX
          enabledBorder: getInputBorder(defaultColor, width),
          focusedBorder: getInputBorder(focusColor, width + 0.3),
          disabledBorder: getInputBorder(Colors.transparent, 0),
          errorBorder: getInputBorder(errColor, width),
          focusedErrorBorder: getInputBorder(errColor, width + 0.3),
          errorStyle: const TextStyle(height: 0.8, fontSize: 11),

          prefixIcon: widget.prefixIcon != null
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(
                    widget.prefixIcon,
                    size: 2.5.h,
                    color: gGreyColor,
                  ),
                )
              : null,

          prefixIconConstraints: const BoxConstraints(
            minWidth: 0,
            minHeight: 0,
          ),

          suffixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.showCheckIcon &&
                  widget.value != null &&
                  widget.value!.isNotEmpty &&
                  widget.value != 'Select Vendor')
                Icon(Icons.check, color: gPrimaryColor, size: 3.h),
              Icon(Icons.keyboard_arrow_down, color: gGreyColor, size: 3.h),
              SizedBox(width: 1.w),
            ],
          ),
        ),

// ⭐ PERFECT CENTER HINT — HERE
        hint: Text(
          widget.label,
          style: TextStyle(
            fontSize: fontSize10,
            fontFamily: fontBook,
            color: gGreyColor,
          ),
        ),

        iconStyleData: const IconStyleData(icon: SizedBox.shrink()),

        // ⭐ MENU STYLE
        buttonStyleData: const ButtonStyleData(
          padding: EdgeInsets.zero,
          width: double.infinity,
        ),

        dropdownStyleData: DropdownStyleData(
          offset: const Offset(0, -4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: gWhiteColor,
          ),
        ),

        menuItemStyleData: const MenuItemStyleData(
          height: 42, // uniform height -> no jumping
        ),

        // ITEMS
        items: widget.groupBy
            ? _buildGroupedItems()
            : widget.priority?.map((item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(
                    item.contains("||") ? item.split("||").last : item,
                    style: TextStyle(
                      fontSize: fontSize10,
                      fontFamily: fontMedium,
                      color: gBlackColor,
                    ),
                  ),
                );
              }).toList(),

        // VALIDATION
        validator: widget.validator ??
            (val) {
              if (val == null || val.isEmpty || val == widget.label) {
                return 'Please select ${widget.label}';
              }
              return null;
            },

        onChanged: widget.enable ? widget.onChanged : null,

        dropdownSearchData: widget.enableSearch
            ? DropdownSearchData(
                searchController: searchController,
                searchInnerWidgetHeight: 5.h,
                searchInnerWidget: Padding(
                    padding: EdgeInsets.only(top: 2.h, left: 1.w, right: 1.w),
                    child: CommonSearchBar(
                      controller: searchController,
                      width: 100,
                      autoFocus: true,
                    )),
                searchMatchFn: (item, searchValue) {
                  return item.value
                      .toString()
                      .toLowerCase()
                      .contains(searchValue.toLowerCase());
                },
              )
            : null,
        onMenuStateChange: (isOpen) {
          if (!isOpen) {
            searchController.clear();
          }
        },
      ),
    );
  }

  List<DropdownMenuItem<String>> _buildGroupedItems() {
    final items = <DropdownMenuItem<String>>[];

    widget.groupedItems?.forEach((vendor, pos) {
      // Vendor header
      items.add(
        DropdownMenuItem<String>(
          enabled: false,
          value: '__GROUP__$vendor',
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: gPrimaryColor.withAlpha(20),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              vendor,
              style: TextStyle(
                fontSize: fontSize12,
                fontFamily: fontBold,
                color: gPrimaryColor,
              ),
            ),
          ),
        ),
      );

      // Vendor POs
      for (final po in pos) {
        items.add(
          DropdownMenuItem<String>(
            value: po.value, // actual PO number
            child: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Text(
                po.label, // PO + date
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: fontSize10,
                  fontFamily: fontMedium,
                  color: gBlackColor,
                ),
              ),
            ),
          ),
        );
      }
    });

    return items;
  }
}
