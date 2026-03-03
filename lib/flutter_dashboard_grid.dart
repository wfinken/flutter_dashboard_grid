/// A flexible, draggable, and resizable bento-style grid layout widget for Flutter dashboards.
///
/// This package provides:
/// - [GridItem] - A model representing grid item position and size
/// - [BentoSize] - Predefined sizes for constraint-based Bento layout
/// - [BentoCollisionResolver] - Algorithms for collision detection and resolution
/// - [BentoGrid] - Main grid widget for rendering grid layouts
/// - [BentoCard] - Card wrapper with edit mode support
/// - [EditModeWorkspace] - Workspace wrapper for edit mode visual effects
/// - [GridOverlayPainter] - Custom painter for grid overlay
library flutter_dashboard_grid;

export 'src/models/grid_item.dart';
export 'src/algorithms/collision_resolver.dart';
export 'src/widgets/bento_grid.dart';
export 'src/widgets/bento_card.dart';
export 'src/widgets/edit_mode_workspace.dart';
export 'src/painters/grid_overlay_painter.dart';
