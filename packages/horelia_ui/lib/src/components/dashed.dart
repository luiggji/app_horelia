import 'package:flutter/widgets.dart';
import 'package:horelia_ui/src/tokens/horelia_radii.dart';

/// A box with a dashed outline and no fill (DS-04, the waitlist card; the
/// "add a photo" square of CLI-44): something that is not there yet.
class HDashedBox extends StatelessWidget {
  /// Creates the box around [child].
  const HDashedBox({
    required this.color,
    required this.child,
    this.borderRadius = HoreliaRadii.cardRadius,
    this.strokeWidth = 1.5,
    super.key,
  });

  /// The color of the dashes.
  final Color color;

  /// The content.
  final Widget child;

  /// The corners of the outline.
  final BorderRadius borderRadius;

  /// The thickness of the dashes.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _DashedBoxPainter(
      color: color,
      borderRadius: borderRadius,
      strokeWidth: strokeWidth,
    ),
    child: child,
  );
}

/// A horizontal dashed line, as the cut of the appointment ticket (DS-04).
class HDashedLine extends StatelessWidget {
  /// Creates the line.
  const HDashedLine({required this.color, this.strokeWidth = 2, super.key});

  /// The color of the dashes.
  final Color color;

  /// The thickness of the line.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: strokeWidth,
    width: double.infinity,
    child: CustomPaint(
      painter: _DashedLinePainter(color: color, strokeWidth: strokeWidth),
    ),
  );
}

// Dash and gap, as a browser draws a dashed border of this thickness.
double _dash(double strokeWidth) => strokeWidth * 3;
double _gap(double strokeWidth) => strokeWidth * 2;

class _DashedBoxPainter extends CustomPainter {
  const _DashedBoxPainter({
    required this.color,
    required this.borderRadius,
    required this.strokeWidth,
  });

  final Color color;
  final BorderRadius borderRadius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final outline = Path()
      ..addRRect(
        borderRadius.toRRect(Offset.zero & size).deflate(strokeWidth / 2),
      );
    final dash = _dash(strokeWidth);
    final step = dash + _gap(strokeWidth);
    for (final metric in outline.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += step) {
        canvas.drawPath(metric.extractPath(start, start + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBoxPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.strokeWidth != strokeWidth;
}

class _DashedLinePainter extends CustomPainter {
  const _DashedLinePainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth;
    final y = size.height / 2;
    final dash = _dash(strokeWidth);
    final step = dash + _gap(strokeWidth);
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + dash).clamp(0, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
