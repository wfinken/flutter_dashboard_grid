import 'package:flutter/material.dart';

/// Custom painter that renders a dot-matrix grid overlay for edit mode.
///
/// This painter creates a subtle dot pattern used to indicate the grid structure
/// when the dashboard is in edit mode, following the Bento design system.
class GridOverlayPainter extends CustomPainter {
  /// The color used for the dots.
  final Color dotColor;

  /// The spacing between dots in logical pixels.
  final double spacing;

  /// Creates a [GridOverlayPainter] with the specified [dotColor] and [spacing].
  ///
  /// Typically:
  /// - [dotColor] should be `Theme.of(context).colorScheme.onSurface.withOpacity(0.05)`
  /// - [spacing] should be `40.0`
  const GridOverlayPainter({
    required this.dotColor,
    this.spacing = 40.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = dotColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.fill;

    // Draw dots in a grid pattern
    for (double x = spacing; x < size.width; x += spacing) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(GridOverlayPainter oldDelegate) {
    return oldDelegate.dotColor != dotColor || oldDelegate.spacing != spacing;
  }
}
