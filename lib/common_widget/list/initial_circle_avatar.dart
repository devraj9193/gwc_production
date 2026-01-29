import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

class InitialCircleAvatar extends StatelessWidget {
  final String? name;
  final double size;
  final Color backgroundColor;
  final Color textColor;
  final Color borderColor;

  const InitialCircleAvatar({
    Key? key,
    required this.name,
    this.size = 6.0, // in h units
    this.backgroundColor = Colors.white,
    this.textColor = const Color(0xFF9E9E9E), // gGreyColor
    this.borderColor = const Color(0xFF9E9E9E), // gGreyColor
  }) : super(key: key);

  String getInitials(String? name) {
    if (name == null || name.trim().isEmpty) return "";
    final parts = name.trim().split(RegExp(r"\s+"));
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    } else {
      return (parts.first[0] + parts.last[0]).toUpperCase();
    }
  }

  @override
  Widget build(BuildContext context) {
    final initials = getInitials(name);
    return Container(
      height: size.h,
      width: size.h,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: borderColor.withAlpha(128), // 0.5 opacity
        ),
      ),
      child: SelectableText(
        initials,
        style: TextStyle(
          fontSize: (size / 3).h,
          fontWeight: FontWeight.bold,
          color: textColor.withAlpha(179), // 0.7 opacity
        ),
      ),
    );
  }
}
