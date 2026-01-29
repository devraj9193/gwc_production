import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/common_screen_widget.dart';
import '../../../utils/constants.dart';

class DialogTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final String unitText;
  final String? Function(String?)? validator;

  const DialogTextField({
    Key? key,
    this.controller,
    required this.hintText,
    this.unitText = "cm",
    this.validator,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 7.h,
      width: 23.w,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.5),
            blurRadius: 2,
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextFormField(
              controller: controller,
              textAlign: TextAlign.start,
              validator: validator,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: false,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^[0-9]+\.?[0-9]*')),
              ],
              decoration: InputDecoration(
                contentPadding: EdgeInsets.only(left: 1.w),
                hintText: hintText,
                hintStyle: LoginScreen().hintTextField(),
                border: InputBorder.none,
              ),
              style: LoginScreen().mainTextField(),
            ),
          ),
          Container(
            height: 8.h,
            padding: EdgeInsets.symmetric(horizontal: 1.w),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(10),
                bottomRight: Radius.circular(10),
              ),
              color: Colors.blueAccent,
            ),
            child: Center(
              child: SelectableText(
                unitText,
                style: TextStyle(
                  fontFamily: "GothamBook",
                  color: gWhiteColor,
                  fontSize: 13.dp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
