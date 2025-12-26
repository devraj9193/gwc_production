import 'package:flutter/material.dart';

class HeaderRow extends StatelessWidget {
  const HeaderRow({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.lightBlue.shade100,
      padding: const EdgeInsets.all(8),
      child: const Row(
        children: [
          Expanded(flex: 2, child: Text('Item Name')),
          Expanded(flex: 2, child: Text('QC Status')),
          Expanded(flex: 2, child: Text('Expiry Date')),
          Expanded(flex: 3, child: Text('File')),
          Expanded(flex: 2, child: Text('Quantity')),
          SizedBox(width: 40, child: Text('Unit')),
        ],
      ),
    );
  }
}
