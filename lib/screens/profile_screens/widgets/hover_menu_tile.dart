import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';

import '../../../utils/constants.dart';

class HoverMenuTile extends StatefulWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final VoidCallback onTap;
  final IconData? suffixIcon;

  const HoverMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    required this.onTap,this.suffixIcon = Icons.chevron_right,
  });

  @override
  State<HoverMenuTile> createState() => _HoverMenuTileState();
}

class _HoverMenuTileState extends State<HoverMenuTile> {
  bool isHover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => isHover = true),
      onExit: (_) => setState(() => isHover = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.identity()
            ..translate(0.0, isHover ? -2.0 : 0.0)
            ..scale(isHover ? 1.01 : 1.0),
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: isHover
                ? widget.iconColor.withAlpha(20)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor:
                widget.iconColor.withAlpha(12),
                child: Icon(
                  widget.icon,
                  size: 18,
                  color: widget.iconColor,
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontFamily: fontMedium,
                        fontSize: fontSize13,
                        color: gBlackColor,
                      ),
                    ),
                    Text(
                      widget.subtitle,
                      style: TextStyle(
                        color: newLightGreyColor,
                        fontSize: fontSize10,
                        fontFamily: fontBook,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                widget.suffixIcon,
                color: widget.iconColor,
                size: 3.h,
              ),
            ],
          ),
        ),
      ),
    );
  }
}