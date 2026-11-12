
import 'dart:async';
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

int _webImageViewCounter = 0;

Widget webImage(
    String url, {
      double? width,
      double? height,
      BoxFit fit = BoxFit.cover,
      double borderRadius = 0,
      bool isHovered = false,
    }) {
  if (!kIsWeb) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _placeholder(width, height),
      ),
    );
  }

  return _WebImage(
    key: ValueKey(url),
    url: url,
    width: width,
    height: height,
    fit: fit,
    borderRadius: borderRadius,
    isHovered: isHovered,
  );
}

Widget _placeholder(double? width, double? height) {
  return SizedBox(
    width: width,
    height: height,
    child: Container(
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_not_supported_outlined,
        color: Colors.grey.shade500,
      ),
    ),
  );
}

class _WebImage extends StatefulWidget {
  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double borderRadius;
  final bool isHovered;

  const _WebImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    required this.fit,
    required this.borderRadius,
    required this.isHovered,
  });

  @override
  State<_WebImage> createState() => _WebImageState();
}

class _WebImageState extends State<_WebImage> {
  late final String _viewType;
  late final html.DivElement _container;
  late final html.ImageElement _image;

  StreamSubscription<html.Event>? _loadSubscription;
  StreamSubscription<html.Event>? _errorSubscription;

  bool _failed = false;

  @override
  void initState() {
    super.initState();

    _viewType = 'web-image-${++_webImageViewCounter}';

    _container = html.DivElement()
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.display = 'flex'
      ..style.justifyContent = 'center'
      ..style.alignItems = 'center'
      ..style.overflow = 'hidden'
      ..style.borderRadius = '${widget.borderRadius}px';

    _image = html.ImageElement()
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.objectFit = _objectFit(widget.fit)
      ..style.borderRadius = '${widget.borderRadius}px'
      ..style.transition = 'transform 300ms';

    _updateHover();

    _loadSubscription = _image.onLoad.listen((_) {
      if (!mounted) return;

      setState(() {
        _failed = false;
      });
    });

    _errorSubscription = _image.onError.listen((_) {
      if (!mounted || _failed) return;

      setState(() {
        _failed = true;
      });
    });

    _container.append(_image);

    // Register this view type once for this widget State.
    // Never register the same view type again.
    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
          (int viewId) => _container,
    );

    _image.src = widget.url;
  }

  String _objectFit(BoxFit fit) {
    switch (fit) {
      case BoxFit.cover:
        return 'cover';
      case BoxFit.fill:
        return 'fill';
      case BoxFit.contain:
        return 'contain';
      case BoxFit.fitWidth:
        return 'contain';
      case BoxFit.fitHeight:
        return 'contain';
      case BoxFit.none:
        return 'none';
      case BoxFit.scaleDown:
        return 'scale-down';
    }
  }

  void _updateHover() {
    _image.style.transform =
    widget.isHovered ? 'scale(1.05)' : 'scale(1)';
  }

  @override
  void didUpdateWidget(covariant _WebImage oldWidget) {
    super.didUpdateWidget(oldWidget);

    _container.style.borderRadius = '${widget.borderRadius}px';
    _image.style.borderRadius = '${widget.borderRadius}px';
    _image.style.objectFit = _objectFit(widget.fit);

    _updateHover();

    if (oldWidget.url != widget.url) {
      _failed = false;
      _image.src = widget.url;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          HtmlElementView(viewType: _viewType),
          if (_failed)
            Positioned.fill(
              child: _placeholder(widget.width, widget.height),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _loadSubscription?.cancel();
    _errorSubscription?.cancel();
    super.dispose();
  }
}
