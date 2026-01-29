import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import '../../../utils/constants.dart';

class FixedColumnWidget extends StatefulWidget {
  final List<DataRow> rowList;
  final String title;
  const FixedColumnWidget({
    Key? key,
    required this.rowList,
    required this.title,
  }) : super(key: key);

  @override
  State<FixedColumnWidget> createState() => _FixedColumnWidgetState();
}

class _FixedColumnWidgetState extends State<FixedColumnWidget> {
  @override
  Widget build(BuildContext context) {
    return DataTable(
      showCheckboxColumn: false,
      columnSpacing: 40,
      dataTextStyle: TextStyle(
        fontFamily: fontMedium,
        fontSize: fontSize13,
        color: gBlackColor,
      ),
      dataRowMinHeight: 7.h,
      dataRowMaxHeight: 12.h,
      columns: [
        DataColumn(
          label: SelectableText(widget.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: fontMedium,
                fontSize: fontSize13,
                color: gBlackColor,
              )),
        ),
      ],
      rows: widget.rowList,
    );
  }
}
