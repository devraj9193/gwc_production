import 'package:flutter/material.dart';

import '../../../../utils/constants.dart';

class FooterLink extends StatefulWidget {
  final String title;
  final VoidCallback? onTap;

  const FooterLink({
    super.key,
    required this.title,
    this.onTap,
  });

  @override
  State<FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<FooterLink> {
  bool isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          isHovered = false;
        });
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            fontSize: isHovered ? fontSize12 : fontSize11,
            fontFamily: fontMedium,
            color: isHovered ? gSecondaryColor : gHintTextColor,
            decoration:
                isHovered ? TextDecoration.underline : TextDecoration.none,
            decorationColor: gSecondaryColor,
          ),
          child: Text(widget.title),
        ),
      ),
    );
  }
}
