import 'package:flutter/material.dart';
import '../painters/grid_overlay_painter.dart';

/// A workspace wrapper that applies edit mode visual effects.
///
/// When [isEditMode] is true, this widget applies:
/// - Shrink animation: Adds 24.0 padding around the workspace
/// - Framing: Applies 48.0 border radius and 2px colored border
/// - Grid overlay: Draws a dot-matrix pattern to indicate grid structure
class EditModeWorkspace extends StatelessWidget {
  /// Whether edit mode is active.
  final bool isEditMode;

  /// The child widget (typically the main workspace/dashboard).
  final Widget child;

  /// Animation duration for transitions.
  final Duration duration;

  /// Creates an [EditModeWorkspace] with the specified parameters.
  const EditModeWorkspace({
    super.key,
    required this.isEditMode,
    required this.child,
    this.duration = const Duration(milliseconds: 300),
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedPadding(
      padding: isEditMode ? const EdgeInsets.all(24.0) : EdgeInsets.zero,
      duration: duration,
      curve: Curves.easeInOut,
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          borderRadius:
              isEditMode ? BorderRadius.circular(48.0) : BorderRadius.zero,
          border: isEditMode
              ? Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.3),
                  width: 2.0,
                )
              : null,
        ),
        child: ClipRRect(
          borderRadius:
              isEditMode ? BorderRadius.circular(48.0) : BorderRadius.zero,
          child: Stack(
            children: [
              // Main workspace content
              child,

              // Grid overlay (only in edit mode)
              if (isEditMode)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: GridOverlayPainter(
                        dotColor: colorScheme.onSurface.withValues(alpha: 0.05),
                        spacing: 40.0,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
