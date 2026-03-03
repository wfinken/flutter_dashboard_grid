import 'package:flutter/material.dart';
import '../models/grid_item.dart';

/// Main grid widget supporting the Bento-style design system.
///
/// This widget provides:
/// - Fixed 12-column grid system
/// - Drag-and-drop repositioning (when implemented)
/// - Theme-based styling from `colorScheme`
/// - Spacing configuration
///
/// Example:
/// ```dart
/// BentoGrid(
///   items: myGridItems,
///   spacing: 24.0,
///   itemBuilder: (context, item) {
///     return MyCustomWidget(item: item);
///   },
/// )
/// ```
class BentoGrid extends StatelessWidget {
  /// The list of grid items to display.
  final List<GridItem> items;

  /// Number of columns in the grid (fixed at 12 for Bento system).
  final int columns;

  /// Spacing between grid items in logical pixels.
  final double spacing;

  /// Builder function to create widgets for each grid item.
  final Widget Function(BuildContext context, GridItem item) itemBuilder;

  /// Callback when an item is moved (drag-and-drop).
  final void Function(String id, int x, int y)? onItemMoved;

  /// Callback when an item is resized.
  final void Function(String id, int width, int height)?
      onItemResized;

  /// Creates a [BentoGrid] with the specified parameters.
  const BentoGrid({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.columns = 12,
    this.spacing = 24.0,
    this.onItemMoved,
    this.onItemResized,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      color: colorScheme.surfaceContainerLowest,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Calculate cell width
          final totalSpacing = spacing * (columns - 1);
          final availableWidth = constraints.maxWidth - totalSpacing;
          final cellWidth = availableWidth / columns;

          // Assume a fixed row height for now (can be customized)
          const cellHeight = 80.0;

          return Stack(
            children: items.map((item) {
              // Calculate position and size
              final left = item.x * (cellWidth + spacing);
              final top = item.y * (cellHeight + spacing);
              final width = item.width * cellWidth + (item.width - 1) * spacing;
              final height =
                  item.height * cellHeight + (item.height - 1) * spacing;

              return AnimatedPositioned(
                key: ValueKey(item.id),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                left: left,
                top: top,
                width: width,
                height: height,
                child: itemBuilder(context, item),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
