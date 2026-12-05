import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zoom_hover_pinch_image/zoom_hover_pinch_image.dart';

void main() {
  group('ZoomManager Unit Tests', () {
    test('initial values are set correctly', () {
      final manager = ZoomManager(
        initialScale: 1.0,
        minScale: 1.0,
        maxScale: 4.0,
      );

      expect(manager.scale, 1.0);
      expect(manager.isZoomed, false);
      expect(manager.rotation, 0.0);
      expect(manager.focalPoint, Offset.zero);
    });

    test('setScale clamps value within minScale and maxScale', () {
      final manager = ZoomManager(minScale: 1.0, maxScale: 4.0);

      manager.setScale(5.0);
      expect(manager.scale, 4.0);
      expect(manager.isZoomed, true);

      manager.setScale(0.5);
      expect(manager.scale, 1.0);
      expect(manager.isZoomed, false);
    });

    test('zoomIn and zoomOut update state correctly', () {
      final manager = ZoomManager(defaultZoomScale: 2.5);

      manager.zoomIn();
      expect(manager.scale, 2.5);
      expect(manager.isZoomed, true);

      manager.zoomOut();
      expect(manager.scale, 1.0);
      expect(manager.isZoomed, false);
    });

    test('toggleZoom switches zoom state', () {
      final manager = ZoomManager();

      manager.toggleZoom(scale: 3.0);
      expect(manager.scale, 3.0);
      expect(manager.isZoomed, true);

      manager.toggleZoom();
      expect(manager.scale, 1.0);
      expect(manager.isZoomed, false);
    });
  });

  group('ZoomUtils Unit Tests', () {
    test('validateScale clamps correctly', () {
      expect(ZoomUtils.validateScale(0.05, min: 0.1, max: 5.0), 0.1);
      expect(ZoomUtils.validateScale(10.0, min: 0.1, max: 5.0), 5.0);
      expect(ZoomUtils.validateScale(2.5, min: 0.1, max: 5.0), 2.5);
    });

    test('validateAspectRatio handles null and invalid values', () {
      expect(ZoomUtils.validateAspectRatio(null), 1.0);
      expect(ZoomUtils.validateAspectRatio(1.77), 1.77);
    });

    test('calculateFitScale calculates aspect ratio fit', () {
      final scale = ZoomUtils.calculateFitScale(100, 200, 50, 50);
      expect(scale, 0.25);
    });
  });

  group('ZoomConfig Unit Tests', () {
    test('default values and copyWith', () {
      const config = ZoomConfig();
      expect(config.minScale, 0.5);
      expect(config.maxScale, 4.0);

      final updated = config.copyWith(maxScale: 6.0);
      expect(updated.maxScale, 6.0);
      expect(updated.minScale, 0.5);
    });
  });

  group('Zoom Widget Tests', () {
    testWidgets('Zoom widget renders child properly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Zoom(
              width: 200,
              height: 200,
              child: Text('Zoom Child'),
            ),
          ),
        ),
      );

      expect(find.text('Zoom Child'), findsOneWidget);
    });

    testWidgets('Zoom.pinch widget renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Zoom.pinch(
              width: 200,
              height: 200,
              child: const Text('Pinch Child'),
            ),
          ),
        ),
      );

      expect(find.text('Pinch Child'), findsOneWidget);
    });

    testWidgets('Zoom.hover widget renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Zoom.hover(
              width: 200,
              height: 200,
              child: const Text('Hover Child'),
            ),
          ),
        ),
      );

      expect(find.text('Hover Child'), findsOneWidget);
    });

    testWidgets('Zoom.hoverMouseRegion widget renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Zoom.hoverMouseRegion(
              width: 200,
              height: 200,
              child: const Text('Hover Mouse Region Child'),
            ),
          ),
        ),
      );

      expect(find.text('Hover Mouse Region Child'), findsOneWidget);
    });

    testWidgets('Zoom.zoomOnTap widget renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Zoom.zoomOnTap(
              width: 200,
              height: 200,
              child: const Text('Tap Child'),
            ),
          ),
        ),
      );

      expect(find.text('Tap Child'), findsOneWidget);
    });

    testWidgets('EnhancedZoom widget renders correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EnhancedZoom(
              child: Text('Enhanced Child'),
            ),
          ),
        ),
      );

      expect(find.text('Enhanced Child'), findsOneWidget);
    });
  });

  group('SafeTransformationController Tests', () {
    test('accepts finite matrices', () {
      final controller = SafeTransformationController();
      final good = Matrix4.identity()..scaleByDouble(2.0, 2.0, 1.0, 1.0);

      controller.value = good;

      expect(controller.value, same(good));
    });

    test('rejects NaN matrices and keeps last valid value', () {
      final controller = SafeTransformationController();
      final good = Matrix4.identity()..scaleByDouble(2.0, 2.0, 1.0, 1.0);
      controller.value = good;

      final poisoned = Matrix4.identity()
        ..scaleByDouble(double.nan, 1.0, 1.0, 1.0);
      controller.value = poisoned;

      expect(controller.value, same(good));
    });

    test('rejects infinite matrices and keeps last valid value', () {
      final controller = SafeTransformationController();
      final good = Matrix4.identity()..scaleByDouble(1.5, 1.5, 1.0, 1.0);
      controller.value = good;

      final poisoned = Matrix4.identity()
        ..scaleByDouble(double.infinity, 1.0, 1.0, 1.0);
      controller.value = poisoned;

      expect(controller.value, same(good));
    });
  });

  group('TouchHoverRegion Widget Tests', () {
    testWidgets('renders child and restores scale after drag', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: TouchHoverRegion(
                width: 200,
                height: 200,
                zoomedScale: 2.0,
                child: Text('Touch Child'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Touch Child'), findsOneWidget);

      Matrix4 currentTransform() {
        final transform = tester.widget<Transform>(
          find
              .descendant(
                of: find.byType(TouchHoverRegion),
                matching: find.byType(Transform),
              )
              .last,
        );
        return transform.transform;
      }

      // No drag yet: scale is 1.0.
      expect(currentTransform().getMaxScaleOnAxis(), closeTo(1.0, 0.001));

      // Press and drag with a finger.
      final gesture = await tester.startGesture(
        const Offset(400, 300),
        kind: PointerDeviceKind.touch,
      );
      await tester.pumpAndSettle();
      expect(currentTransform().getMaxScaleOnAxis(), closeTo(2.0, 0.001));

      await gesture.moveBy(const Offset(40, 20));
      await tester.pump();
      expect(currentTransform().getMaxScaleOnAxis(), closeTo(2.0, 0.001));

      // Lift the finger: back to initial scale.
      await gesture.up();
      await tester.pumpAndSettle();
      expect(currentTransform().getMaxScaleOnAxis(), closeTo(1.0, 0.001));
    });
  });
}
