# flutter_dashboard_grid

A flexible, draggable, and resizable bento-style grid layout widget for Flutter dashboards.

## Features

- 📐 **12-Column Grid System**: Fixed grid system following the Bento design aesthetic
- 🎨 **Theme-Based Styling**: All styling uses Material Theme `colorScheme`
- 📏 **Constraint-Based Sizing**: Predefined sizes (Small: 4, Medium: 6, Wide: 8, Full: 12 columns)
- 🔄 **Cycle Resizing**: Click to cycle through predefined sizes
- ✏️ **Edit Mode**: Visual workspace transformation with shrink, framing, and grid overlay
- 🌫️ **Content De-emphasis**: Blur and grayscale effects in edit mode
- 🧲 **Smart Collision**: Automatic collision resolution with push/swap behavior
- ⬆️ **Gravity Compaction**: Widgets automatically pack upward to fill gaps
- 📱 **Mobile Adaptation**: Automatic layout adaptation for narrow screens

## Getting Started

Add this package to your `pubspec.yaml`:

```yaml
dependencies:
  flutter_dashboard_grid: ^0.1.0
```

## Usage

### Basic Grid Layout

```dart
import 'package:flutter_dashboard_grid/flutter_dashboard_grid.dart';

// Define your grid items with predefined Bento sizes
final items = [
  GridItem(id: '1', x: 0, y: 0, width: 4, height: 2), // Small
  GridItem(id: '2', x: 4, y: 0, width: 6, height: 2), // Medium
  GridItem(id: '3', x: 0, y: 2, width: 12, height: 4), // Full
];

// Use the BentoGrid widget
BentoGrid(
  items: items,
  spacing: 24.0,
  itemBuilder: (context, item) {
    return BentoCard(
      item: item,
      child: YourCustomWidget(item: item),
    );
  },
)
```

### Edit Mode with Workspace Effects

```dart
EditModeWorkspace(
  isEditMode: isEditMode,
  child: BentoGrid(
    items: items,
    itemBuilder: (context, item) {
      return BentoCard(
        item: item,
        isEditMode: isEditMode,
        onCycleSize: () {
          // Cycle to next size
          final updated = item.cycleSize();
          // Update your state with the new item
        },
        onDelete: () {
          // Remove item from list
        },
        child: YourCustomWidget(item: item),
      );
    },
  ),
)
```

### Bento Sizes

The package provides predefined sizes for the constraint-based "Bento" aesthetic:

- **Small**: 4 columns (1/3 width)
- **Medium**: 6 columns (1/2 width)
- **Wide**: 8 columns (2/3 width)
- **Full**: 12 columns (full width)

Use `GridItem.cycleSize()` to cycle through these sizes automatically.

## Design System

This package follows the Bento design methodology:

- **Workspace Background**: Uses `surfaceContainerLowest`
- **Widget Cards**: Uses `surfaceContainerHigh` with 32.0 border radius
- **Edit Mode Border**: Uses `primary.withOpacity(0.3)` for framing
- **Content De-emphasis**: Applies blur (sigma 2.0) and grayscale in edit mode
- **Grid Overlay**: Dot-matrix pattern with 40.0 spacing

## Algorithms

This package includes battle-tested algorithms for:

- **Collision Detection**: AABB (Axis-Aligned Bounding Box) overlap checks
- **Collision Resolution**: Recursive **Coordinate-Based Displacement** (Push Rule)
- **Layout Compaction**: Gravity-based upward packing (The "Bungee" Effect)
- **Bin Packing**: Efficient widget placement for reflow scenarios

## License

MIT License - See LICENSE file for details.
