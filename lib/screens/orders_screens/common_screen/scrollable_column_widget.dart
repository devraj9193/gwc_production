import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../../utils/constants.dart';

class ScrollableColumnWidget extends StatefulWidget {
  final List<DataRow> rowList;
  final List<DataColumn> columnList;
  const ScrollableColumnWidget({
    Key? key,
    required this.rowList,
    required this.columnList,
  }) : super(key: key);

  @override
  State<ScrollableColumnWidget> createState() => _ScrollableColumnWidgetState();
}

class _ScrollableColumnWidgetState extends State<ScrollableColumnWidget> {
  int selectedItem = -1;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(50.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        controller: _scrollController,
        child: DataTable(
          showCheckboxColumn: false,
          columnSpacing: 40,
          dataTextStyle: TextStyle(
            fontFamily: fontBook,
            fontSize: fontSize13,
            color: gBlackColor,
          ),
          dataRowMinHeight: 7.h,
          dataRowMaxHeight: 12.h,
          columns: widget.columnList,
          rows: widget.rowList,
        ),
      ),
    );
  }
}
