import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_dashboard_grid/flutter_dashboard_grid.dart';

void main() {
  group('GridItem', () {
    test('creates with required parameters', () {
      const item = GridItem(id: 'test', x: 0, y: 0, width: 4, height: 2);

      expect(item.id, 'test');
      expect(item.x, 0);
      expect(item.y, 0);
      expect(item.width, 4);
      expect(item.height, 2);
      expect(item.type, '');
    });

    test('copyWith creates modified copy', () {
      const item = GridItem(id: 'test', x: 0, y: 0, width: 4, height: 2);
      final moved = item.copyWith(x: 5, y: 3);

      expect(moved.x, 5);
      expect(moved.y, 3);
      expect(moved.id, 'test'); // Unchanged
      expect(moved.width, 4); // Unchanged
    });

    test('toJson and fromJson round-trip', () {
      const item = GridItem(
        id: 'test',
        type: 'calendar',
        x: 2,
        y: 3,
        width: 4,
        height: 2,
      );

      final json = item.toJson();
      final restored = GridItem.fromJson(json);

      expect(restored, item);
    });

    test('equality works correctly', () {
      const item1 = GridItem(id: 'test', x: 0, y: 0, width: 4, height: 2);
      const item2 = GridItem(id: 'test', x: 0, y: 0, width: 4, height: 2);
      const item3 = GridItem(id: 'other', x: 0, y: 0, width: 4, height: 2);

      expect(item1, item2);
      expect(item1, isNot(item3));
    });
  });

  group('BentoCollisionResolver.overlaps', () {
    test('detects overlapping items', () {
      const a = GridItem(id: 'a', x: 0, y: 0, width: 4, height: 2);
      const b = GridItem(id: 'b', x: 2, y: 1, width: 4, height: 2);

      expect(BentoCollisionResolver.overlaps(a, b), isTrue);
    });

    test('returns false for non-overlapping items', () {
      const a = GridItem(id: 'a', x: 0, y: 0, width: 4, height: 2);
      const b = GridItem(id: 'b', x: 4, y: 0, width: 4, height: 2);

      expect(BentoCollisionResolver.overlaps(a, b), isFalse);
    });

    test('returns false for adjacent items', () {
      const a = GridItem(id: 'a', x: 0, y: 0, width: 4, height: 2);
      const b = GridItem(id: 'b', x: 0, y: 2, width: 4, height: 2);

      expect(BentoCollisionResolver.overlaps(a, b), isFalse);
    });
  });

  group('BentoCollisionResolver.resolveCollisions', () {
    test('returns single item when layout is empty', () {
      const active = GridItem(id: 'a', x: 0, y: 0, width: 4, height: 2);

      final result = BentoCollisionResolver.resolveCollisions(
        active,
        [],
        columns: 12,
      );

      expect(result.length, 1);
      expect(result.first.id, 'a');
    });

    test(
        'resolves recursive collision by pushing items horizontally (Flow Rule)',
        () {
      const active = GridItem(id: 'a', x: 0, y: 0, width: 4, height: 2);
      const b = GridItem(id: 'b', x: 2, y: 0, width: 4, height: 2);
      const c = GridItem(id: 'c', x: 4, y: 0, width: 4, height: 2);

      final result = BentoCollisionResolver.resolveCollisions(
        active,
        [b, c],
        columns: 12,
      );

      final itemA = result.firstWhere((i) => i.id == 'a');
      final itemB = result.firstWhere((i) => i.id == 'b');
      final itemC = result.firstWhere((i) => i.id == 'c');

      // a stays at (0,0)
      expect(itemA.x, 0);
      expect(itemA.y, 0);

      // b was at (2,0), overlaps a (width 4). Pushed right to targetX = 0 + 4 = 4.
      expect(itemB.x, 4);
      expect(itemB.y, 0);

      // c was at (4,0), now overlaps b (at 4,0 width 4). Pushed right to targetX = 4 + 4 = 8.
      expect(itemC.x, 8);
      expect(itemC.y, 0);
    });

    test('pushes items to next row if horizontal space is exceeded', () {
      const active = GridItem(id: 'a', x: 4, y: 0, width: 6, height: 2);
      const b = GridItem(id: 'b', x: 8, y: 0, width: 6, height: 2);

      final result = BentoCollisionResolver.resolveCollisions(
        active,
        [b],
        columns: 12,
      );

      final itemB = result.firstWhere((i) => i.id == 'b');

      // b was at (8,0), overlaps a. TargetX = 4 + 6 = 10.
      // 10 + 6 = 16 > 12, so b must move to next row: x=0, y=0+2=2
      expect(itemB.x, 0);
      expect(itemB.y, 2);
    });

    test('resolves collisions correctly with non-standard column count', () {
      // With 6 columns, b (width 4) cannot fit next to a (width 4) at x=0
      // TargetX = 0 + 4 = 4. 4 + 4 = 8 > 6, so b must move to next row.
      const active = GridItem(id: 'a', x: 0, y: 0, width: 4, height: 2);
      const b = GridItem(id: 'b', x: 2, y: 0, width: 4, height: 2);

      final result = BentoCollisionResolver.resolveCollisions(
        active,
        [b],
        columns: 6,
      );

      final itemB = result.firstWhere((i) => i.id == 'b');

      expect(itemB.x, 0);
      expect(itemB.y, 2);
    });
  });

  group('BentoCollisionResolver.compactLayout', () {
    test('pulls items up towards y=0', () {
      const items = [
        GridItem(id: 'a', x: 0, y: 5, width: 4, height: 2),
        GridItem(id: 'b', x: 4, y: 3, width: 4, height: 2),
      ];

      final compacted = BentoCollisionResolver.compactLayout(items, null);

      // Both items should be pulled to y=0
      expect(compacted[0].y, 0);
      expect(compacted[1].y, 0);
    });

    test('respects locked item position', () {
      const locked = GridItem(id: 'locked', x: 0, y: 2, width: 4, height: 2);
      const other = GridItem(id: 'other', x: 0, y: 4, width: 4, height: 2);

      final compacted =
          BentoCollisionResolver.compactLayout([locked, other], locked);

      final lockedItem = compacted.firstWhere((i) => i.id == 'locked');
      expect(lockedItem.y, 2); // Stays in place
    });
  });

  group('BentoCollisionResolver.packItems', () {
    test('packs items without overlap', () {
      const items = [
        GridItem(id: 'a', x: 0, y: 0, width: 6, height: 2),
        GridItem(id: 'b', x: 0, y: 0, width: 6, height: 2),
        GridItem(id: 'c', x: 0, y: 0, width: 6, height: 2),
      ];

      final packed = BentoCollisionResolver.packItems(items, 12);

      // No overlaps
      for (int i = 0; i < packed.length; i++) {
        for (int j = i + 1; j < packed.length; j++) {
          expect(
              BentoCollisionResolver.overlaps(packed[i], packed[j]), isFalse);
        }
      }
    });

    test('places items side by side when possible', () {
      const items = [
        GridItem(id: 'a', x: 0, y: 0, width: 4, height: 2),
        GridItem(id: 'b', x: 0, y: 0, width: 4, height: 2),
      ];

      final packed = BentoCollisionResolver.packItems(items, 12);

      // Items should be on the same row
      expect(packed[0].y, 0);
      expect(packed[1].y, 0);
      // But different x positions
      expect(packed[0].x, isNot(packed[1].x));
    });
  });
}
