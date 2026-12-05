# Zoom Hover Pinch Image

[![pub package including pre-releases](https://img.shields.io/pub/v/zoom_hover_pinch_image?include_prereleases&color=%23A0147B)](https://pub.dev/packages/zoom_hover_pinch_image)
[![Pub Points](https://img.shields.io/pub/points/zoom_hover_pinch_image)](https://pub.dev/packages/zoom_hover_pinch_image/score)
[![Pub Likes](https://img.shields.io/pub/likes/zoom_hover_pinch_image)](https://pub.dev/packages/zoom_hover_pinch_image/score)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://github.com/SwanFlutter/zoom_hover_pinch_image/blob/main/LICENSE)
[![Flutter](https://img.shields.io/badge/Flutter-3.50%2B-02569B.svg?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14%2B-0175C2.svg?logo=dart)](https://dart.dev)
[![GitHub issues](https://img.shields.io/github/issues/SwanFlutter/zoom_hover_pinch_image)](https://github.com/SwanFlutter/zoom_hover_pinch_image/issues)
[![GitHub forks](https://img.shields.io/github/forks/SwanFlutter/zoom_hover_pinch_image)](https://github.com/SwanFlutter/zoom_hover_pinch_image/network/members)
[![GitHub stars](https://img.shields.io/github/stars/SwanFlutter/zoom_hover_pinch_image)](https://github.com/SwanFlutter/zoom_hover_pinch_image/stargazers)
[![Flutter website](https://img.shields.io/badge/flutter-website-deepskyblue.svg)](https://docs.flutter.dev/)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20macOS%20%7C%20Windows%20%7C%20Linux-blue.svg)](https://pub.dev/packages/zoom_hover_pinch_image)

A feature-rich, high-performance Flutter package providing interactive **pinch-to-zoom**, **mouse hover zoom**, **touch drag zoom**, **tap-to-zoom**, **programmatic state control**, accessibility features, and custom clipping for images and arbitrary widgets.

---

## Table of Contents
- [Features](#features)
- [Installation](#installation)
- [1. Main Zoom Widget](#1-main-zoom-widget)
- [2. Pinch Gesture Zoom (`Zoom.pinch`)](#2-pinch-gesture-zoom-zoompinch)
- [3. Mouse Hover Zoom (`Zoom.hover`)](#3-mouse-hover-zoom-zoomhover)
- [4. Hover Mouse Region (`Zoom.hoverMouseRegion`)](#4-hover-mouse-region-zoomhovermouseregion)
- [5. Touch Focal Zoom (`Zoom.touchHover`)](#5-touch-focal-zoom-zoomtouchhover)
- [6. Tap to Zoom (`Zoom.zoomOnTap`)](#6-tap-to-zoom-zoomzoomontap)
- [7. Advanced Programmatic Control (`ZoomManager`)](#7-advanced-programmatic-control-zoommanager)
- [8. Custom Animation Controller (`ZoomController`)](#8-custom-animation-controller-zoomcontroller)
- [9. Enhanced Zoom Widget (`EnhancedZoom` & `ZoomConfig`)](#9-enhanced-zoom-widget-enhancedzoom--zoomconfig)
- [10. Accessibility Helpers (`AccessibilityHelper` & `AccessibleZoom`)](#10-accessibility-helpers-accessibilityhelper--accessiblezoom)
- [11. Utility Functions (`ZoomUtils`)](#11-utility-functions-zoomutils)
- [12. Error Handling & Boundaries (`ZoomErrorHandler` & `ZoomErrorBoundary`)](#12-error-handling--boundaries-zoomerrorhandler--zoomerrorboundary)
- [13. Performance Monitoring (`PerformanceMonitor`)](#13-performance-monitoring-performancemonitor)
- [License](#license)

---

## Features

- 🤏 **Pinch-to-Zoom**: Multi-touch pinch gestures with minimum and maximum scaling bounds.
- 🖱️ **Hover Zoom**: Smooth mouse hover zoom animations ideal for Web, Windows, macOS, and Linux.
- 🎯 **Focal Tracking**: Dynamic cursor position tracking during mouse hover interactions.
- 📱 **Touch Focal Zoom**: Drag a finger over the widget to zoom toward it — the touch equivalent of hover for Android and iOS.
- 👆 **Tap Gestures**: Single-tap and double-tap zoom triggers.
- 🔄 **ZoomManager**: Synchronize scale, rotation, and focal points across multiple widgets.
- ♿ **Accessibility**: Built-in screen reader semantics, high contrast modes, and keyboard shortcuts.
- ⚡ **Performance Optimized**: Frame rate tracking and matrix transformation performance monitoring.

---

## Installation

Add `zoom_hover_pinch_image` to your `pubspec.yaml`:

```yaml
dependencies:
  zoom_hover_pinch_image: ^2.0.0
```

Then run:

```bash
flutter pub get
```

Import the package in your Dart code:

```dart
import 'package:material_ui/material_ui.dart';
import 'package:zoom_hover_pinch_image/zoom_hover_pinch_image.dart';
```

---

## 1. Main Zoom Widget

The default `Zoom` widget provides standard interactive viewing with optional clipping and size constraints.

```dart
import 'package:material_ui/material_ui.dart';
import 'package:zoom_hover_pinch_image/zoom_hover_pinch_image.dart';

Widget buildZoomWidget() {
  return Zoom(
    width: 300.0,
    height: 300.0,
    minScale: 1.0,
    maxScale: 4.0,
    aspectRatio: 1.0,
    clipBehavior: true,
    borderRadius: BorderRadius.circular(16.0),
    child: Image.network('https://picsum.photos/seed/picsum/300/300'),
  );
}
```

---

## 2. Pinch Gesture Zoom (`Zoom.pinch`)

Applies pinch-to-zoom gestures specifically tuned for touch devices.

```dart
Widget buildPinchZoom() {
  return Zoom.pinch(
    width: 300.0,
    height: 300.0,
    minScale: 1.0,
    maxScale: 4.0,
    aspectRatio: 1.0,
    clipBehavior: true,
    borderRadius: BorderRadius.circular(12.0),
    child: Image.asset('assets/sample.jpg'),
  );
}
```

---

## 3. Mouse Hover Zoom (`Zoom.hover`)

Triggers a smooth zoom animation when hovering over the widget with a mouse cursor.

```dart
Widget buildHoverZoom() {
  return Zoom.hover(
    width: 300.0,
    height: 300.0,
    initialScale: 1.0,
    zoomedScale: 1.5,
    animationDuration: const Duration(milliseconds: 250),
    animationCurve: Curves.easeOutCubic,
    borderRadius: BorderRadius.circular(16.0),
    child: Image.network('https://picsum.photos/300'),
  );
}
```

---

## 4. Hover Mouse Region (`Zoom.hoverMouseRegion`)

Follows the mouse cursor position dynamically to focus the zoom effect on the cursor's location.

```dart
Widget buildHoverMouseRegion() {
  return Zoom.hoverMouseRegion(
    width: 300.0,
    height: 300.0,
    hoverWidth: 350.0,
    hoverHeight: 350.0,
    initialScale: 1.0,
    zoomedScale: 2.0,
    maxScale: 5.0,
    animationDuration: const Duration(milliseconds: 300),
    animationCurve: Curves.easeOutCubic,
    child: Image.network('https://picsum.photos/300'),
  );
}
```

---

## 5. Touch Focal Zoom (`Zoom.touchHover`)

The touch equivalent of `Zoom.hoverMouseRegion` for mobile devices: while the user presses and drags a finger over the widget, the zoom focuses on the finger position; lifting the finger animates back to the initial state. Works on Android and iOS, where `MouseRegion` never fires for touch input.

```dart
Widget buildTouchHover() {
  return Zoom.touchHover(
    width: 300.0,
    height: 300.0,
    initialScale: 1.0,
    zoomedScale: 2.0,
    maxScale: 5.0,
    animationDuration: const Duration(milliseconds: 300),
    animationCurve: Curves.easeOutCubic,
    child: Image.network('https://picsum.photos/300'),
  );
}
```

---

## 6. Tap to Zoom (`Zoom.zoomOnTap`)

Zooms in or out on single-tap or double-tap gestures.

```dart
Widget buildTapZoom() {
  return Zoom.zoomOnTap(
    width: 300.0,
    height: 300.0,
    zoomedScale: 2.5,
    aspectRatio: 1.0,
    clipBehavior: true,
    oneTapZoom: false,
    doubleTapZoom: true,
    child: Image.network('https://picsum.photos/300'),
  );
}
```

---

## 7. Advanced Programmatic Control (`ZoomManager`)

`ZoomManager` allows you to manage zoom scale, rotation, focal points, and matrix transformations programmatically.

```dart
class ZoomManagerExample extends StatefulWidget {
  const ZoomManagerExample({super.key});

  @override
  State<ZoomManagerExample> createState() => _ZoomManagerExampleState();
}

class _ZoomManagerExampleState extends State<ZoomManagerExample> {
  late final ZoomManager zoomManager;

  @override
  void initState() {
    super.initState();
    zoomManager = ZoomManager(
      initialScale: 1.0,
      minScale: 1.0,
      maxScale: 5.0,
      defaultZoomScale: 2.5,
    );
  }

  @override
  void dispose() {
    zoomManager.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Zoom(
          zoomManager: zoomManager,
          width: 300,
          height: 300,
          child: Image.network('https://picsum.photos/300'),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            ElevatedButton(
              onPressed: () => zoomManager.zoomIn(scale: 2.0),
              child: const Text('Zoom In (2.0x)'),
            ),
            ElevatedButton(
              onPressed: () => zoomManager.zoomOut(),
              child: const Text('Zoom Out'),
            ),
            ElevatedButton(
              onPressed: () => zoomManager.toggleZoom(),
              child: const Text('Toggle Zoom'),
            ),
            ElevatedButton(
              onPressed: () => zoomManager.setRotation(0.5),
              child: const Text('Rotate'),
            ),
            ElevatedButton(
              onPressed: () => zoomManager.reset(),
              child: const Text('Reset All'),
            ),
          ],
        ),
      ],
    );
  }
}
```

---

## 8. Custom Animation Controller (`ZoomController`)

`ZoomController` extends `TransformationController` for matrix-level animation control.

```dart
class ZoomControllerExample extends StatefulWidget {
  const ZoomControllerExample({super.key});

  @override
  State<ZoomControllerExample> createState() => _ZoomControllerExampleState();
}

class _ZoomControllerExampleState extends State<ZoomControllerExample>
    with SingleTickerProviderStateMixin {
  late final ZoomController controller;

  @override
  void initState() {
    super.initState();
    controller = ZoomController(
      minScale: 1.0,
      maxScale: 4.0,
      animationDuration: const Duration(milliseconds: 300),
      animationCurve: Curves.easeInOut,
    );
    controller.initAnimationController(this);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        InteractiveViewer(
          transformationController: controller,
          child: Image.network('https://picsum.photos/300'),
        ),
        ElevatedButton(
          onPressed: () => controller.zoomToPoint(const Offset(50, 50), 3.0),
          child: const Text('Zoom to Point'),
        ),
        ElevatedButton(
          onPressed: () => controller.resetZoom(),
          child: const Text('Reset Zoom'),
        ),
      ],
    );
  }
}
```

---

## 9. Enhanced Zoom Widget (`EnhancedZoom` & `ZoomConfig`)

`EnhancedZoom` provides preset configurations for images, documents, and maps.

```dart
Widget buildEnhancedZoom() {
  return EnhancedZoom(
    config: ZoomConfig.forImages.copyWith(
      showZoomIndicators: true,
      enableHapticFeedback: true,
      indicatorColor: Colors.deepPurple,
    ),
    borderRadius: BorderRadius.circular(16.0),
    onZoomChanged: (scale) {
      print('Current Zoom Scale: $scale');
    },
    onPanChanged: (offset) {
      print('Current Pan Offset: $offset');
    },
    child: Image.network('https://picsum.photos/400'),
  );
}

// Map Configuration Example
Widget buildMapZoom() {
  return EnhancedZoom(
    config: ZoomConfig.forMaps,
    child: Image.network('https://picsum.photos/600/400'),
  );
}

// Document Configuration Example
Widget buildDocumentZoom() {
  return EnhancedZoom(
    config: ZoomConfig.forDocuments,
    child: Image.network('https://picsum.photos/400/600'),
  );
}
```

---

## 10. Accessibility Helpers (`AccessibilityHelper` & `AccessibleZoom`)

Provides accessible zoom controls, keyboard shortcuts, and screen reader announcements.

```dart
Widget buildAccessibleZoom(BuildContext context) {
  return AccessibleZoom(
    currentScale: 1.0,
    minScale: 1.0,
    maxScale: 4.0,
    showControls: true,
    enableKeyboardShortcuts: true,
    contentType: 'Product Image',
    onScaleChanged: (newScale) {
      print('New Scale: $newScale');
    },
    onReset: () {
      print('Zoom Reset');
    },
    child: Image.network('https://picsum.photos/300'),
  );
}
```

---

## 11. Utility Functions (`ZoomUtils`)

`ZoomUtils` provides helper methods for scale validation, dimension checking, and fitting logic.

```dart
void testUtils() {
  // Clamp scale within bounds
  double validScale = ZoomUtils.validateScale(5.5, min: 1.0, max: 4.0); // Returns 4.0

  // Validate aspect ratio
  double aspect = ZoomUtils.validateAspectRatio(1.77); // Returns 1.77

  // Calculate fit scale for bounding box
  double fitScale = ZoomUtils.calculateFitScale(800, 600, 400, 300); // Returns 0.5

  // Linear interpolation & easing
  double lerped = ZoomUtils.lerp(1.0, 4.0, 0.5); // Returns 2.5
  double eased = ZoomUtils.easeInOut(0.5);
}
```

---

## 12. Error Handling & Boundaries (`ZoomErrorHandler` & `ZoomErrorBoundary`)

Safely handle unexpected transformation errors or invalid dimensions using `ZoomErrorBoundary`.

```dart
Widget buildSafeZoom() {
  return ZoomErrorBoundary(
    onError: (error) {
      print('Zoom error occurred: ${error.message}');
    },
    errorBuilder: (error) {
      return Container(
        color: Colors.red.shade100,
        child: Center(child: Text('Error: ${error.message}')),
      );
    },
    child: Zoom(
      child: Image.network('https://picsum.photos/300'),
    ),
  );
}
```

---

## 13. Performance Monitoring (`PerformanceMonitor`)

Track frame rate and execution latency during zoom operations.

```dart
void logPerformance() {
  // Start timing an operation
  PerformanceMonitor.startTiming('image_zoom_animation');

  // Perform operation...

  // End timing and log microseconds
  PerformanceMonitor.endTiming('image_zoom_animation');

  // Print statistics summary
  PerformanceMonitor.logSummary();

  // Check current FPS
  double fps = FrameRateMonitor.getCurrentFPS();
  bool isSmooth = FrameRateMonitor.isPerformanceGood();
}
```

---

## License

Distributed under the MIT License. See [LICENSE](LICENSE) for details.
