## 2.1.0

* Added `Zoom.touchHover()` and `TouchHoverRegion`: touch-based focal zoom for mobile devices. While the user presses and drags a finger over the widget, the zoom follows the finger position; lifting the finger animates back to the initial state. The touch equivalent of `Zoom.hoverMouseRegion`, which relies on `MouseRegion` and never fires on Android/iOS.
* Fixed `Zoom.pinch` staying zoomed after the gesture ended: pinch is now transient and animates back to the initial state when the fingers are lifted, staying in sync with an attached `ZoomManager`.
* Fixed crash `LateInitializationError: Local 'closestOverall' has not been initialized` triggered by degenerate multi-touch input (e.g. two fingers collapsing to the same point, producing a zero scale) poisoning the transformation matrix with NaN/Infinity and crashing `InteractiveViewer`'s boundary math in the Flutter SDK:
  * Added `SafeTransformationController`, a `TransformationController` that rejects non-finite matrices; now used by `Zoom`, `Zoom.pinch`, `EnhancedZoom`, and `ZoomController`.
  * Added `ZoomUtils.isFiniteMatrix`.
  * Guarded `EnhancedZoom` gesture handling against zero and non-finite `details.scale`.
* Updated example app: showcases every widget and method with 10 remote test images, a `ZoomManager` control panel covering all its methods, a `ZoomController` demo, and a `Zoom.touchHover` demo.

## 2.0.0

* **Major Release 2.0.0**
* Upgraded SDK requirements to Dart 3.14` and Flutter `>=3.50.0`.
* Completely cleaned up redundant and deprecated dependencies (`material_ui` removed).
* Standardized all UI components around native Flutter `package:flutter/material.dart`.
* Fixed `Zoom.hover` parameter mapping bug where `initialScale` and `zoomedScale` were ignored.
* Fixed `Zoom.hoverMouseRegion` parameter forwarding (`hoverWidth`, `hoverHeight`, `zoomController`).
* Integrated `ZoomManager` listener synchronization across `Zoom`, `Pinch`, `Hover`, `HoverMouseRegion`, and `ZoomOnTap`.
* Added comprehensive unit and widget test suite (`test/zoom_hover_pinch_image_test.dart`).
* Updated example app (`example/lib/main.dart`) to showcase all zoom variants.

## 1.1.0

* Fix Pub Point.

## 1.0.5

* Update SDK
* Update package
* Fix Pub Point.

## 1.0.4

* Update package.

## 1.0.3

* Fix Pub Point.

## 1.0.2

* Fix Pub Point.

## 1.0.0

* Initial release.
