import 'package:flutter/material.dart';

class HoverScaleWidget extends StatefulWidget {
  final Widget child;

  const HoverScaleWidget({
    super.key,
    required this.child,
  });

  @override
  State<HoverScaleWidget> createState() =>
      _HoverScaleWidgetState();
}

class _HoverScaleWidgetState
    extends State<HoverScaleWidget> {
  bool isHover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => isHover = true),
      onExit: (_) => setState(() => isHover = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 200),
        scale: isHover ? 1.05 : 1,
        child: widget.child,
      ),
    );
  }
}