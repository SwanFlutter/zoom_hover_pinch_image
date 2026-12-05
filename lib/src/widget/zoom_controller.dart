import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;

import '../utils/zoom_utils.dart';

/// A [TransformationController] that silently rejects matrices containing NaN
/// or infinite values and keeps the last valid transformation instead.
///
/// [InteractiveViewer] writes every gesture update through this setter. A
/// degenerate multi-touch input (for example two fingers collapsing to the
/// same point, which produces a zero scale followed by a division by zero)
/// can otherwise poison the transformation matrix and crash the boundary math
/// inside [InteractiveViewer.getNearestPointInside] with
/// `LateInitializationError: Local 'closestOverall' has not been initialized`.
class SafeTransformationController extends TransformationController {
  @override
  set value(Matrix4 newValue) {
    if (!ZoomUtils.isFiniteMatrix(newValue)) {
      return;
    }
    super.value = newValue;
  }
}

/// Controller class for managing zoom functionality across different widgets
class ZoomController extends TransformationController {
  /// Maximum allowed scale
  final double maxScale;

  /// Minimum allowed scale
  final double minScale;

  /// Duration for zoom animations
  final Duration animationDuration;

  /// Curve for zoom animations
  final Curve animationCurve;

  AnimationController? _animationController;
  Animation<Matrix4>? _animation;

  ZoomController({
    this.maxScale = 4.0,
    this.minScale = 1.0,
    this.animationDuration = const Duration(milliseconds: 300),
    this.animationCurve = Curves.easeInOut,
  });

  /// Initialize animation controller
  void initAnimationController(TickerProvider vsync) {
    _animationController =
        AnimationController(vsync: vsync, duration: animationDuration)
          ..addListener(() {
            if (_animation != null) {
              value = _animation!.value;
            }
          });
  }

  /// Dispose resources
  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
  }

  @override
  set value(Matrix4 newValue) {
    if (!ZoomUtils.isFiniteMatrix(newValue)) {
      return;
    }
    super.value = newValue;
  }

  /// Zoom to a specific point with scale
  void zoomToPoint(Offset focalPoint, double targetScale) {
    targetScale = targetScale.clamp(minScale, maxScale);

    final x = -focalPoint.dx * (targetScale - 1);
    final y = -focalPoint.dy * (targetScale - 1);

    final zoomed = Matrix4.identity()
      ..translateByVector3(Vector3(x, y, 0))
      ..scaleByDouble(targetScale, targetScale, 1.0, 1.0);

    animateTo(zoomed);
  }

  /// Reset zoom to identity matrix (no zoom)
  void resetZoom() {
    animateTo(Matrix4.identity());
  }

  /// Toggle between zoomed state and normal state
  void toggleZoom(Offset focalPoint, double zoomedScale) {
    final end = value.isIdentity()
        ? _createZoomMatrix(focalPoint, zoomedScale)
        : Matrix4.identity();

    animateTo(end);
  }

  /// Animate to a specific transformation matrix
  void animateTo(Matrix4 targetMatrix) {
    if (_animationController == null) {
      value = targetMatrix;
      return;
    }

    _animation = Matrix4Tween(begin: value, end: targetMatrix).animate(
      CurvedAnimation(parent: _animationController!, curve: animationCurve),
    );

    _animationController!.forward(from: 0);
  }

  /// Create a zoom matrix for a specific point and scale
  Matrix4 _createZoomMatrix(Offset focalPoint, double scale) {
    scale = scale.clamp(minScale, maxScale);
    final x = -focalPoint.dx * (scale - 1);
    final y = -focalPoint.dy * (scale - 1);

    return Matrix4.identity()
      ..translateByVector3(Vector3(x, y, 0))
      ..scaleByDouble(scale, scale, 1.0, 1.0);
  }

  /// Check if controller is at identity (no zoom)
  bool get isZoomed => !value.isIdentity();
}
