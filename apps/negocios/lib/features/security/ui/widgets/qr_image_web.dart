import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

/// The QR in an `<img>` of the page (the CSP allows `data:` images,
/// ADR-0031).
class QrImage extends StatelessWidget {
  const QrImage({required this.data, required this.label, super.key});

  final String data;
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label,
    child: SizedBox.square(
      dimension: 176,
      child: HtmlElementView.fromTagName(
        tagName: 'img',
        onElementCreated: (element) => (element as web.HTMLImageElement)
          ..src = data
          ..alt = label
          ..style.width = '100%'
          ..style.height = '100%',
      ),
    ),
  );
}
