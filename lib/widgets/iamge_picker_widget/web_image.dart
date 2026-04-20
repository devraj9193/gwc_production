// --- imports ---
import 'dart:html' as html;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// --- registry cache ---
final Set<String> _registeredViews = {};

Widget webImage(
  String url, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  VoidCallback? onTap,
}) {
  // -------- MOBILE / DESKTOP --------
  if (!kIsWeb) {
    return GestureDetector(
      onTap: onTap,
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
      ),
    );
  }

  // -------- WEB --------
  final viewType = 'web-image-$url';

  if (!_registeredViews.contains(viewType)) {
    _registeredViews.add(viewType);

    // ignore: undefined_prefixed_name
    ui.platformViewRegistry.registerViewFactory(viewType, (int id) {
      final img = html.ImageElement()
        ..src = url
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.display = 'block'
        ..style.objectFit = _boxFitToCss(fit);

      img.onError.listen((_) {
        img.replaceWith(
          html.DivElement()
            ..style.width = '100%'
            ..style.height = '100%'
            ..style.display = 'flex'
            ..style.alignItems = 'center'
            ..style.justifyContent = 'center'
            ..style.fontSize = '36px'
            // 👇 force black & white
            ..style.filter = 'grayscale(100%) contrast(120%)'
            ..text = '🖼️',
        );
      });

      return img;
    });
  }

  return SizedBox(
    width: width,
    height: height,
    child: Stack(
      children: [
        HtmlElementView(viewType: viewType),
        if (onTap != null)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: onTap,
            ),
          ),
      ],
    ),
  );
}

// --- BoxFit → CSS mapping ---
String _boxFitToCss(BoxFit fit) {
  switch (fit) {
    case BoxFit.contain:
      return 'contain';
    case BoxFit.fill:
      return 'fill';
    case BoxFit.none:
      return 'none';
    case BoxFit.scaleDown:
      return 'scale-down';
    case BoxFit.cover:
    default:
      return 'cover';
  }
}
