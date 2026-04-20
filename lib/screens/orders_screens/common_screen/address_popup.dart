import 'package:flutter/material.dart';

import '../../../controller/model/shipping_orders_model/order_lists_model.dart';
import '../../../utils/common_utils.dart';
import '../../../utils/constants.dart';

class AddressPopup extends StatefulWidget {
  final PendingList? pending;
  final Orders? delivered;
  final bool isDelivered;

  const AddressPopup({
    super.key,
    this.pending,
    this.delivered,
    this.isDelivered = false,
  });

  @override
  State<AddressPopup> createState() => _AddressPopupState();
}

class _AddressPopupState extends State<AddressPopup> {
  Widget buildRow(String title, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: SelectableText(
              title,
              style: TextStyle(
                fontSize: fontSize10,
                fontFamily: fontBook,
                color: gHintTextColor,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              SafeString.value(value),
              style: TextStyle(
                fontSize: fontSize12,
                fontFamily: fontMedium,
                color: gBlackColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    /// 🔥 Decide which data to show
    final address = widget.isDelivered
        ? widget.delivered?.teamPatients?.patient
        : widget.pending?.patient;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        buildRow("Address No: ", address?.user?.address),
        buildRow("Address: ", address?.address2),
        buildRow("State: ", address?.state),
        buildRow("City: ", address?.city),
        buildRow("Country: ", address?.country),
        buildRow("Pincode: ", address?.user?.pincode),
      ],
    );
  }
}
