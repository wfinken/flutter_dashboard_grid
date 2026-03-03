import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/grid_item.dart';

/// A card wrapper for grid items following the Bento design system.
///
/// This widget provides:
/// - Themed border and background from `colorScheme`
/// - Edit mode handles (drag indicator, cycle size, delete)
/// - Content de-emphasis in edit mode (blur + grayscale filter)
class BentoCard extends StatefulWidget {
  /// The grid item this card represents.
  final GridItem item;

  /// Whether edit mode is active.
  final bool isEditMode;

  /// An optional header widget that remains clear (not blurred) in edit mode.
  final Widget? header;

  /// The child widget to display inside the card.
  final Widget child;

  /// Callback when the cycle size button is pressed.
  final VoidCallback? onCycleSize;

  /// Callback when the delete button is pressed.
  final VoidCallback? onDelete;

  /// Border radius for the card.
  final double borderRadius;

  /// Whether to show the default drag handle in edit mode.
  final bool showDefaultDragHandle;

  /// Builder for the drag handle, allowing it to be wrapped in a Draggable or similar.
  final Widget Function(BuildContext context, Widget handle)? dragHandleBuilder;

  /// Creates a [BentoCard] with the specified parameters.
  const BentoCard({
    super.key,
    required this.item,
    required this.child,
    this.header,
    this.isEditMode = false,
    this.onCycleSize,
    this.onDelete,
    this.borderRadius = 32.0,
    this.showDefaultDragHandle = true,
    this.dragHandleBuilder,
  });

  @override
  State<BentoCard> createState() => _BentoCardState();
}

class _BentoCardState extends State<BentoCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Widget mainContent = widget.child;

    // Apply content de-emphasis in edit mode
    if (widget.isEditMode) {
      // Apply blur filter
      mainContent = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
        child: mainContent,
      );

      // Apply grayscale filter
      mainContent = ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.2126, 0.7152, 0.0722, 0, 0, // Red channel
          0.2126, 0.7152, 0.0722, 0, 0, // Green channel
          0.2126, 0.7152, 0.0722, 0, 0, // Blue channel
          0, 0, 0, 1, 0, // Alpha channel
        ]),
        child: mainContent,
      );
    }

    final isHovered = _isHovering;
    final isEditMode = widget.isEditMode;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.surface.withValues(alpha: 0.98),
              colorScheme.surfaceContainerHigh.withValues(alpha: 0.85),
            ],
          ),
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(
            color: isHovered ? colorScheme.primary : colorScheme.outlineVariant,
            width: (isHovered && isEditMode) ? 2.0 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: theme.brightness == Brightness.dark
                  ? Colors.black.withValues(alpha: 0.10)
                  : colorScheme.shadow.withValues(alpha: 0.05),
              blurRadius: 36,
              spreadRadius: 0,
              offset: const Offset(0, 16),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Main card layout
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.header != null)
                  Padding(
                    padding:
                        const EdgeInsets.only(left: 12, right: 12, top: 12),
                    child: widget.header!,
                  ),
                if (widget.header == null) const SizedBox(height: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(widget.borderRadius - 14),
                      child: mainContent,
                    ),
                  ),
                ),
              ],
            ),

            // Edit mode handles (Top-left: Drag indicator)
            if (widget.isEditMode && widget.showDefaultDragHandle)
              Positioned(
                top: 4,
                left: 4,
                child: Builder(
                  builder: (context) {
                    const handle = BentoDragIndicator();

                    if (widget.dragHandleBuilder != null) {
                      return widget.dragHandleBuilder!(context, handle);
                    }
                    return handle;
                  },
                ),
              ),

            // Edit mode handles (Top-right: Action buttons)
            if (widget.isEditMode && isHovered)
              Positioned(
                top: 16,
                right: 16,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Cycle size button
                    if (widget.onCycleSize != null)
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: colorScheme.surface.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: IconButton(
                          onPressed: widget.onCycleSize,
                          icon: Icon(
                            Icons.open_in_full,
                            size: 18,
                            color: colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                          padding: const EdgeInsets.all(10),
                          constraints: const BoxConstraints(),
                        ),
                      ),

                    // Delete button
                    if (widget.onDelete != null)
                      Container(
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer.withValues(
                            alpha: 0.2,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: IconButton(
                          onPressed: widget.onDelete,
                          icon: Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: colorScheme.error.withValues(alpha: 0.8),
                          ),
                          padding: const EdgeInsets.all(10),
                          constraints: const BoxConstraints(),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A standard drag indicator (grab handle) for Bento cards.
class BentoDragIndicator extends StatelessWidget {
  /// The size of the icon.
  final double iconSize;

  /// The padding around the icon.
  final EdgeInsetsGeometry padding;

  /// The border radius of the handle.
  final double borderRadius;

  /// Creates a [BentoDragIndicator].
  const BentoDragIndicator({
    super.key,
    this.iconSize = 20,
    this.padding = const EdgeInsets.all(10),
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colorScheme.surface.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Icon(
        Icons.drag_indicator,
        size: iconSize,
        color: colorScheme.primary.withValues(alpha: 0.8),
      ),
    );
  }
}
