import 'package:flutter/material.dart';
import 'package:horelia_ui/horelia_ui.dart';

/// Off the web: a box in the place of the QR.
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
      child: ColoredBox(color: HoreliaColors.of(context).surface),
    ),
  );
}
