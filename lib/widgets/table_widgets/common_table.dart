import 'package:flutter/material.dart';
import '../../utils/constants.dart';

class CommonTable extends StatefulWidget {
  final List<String> headers;
  final List<List<Widget>> rows;
  final List<double> columnWidths;
  final double rowHeight;
  final Color headerColor;
  final List<Color>? headerColors;
  final bool border;
  final Set<int>? expandableRows;
  final bool hasBottomRadius;
  final Widget Function(int rowIndex)? expandedWidgetBuilder;

  final bool showSelectAll;
  final bool selectAllValue;
  final ValueChanged<bool>? onSelectAllChanged;

  final Color Function(int rowIndex, int columnIndex, Widget cell)?
      cellColorCondition;
  const CommonTable({
    super.key,
    required this.headers,
    required this.rows,
    required this.columnWidths,
    this.rowHeight = 56,
    this.headerColor = gBgColor,
    this.headerColors,
    this.border = false,
    this.cellColorCondition,
    this.expandableRows,
    this.expandedWidgetBuilder,
    this.hasBottomRadius = true,

    this.showSelectAll = false,
    this.selectAllValue = false,
    this.onSelectAllChanged,
  });

  @override
  State<CommonTable> createState() => _CommonTableState();
}

class _CommonTableState extends State<CommonTable> {
  late ScrollController _leftVertical;
  late ScrollController _rightVertical;

  final ScrollController _horizontal = ScrollController();

  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();

    _leftVertical = ScrollController();
    _rightVertical = ScrollController();

    _leftVertical.addListener(() {
      if (_isSyncing) return;
      _isSyncing = true;
      _rightVertical.jumpTo(_leftVertical.offset);
      _isSyncing = false;
    });

    _rightVertical.addListener(() {
      if (_isSyncing) return;
      _isSyncing = true;
      _leftVertical.jumpTo(_rightVertical.offset);
      _isSyncing = false;
    });
  }

  @override
  void dispose() {
    _leftVertical.dispose();
    _rightVertical.dispose();
    _horizontal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fixedWidth = widget.columnWidths.first;

    final scrollableWidth =
        widget.columnWidths.skip(1).fold<double>(0, (a, b) => a + b);

    final BorderRadius tableRadius = BorderRadius.only(
      topLeft: const Radius.circular(10),
      topRight: const Radius.circular(10),
      bottomLeft:
          widget.hasBottomRadius ? const Radius.circular(10) : Radius.zero,
      bottomRight:
          widget.hasBottomRadius ? const Radius.circular(10) : Radius.zero,
    );

    return Container(
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: tableRadius,
        border: Border.all(
          color: gHintTextColor.withAlpha(60),
          width: 1.2,
        ),
      ),
      child: ClipRRect(
        borderRadius: tableRadius,
        child: Row(
          children: [
            /// FIXED LEFT COLUMN
            SizedBox(
              width: fixedWidth,
              child: Column(
                children: [
                  widget.showSelectAll
                      ? Container(
                    width: fixedWidth,
                    height: 56,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: widget.headerColors?.firstOrNull ??
                          widget.headerColor,
                      border: Border(
                        bottom: BorderSide(
                          color: gHintTextColor.withAlpha(40),
                        ),
                        right: widget.border
                            ? BorderSide.none
                            : BorderSide(
                          color: gHintTextColor.withAlpha(40),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Transform.scale(
                          scale: 0.75,
                          child: Checkbox(
                            value: widget.selectAllValue,
                            activeColor: gSecondaryColor,
                            onChanged: widget.onSelectAllChanged == null
                                ? null
                                : (value) {
                              widget.onSelectAllChanged!(
                                value ?? false,
                              );
                            },
                          ),
                        ),
                        Expanded(
                          child: Text(
                            widget.headers.first,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: fontMedium,
                              fontSize: fontSize12,
                              color: widget.headerColors?.first ??
                                  gBlackColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                      : _headerCell(
                    widget.headers.first,
                    fixedWidth,
                    clr: widget.headerColors?[0],
                  ),
                  Expanded(
                    child: ListView.builder(
                      controller: _leftVertical,
                      itemCount: widget.rows.length,
                      itemBuilder: (_, index) {
                        return _bodyCell(
                          widget.rows[index].first,
                          fixedWidth,
                          index,
                          0,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            /// SCROLLABLE RIGHT SIDE
            Expanded(
              child: Scrollbar(
                controller: _horizontal,
                thumbVisibility: true,
                child: SingleChildScrollView(
                  controller: _horizontal,
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: scrollableWidth,
                    child: Column(
                      children: [
                        Row(
                          children: List.generate(
                            widget.headers.length - 1,
                            (i) => _headerCell(
                              widget.headers[i + 1],
                              widget.columnWidths[i + 1],
                              clr: widget.headerColors?[i + 1],
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            controller: _rightVertical,
                            itemCount: widget.rows.length,
                            itemBuilder: (_, index) {
                              final row = widget.rows[index];

                              return Row(
                                children: List.generate(
                                  row.length - 1,
                                  (i) => _bodyCell(
                                    row[i + 1],
                                    widget.columnWidths[i + 1],
                                    index,
                                    i + 1,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _headerCell(String text, double width, {Color? clr}) {
    return Container(
      width: width,
      height: 56,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: widget.headerColor,
        border: Border(
          bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
          right: widget.border
              ? BorderSide.none
              : BorderSide(color: gHintTextColor.withAlpha(40)),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: fontMedium,
          fontSize: fontSize12,
          color: clr ?? gBlackColor,
        ),
      ),
    );
  }

  Widget _bodyCell(
    Widget child,
    double width,
    int rowIndex,
    int columnIndex,
  ) {
    return Container(
      width: width,
      height: widget.rowHeight,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: widget.cellColorCondition != null
            ? widget.cellColorCondition!(rowIndex, columnIndex, child)
            : null,
        border: Border(
          bottom: BorderSide(color: gHintTextColor.withAlpha(40)),
          right: widget.border
              ? BorderSide.none
              : BorderSide(color: gHintTextColor.withAlpha(40)),
        ),
      ),
      child: child,
    );
  }
}
