import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';
import '../../../utils/shipping_member_storage.dart';

class PriceWidget extends StatelessWidget {
  final String? price;
  final String? doctorName;

  const PriceWidget({
    super.key,
    this.price,
    this.doctorName,
  });

  bool _hasValue(String? value) {
    final text = value?.trim() ?? '';
    return text.isNotEmpty && text.toLowerCase() != 'null';
  }

  Widget _buildInfoRow(
    String label,
    String? value, {
    Color? valueColor,
  }) {
    if (!_hasValue(value)) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: 0.5.h),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label : ',
              style: AllListText().otherText().copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.blueGrey.shade700,
                  ),
            ),
            TextSpan(
              text: value!.trim(),
              style: AllListText().subHeadingText().copyWith(
                    color: valueColor ?? gBlackColor,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!ShippingMemberStorage.isShowPriceUser) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoRow(
          'Price',
          _hasValue(price) ? '₹${price!.trim()}' : null,
          valueColor: Colors.green.shade700,
        ),
        _buildInfoRow(
          'Doctor Name',
          doctorName,
          valueColor: gSecondaryColor,
        ),
        SizedBox(height: 0.5.h)
      ],
    );
  }
}
