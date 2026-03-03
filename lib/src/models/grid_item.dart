/// Predefined sizes for Bento-style grid items following the constraint-based system.
///
/// These sizes ensure a consistent "Bento" aesthetic by restricting items
/// to specific column spans in a 12-column grid.
enum BentoSize {
  /// Small: 4 columns (1/3 width)
  small(4),

  /// Medium: 6 columns (1/2 width)
  medium(6),

  /// Wide: 8 columns (2/3 width)
  wide(8),

  /// Full: 12 columns (full width)
  full(12);

  const BentoSize(this.columns);

  /// Number of columns this size occupies
  final int columns;

  /// Gets the next size in the cycle: Small → Medium → Wide → Full → Small
  BentoSize get next {
    switch (this) {
      case BentoSize.small:
        return BentoSize.medium;
      case BentoSize.medium:
        return BentoSize.wide;
      case BentoSize.wide:
        return BentoSize.full;
      case BentoSize.full:
        return BentoSize.small;
    }
  }

  /// Creates a BentoSize from a column count
  static BentoSize fromColumns(int columns) {
    switch (columns) {
      case 4:
        return BentoSize.small;
      case 6:
        return BentoSize.medium;
      case 8:
        return BentoSize.wide;
      case 12:
        return BentoSize.full;
      default:
        // Default to closest valid size
        if (columns <= 4) return BentoSize.small;
        if (columns <= 6) return BentoSize.medium;
        if (columns <= 8) return BentoSize.wide;
        return BentoSize.full;
    }
  }
}

/// A model representing a grid item's position and dimensions.
///
/// This is the core data model for the bento grid system.
/// Each item has a unique [id] and occupies a rectangular region
/// defined by [x], [y] (top-left corner) and [width], [height] (dimensions).
class GridItem {
  /// Unique identifier for this grid item.
  final String id;

  /// The type of widget this item represents (e.g., 'calendar', 'tasks').
  final String type;

  /// X-coordinate (column) of the item's top-left corner.
  final int x;

  /// Y-coordinate (row) of the item's top-left corner.
  final int y;

  /// Width of the item in grid columns.
  final int width;

  /// Height of the item in grid rows.
  final int height;

  /// Creates a new [GridItem] with the specified parameters.
  const GridItem({
    required this.id,
    this.type = '',
    required this.x,
    required this.y,
    required this.width,
    required this.height,
  });

  /// Gets the current [BentoSize] based on [width].
  BentoSize get size => BentoSize.fromColumns(width);

  /// Creates a new [GridItem] with the width cycled to the next BentoSize.
  ///
  /// Cycles through: Small (4) → Medium (6) → Wide (8) → Full (12) → Small
  /// If the new size would exceed the 12-column boundary, the x coordinate
  /// is adjusted to keep it within the frame.
  GridItem cycleSize() {
    final nextSize = size.next;
    final nextWidth = nextSize.columns;

    // Constraint Enforcement: keep within 12 columns
    int nextX = x;
    if (nextX + nextWidth > 12) {
      nextX = 12 - nextWidth;
    }

    return copyWith(width: nextWidth, x: nextX);
  }

  /// Creates a copy of this item with the specified fields replaced.
  GridItem copyWith({
    String? id,
    String? type,
    int? x,
    int? y,
    int? width,
    int? height,
  }) {
    return GridItem(
      id: id ?? this.id,
      type: type ?? this.type,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }

  /// Converts this item to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'x': x,
      'y': y,
      'width': width,
      'height': height,
    };
  }

  /// Creates a [GridItem] from a JSON-compatible map.
  factory GridItem.fromJson(Map<String, dynamic> json) {
    return GridItem(
      id: json['id'] as String,
      type: json['type'] as String? ?? '',
      x: json['x'] as int,
      y: json['y'] as int,
      width: (json['width'] ?? json['width']) as int,
      height: json['height'] as int,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is GridItem &&
        other.id == id &&
        other.type == type &&
        other.x == x &&
        other.y == y &&
        other.width == width &&
        other.height == height;
  }

  @override
  int get hashCode => Object.hash(id, type, x, y, width, height);

  @override
  String toString() {
    return 'GridItem(id: $id, type: $type, x: $x, y: $y, width: $width, height: $height)';
  }
}
