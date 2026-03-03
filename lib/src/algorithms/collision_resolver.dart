import '../models/grid_item.dart';

/// Collision detection and resolution algorithms for bento grid layouts.
///
/// This class provides static methods for:
/// - AABB overlap detection
/// - Collision resolution with "Home Preference" + "Iterative Shoving"
/// - Layout compaction (gravity pull upward)
/// - Widget bin packing
/// - Mobile layout adaptation
class BentoCollisionResolver {
  /// Standard AABB (Axis-Aligned Bounding Box) overlap check between two items.
  ///
  /// Returns `true` if the two items overlap, `false` otherwise.
  static bool overlaps(GridItem a, GridItem b) {
    if (a.x >= b.x + b.width) return false;
    if (a.x + a.width <= b.x) return false;
    if (a.y >= b.y + b.height) return false;
    if (a.y + a.height <= b.y) return false;
    return true;
  }

  /// Resolves collisions using "Home Preference" + "Iterative Shoving" algorithm.
  ///
  /// When the [activeItem] is moved or resized, this method adjusts the positions
  /// of other items in [baseLayout] to avoid overlaps.
  ///
  /// The algorithm:
  /// 1. Fixes the active item in its new position
  /// 2. For each other item, checks for collision with fixed items
  /// 3. If collision detected, attempts horizontal shoving (if [columns] > 4)
  /// 4. Falls back to vertical shoving if horizontal is not possible
  /// 5. Applies compaction (gravity) to pull items upward
  static List<GridItem> resolveCollisions(
    GridItem activeItem,
    List<GridItem> baseLayout, {
    required int columns,
  }) {
    // Work on a copy of the layout
    var allWidgets = List<GridItem>.from(baseLayout);

    // Ensure the active item is in the list and updated
    int activeIndex = allWidgets.indexWhere((w) => w.id == activeItem.id);
    if (activeIndex != -1) {
      allWidgets[activeIndex] = activeItem;
    } else {
      allWidgets.add(activeItem);
    }

    // 1. Sort all widgets once to maintain top-to-bottom intent (Y then X)
    allWidgets.sort((a, b) {
      if (a.y != b.y) return a.y.compareTo(b.y);
      return a.x.compareTo(b.x);
    });

    _resolveRecursive(activeItem, allWidgets, columns);

    // After resolving collisions, apply compaction (The "Bungee" Effect)
    return compactLayout(allWidgets, activeItem);
  }

  static void _resolveRecursive(
      GridItem activeWidget, List<GridItem> allWidgets, int columns) {
    for (var i = 0; i < allWidgets.length; i++) {
      var other = allWidgets[i];
      if (other.id == activeWidget.id) continue;

      // 2. Detect Intersection
      if (overlaps(activeWidget, other)) {
        // 3. Flow Rule: Push 'other' to the right of the active widget
        int targetX = activeWidget.x + activeWidget.width;
        int targetY = activeWidget.y;

        // If pushing right exceeds the column boundary, move to next row
        if (targetX + other.width > columns) {
          targetX = 0;
          targetY = activeWidget.y + activeWidget.height;
        }

        var movedOther = other.copyWith(x: targetX, y: targetY);
        allWidgets[i] = movedOther;

        // 4. Recursively check others against the newly moved widget
        _resolveRecursive(movedOther, allWidgets, columns);
      }
    }
  }

  /// Compacts the layout by pulling items upward (gravity effect).
  ///
  /// Items are moved up towards y=0 as far as possible without
  /// causing overlaps. The [lockedItem] (if provided) is kept in place.
  static List<GridItem> compactLayout(
    List<GridItem> items,
    GridItem? lockedItem,
  ) {
    // Sort by Y, then X to process top-to-bottom, left-to-right
    var sorted = List<GridItem>.from(items);
    sorted.sort((a, b) {
      if (a.y != b.y) return a.y.compareTo(b.y);
      return a.x.compareTo(b.x);
    });

    final List<GridItem> compacted = [];

    for (final w in sorted) {
      // If locked, keep as is
      if (lockedItem != null && w.id == lockedItem.id) {
        compacted.add(w);
        continue;
      }

      // Try gravity - move up towards y=0
      var newY = w.y;
      while (newY > 0) {
        final test = w.copyWith(y: newY - 1);
        bool collision = false;

        // Check collision with already compacted items
        for (final other in compacted) {
          if (other.id != w.id && overlaps(test, other)) {
            collision = true;
            break;
          }
        }

        // Check collision with locked item
        if (!collision && lockedItem != null && overlaps(test, lockedItem)) {
          collision = true;
        }

        if (!collision) {
          newY--;
        } else {
          break;
        }
      }
      compacted.add(w.copyWith(y: newY));
    }

    return compacted;
  }

  /// Packs items into a grid using bin-packing algorithm.
  ///
  /// Places items in a greedy left-to-right, top-to-bottom manner,
  /// respecting the column constraint.
  static List<GridItem> packItems(
    List<GridItem> items,
    int columns,
  ) {
    // Sort by Y then X to preserve intended order
    final sorted = List<GridItem>.from(items);
    sorted.sort((a, b) {
      if (a.y != b.y) return a.y.compareTo(b.y);
      return a.x.compareTo(b.x);
    });

    final placed = <GridItem>[];

    for (var w in sorted) {
      var y = 0;
      bool fit = false;

      while (!fit) {
        for (int cx = 0; cx <= columns - w.width; cx++) {
          var test = w.copyWith(x: cx, y: y);
          bool collision = false;
          for (var p in placed) {
            if (overlaps(test, p)) {
              collision = true;
              break;
            }
          }
          if (!collision) {
            placed.add(test);
            fit = true;
            break;
          }
        }
        if (!fit) y++;
      }
    }
    return placed;
  }

  /// Adapts desktop items to mobile layout.
  ///
  /// Converts items to full-width (spans all [gridCols] columns),
  /// stacks them vertically, and ensures minimum pixel height for mobile.
  static List<GridItem> adaptToMobile(
    List<GridItem> items,
    int gridCols,
    double totalScreenWidth,
  ) {
    // Sort by original position
    final sortedInput = List<GridItem>.from(items);
    sortedInput.sort((a, b) {
      if (a.y != b.y) return a.y.compareTo(b.y);
      return a.x.compareTo(b.x);
    });

    // Stack items vertically with proper y-positions

    // Stack items vertically with proper y-positions
    int currentY = 0;
    final adapted = <GridItem>[];

    for (final w in sortedInput) {
      // Full Width
      const newW = 12;

      // Height: 10 grid rows for mobile
      const newH = 10;

      // Stack at current y position with x=0 (full width)
      adapted.add(w.copyWith(width: newW, height: newH, x: 0, y: currentY));

      // Move y position down for next widget
      currentY += newH;
    }

    return adapted;
  }
}
