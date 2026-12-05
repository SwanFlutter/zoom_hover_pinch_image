import 'package:material_ui/material_ui.dart';
import 'package:zoom_hover_pinch_image/src/widget/hover.dart';
import 'package:zoom_hover_pinch_image/src/widget/hover_mouse_region.dart';
import 'package:zoom_hover_pinch_image/src/widget/pinch.dart';
import 'package:zoom_hover_pinch_image/src/widget/touch_hover_region.dart';
import 'package:zoom_hover_pinch_image/src/widget/zoom_controller.dart';
import 'package:zoom_hover_pinch_image/src/widget/zoom_manager.dart';
import 'package:zoom_hover_pinch_image/src/widget/zoom_on_tap.dart';

// Exports
export 'package:zoom_hover_pinch_image/src/config/zoom_config.dart';
export 'package:zoom_hover_pinch_image/src/utils/accessibility_helper.dart';
export 'package:zoom_hover_pinch_image/src/utils/error_handler.dart';
export 'package:zoom_hover_pinch_image/src/utils/performance_monitor.dart';
export 'package:zoom_hover_pinch_image/src/utils/zoom_utils.dart';
export 'package:zoom_hover_pinch_image/src/widget/enhanced_zoom.dart';
export 'package:zoom_hover_pinch_image/src/widget/hover.dart';
export 'package:zoom_hover_pinch_image/src/widget/hover_mouse_region.dart';
export 'package:zoom_hover_pinch_image/src/widget/pinch.dart';
export 'package:zoom_hover_pinch_image/src/widget/touch_hover_region.dart';
export 'package:zoom_hover_pinch_image/src/widget/zoom_controller.dart';
export 'package:zoom_hover_pinch_image/src/widget/zoom_manager.dart';
export 'package:zoom_hover_pinch_image/src/widget/zoom_on_tap.dart';

/// [Zoom] Zoom functionality: Enables interactive zoom, pinch, hover, and tap gestures on child widgets.
/// Border radius customization: Allows you to specify the border radius for clipping the child widget.
/// Aspect ratio customization: Specifies the aspect ratio of the widget.
/// Min and max scale limits: Sets the minimum and maximum allowed zoom levels for the child widget.
/// Clip behavior: Determines whether clipping behavior should be applied to the child widget.
/// By customizing these properties, you can control the zoom level, aspect ratio, clipping behavior,
/// and scale limits, tailoring the interaction experience to your specific requirements.
///
/// Example:
/// ```dart
/// final zoomManager = ZoomManager();
///
/// Zoom(
///   zoomManager: zoomManager,
///   minScale: 1.0,
///   maxScale: 4.0,
///   aspectRatio: 1.0,
///   width: 300.0,
///   height: 300.0,
///   borderRadius: BorderRadius.circular(16.0),
///   child: Image.asset('assets/image.jpg'),
/// );
/// ```
class Zoom extends StatefulWidget {
  /// [child] (required Widget):
  /// Core child widget that will be displayed and interacted with within the Zoom.
  final Widget child;

  /// [borderRadius] (optional BorderRadiusGeometry, defaults to BorderRadius.zero):
  /// Specifies the border radius for clipping the child widget.
  final BorderRadiusGeometry borderRadius;

  /// [aspectRatio] (optional double, defaults to 1.0):
  /// Specifies the aspect ratio of the Zoom widget bounding box.
  final double aspectRatio;

  /// [minScale] (optional double, defaults to 1.0):
  /// Sets the minimum allowed zoom level for the child widget.
  final double minScale;

  /// [maxScale] (optional double, defaults to 4.0):
  /// Sets the maximum allowed zoom level for the child widget.
  final double maxScale;

  /// [clipBehavior] (optional bool, defaults to true):
  /// Determines whether clipping behavior should be applied to the child widget.
  final bool clipBehavior;

  /// [width] (optional double, defaults to 250.0):
  /// Specifies the width of the Zoom widget in logical pixels.
  final double? width;

  /// [height] (optional double, defaults to 250.0):
  /// Defines the height of the Zoom widget in logical pixels.
  final double? height;

  /// [zoomManager] (optional ZoomManager):
  /// The ZoomManager instance used to manage and synchronize zoom behavior.
  ///
  /// Example:
  /// ```dart
  /// final zoomManager = ZoomManager();
  /// Zoom(
  ///   zoomManager: zoomManager,
  ///   child: Image.asset('assets/image.jpg'),
  /// );
  /// ```
  final ZoomManager? zoomManager;

  const Zoom({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.aspectRatio = 1.0,
    this.minScale = 1.0,
    this.maxScale = 4.0,
    this.clipBehavior = true,
    this.width = 250.0,
    this.height = 250.0,
    this.zoomManager,
  });

  /// [zoomOnTap] Static helper for tap-to-zoom interaction.
  /// Enables zooming in on the child widget when tapped or double tapped.
  ///
  /// Example:
  /// ```dart
  /// Zoom.zoomOnTap(
  ///   zoomedScale: 2.5,
  ///   aspectRatio: 1.0,
  ///   clipBehavior: true,
  ///   oneTapZoom: false,
  ///   doubleTapZoom: true,
  ///   width: 250.0,
  ///   height: 250.0,
  ///   zoomManager: zoomManager,
  ///   child: Image.asset('assets/image.jpg'),
  /// );
  /// ```
  static Widget zoomOnTap({
    /// [child] (required Widget):
    /// Core child widget to apply tap-to-zoom behavior to.
    required Widget child,

    /// [zoomedScale] (optional double, defaults to 2.0):
    /// Defines the zoom scale when tapped.
    double zoomedScale = 2.0,

    /// [aspectRatio] (optional double, defaults to 1.0):
    /// Specifies the aspect ratio of the widget.
    double aspectRatio = 1.0,

    /// [clipBehavior] (optional bool, defaults to true):
    /// Determines whether clipping is applied.
    bool clipBehavior = true,

    /// [oneTapZoom] (optional bool, defaults to false):
    /// Determines whether zooming should occur on single tap.
    bool oneTapZoom = false,

    /// [doubleTapZoom] (optional bool, defaults to true):
    /// Determines whether zooming should occur on double tap.
    bool doubleTapZoom = true,

    /// [width] (optional double, defaults to 250.0):
    /// Width of the widget in logical pixels.
    double? width = 250.0,

    /// [height] (optional double, defaults to 250.0):
    /// Height of the widget in logical pixels.
    double? height = 250.0,

    /// [zoomManager] (optional ZoomManager):
    /// Instance of ZoomManager to control zoom state.
    ZoomManager? zoomManager,
  }) {
    return ZoomOnTap(
      zoomedScale: zoomedScale,
      aspectRatio: aspectRatio,
      clipBehavior: clipBehavior,
      oneTapZoom: oneTapZoom,
      doubleTapZoom: doubleTapZoom,
      width: width,
      height: height,
      zoomManager: zoomManager,
      child: child,
    );
  }

  /// [pinch] Static helper for pinch-to-zoom interaction.
  /// Enables pinch-to-zoom gestures with min/max scale constraints.
  ///
  /// Example:
  /// ```dart
  /// Zoom.pinch(
  ///   minScale: 1.0,
  ///   maxScale: 4.0,
  ///   width: 250.0,
  ///   height: 250.0,
  ///   borderRadius: BorderRadius.circular(20.0),
  ///   clipBehavior: true,
  ///   zoomManager: zoomManager,
  ///   child: Image.network('https://picsum.photos/200/300'),
  /// );
  /// ```
  static Widget pinch({
    /// [child] (required Widget):
    /// Core child widget to apply pinch-to-zoom behavior to.
    required Widget child,

    /// [borderRadius] (optional BorderRadiusGeometry, defaults to BorderRadius.zero):
    /// Specifies the border radius for clipping the child.
    BorderRadiusGeometry borderRadius = BorderRadius.zero,

    /// [aspectRatio] (optional double, defaults to 1.0):
    /// Aspect ratio of the widget.
    double aspectRatio = 1.0,

    /// [minScale] (optional double, defaults to 1.0):
    /// Minimum allowed scale factor.
    double minScale = 1.0,

    /// [maxScale] (optional double, defaults to 4.0):
    /// Maximum allowed scale factor.
    double maxScale = 4.0,

    /// [clipBehavior] (optional bool, defaults to true):
    /// Determines whether clipping is applied.
    bool clipBehavior = true,

    /// [width] (optional double, defaults to 250.0):
    /// Width in logical pixels.
    double? width = 250.0,

    /// [height] (optional double, defaults to 250.0):
    /// Height in logical pixels.
    double? height = 250.0,

    /// [zoomManager] (optional ZoomManager):
    /// Instance of ZoomManager to control zoom state.
    ZoomManager? zoomManager,
  }) {
    return Pinch(
      borderRadius: borderRadius,
      aspectRatio: aspectRatio,
      minScale: minScale,
      maxScale: maxScale,
      clipBehavior: clipBehavior,
      width: width,
      height: height,
      zoomManager: zoomManager,
      child: child,
    );
  }

  /// [hoverMouseRegion] Static helper for smooth hover mouse focal-point tracking zoom.
  ///
  /// Example:
  /// ```dart
  /// Zoom.hoverMouseRegion(
  ///   initialScale: 1.0,
  ///   zoomedScale: 2.0,
  ///   maxScale: 5.0,
  ///   width: 250.0,
  ///   height: 250.0,
  ///   hoverWidth: 300.0,
  ///   hoverHeight: 300.0,
  ///   child: Image.asset('assets/image.jpg'),
  /// );
  /// ```
  static Widget hoverMouseRegion({
    /// [child] (required Widget):
    /// Core child widget to apply hover mouse region zoom behavior to.
    required Widget child,

    /// [initialScale] (optional double, defaults to 1.0):
    /// Initial scale level before hover.
    double initialScale = 1.0,

    /// [zoomedScale] (optional double, defaults to 2.0):
    /// Target scale factor when hovered.
    double zoomedScale = 2.0,

    /// [maxScale] (optional double, defaults to 5.0):
    /// Maximum scale limit.
    double maxScale = 5.0,

    /// [width] (optional double, defaults to 250.0):
    /// Initial width in logical pixels.
    double? width = 250.0,

    /// [height] (optional double, defaults to 250.0):
    /// Initial height in logical pixels.
    double? height = 250.0,

    /// [hoverWidth] (optional double):
    /// Target width when hovered.
    double? hoverWidth,

    /// [hoverHeight] (optional double):
    /// Target height when hovered.
    double? hoverHeight,

    /// [zoomManager] (optional ZoomManager):
    /// ZoomManager instance.
    ZoomManager? zoomManager,

    /// [animationDuration] (optional Duration, defaults to 300ms):
    /// Animation duration.
    Duration animationDuration = const Duration(milliseconds: 300),

    /// [animationCurve] (optional Curve, defaults to Curves.easeOutCubic):
    /// Animation curve.
    Curve animationCurve = Curves.easeOutCubic,
  }) {
    return HoverMouseRegion(
      initialScale: initialScale,
      zoomedScale: zoomedScale,
      maxScale: maxScale,
      width: width,
      height: height,
      hoverWidth: hoverWidth,
      hoverHeight: hoverHeight,
      animationDuration: animationDuration,
      animationCurve: animationCurve,
      zoomManager: zoomManager,
      child: child,
    );
  }

  /// [touchHover] Static helper for touch-based focal zoom.
  ///
  /// The touch equivalent of [hoverMouseRegion]: while the user presses and
  /// drags a finger over the child, the child zooms toward the finger
  /// position; lifting the finger animates back to the initial state.
  /// Works on Android and iOS where [MouseRegion] never fires.
  ///
  /// Example:
  /// ```dart
  /// Zoom.touchHover(
  ///   zoomedScale: 2.0,
  ///   width: 250.0,
  ///   height: 250.0,
  ///   child: Image.network('https://example.com/image.jpg'),
  /// );
  /// ```
  static Widget touchHover({
    /// [child] (required Widget):
    /// Core child widget to apply touch focal zoom behavior to.
    required Widget child,

    /// [initialScale] (optional double, defaults to 1.0):
    /// Initial scale level before the gesture.
    double initialScale = 1.0,

    /// [zoomedScale] (optional double, defaults to 2.0):
    /// Target scale factor while dragging, clamped to [maxScale].
    double zoomedScale = 2.0,

    /// [maxScale] (optional double, defaults to 5.0):
    /// Maximum scale limit.
    double maxScale = 5.0,

    /// [width] (optional double, defaults to 250.0):
    /// Width in logical pixels.
    double? width = 250.0,

    /// [height] (optional double, defaults to 250.0):
    /// Height in logical pixels.
    double? height = 250.0,

    /// [zoomManager] (optional ZoomManager):
    /// ZoomManager instance to notify about scale changes.
    ZoomManager? zoomManager,

    /// [animationDuration] (optional Duration, defaults to 300ms):
    /// Animation duration for zoom in/out transitions.
    Duration animationDuration = const Duration(milliseconds: 300),

    /// [animationCurve] (optional Curve, defaults to Curves.easeOutCubic):
    /// Animation curve for zoom in/out transitions.
    Curve animationCurve = Curves.easeOutCubic,
  }) {
    return TouchHoverRegion(
      initialScale: initialScale,
      zoomedScale: zoomedScale,
      maxScale: maxScale,
      width: width,
      height: height,
      animationDuration: animationDuration,
      animationCurve: animationCurve,
      zoomManager: zoomManager,
      child: child,
    );
  }

  /// [hover] Static helper for smooth mouse hover zoom interaction.
  ///
  /// Example:
  /// ```dart
  /// Zoom.hover(
  ///   initialScale: 1.0,
  ///   zoomedScale: 2.0,
  ///   width: 250.0,
  ///   height: 250.0,
  ///   borderRadius: BorderRadius.circular(16.0),
  ///   child: Image.asset('assets/image.jpg'),
  /// );
  /// ```
  static Widget hover({
    /// [child] (required Widget):
    /// Core child widget to apply hover zoom behavior to.
    required Widget child,

    /// [initialScale] (optional double, defaults to 1.0):
    /// Initial scale factor.
    double initialScale = 1.0,

    /// [zoomedScale] (optional double, defaults to 2.0):
    /// Target scale factor on hover.
    double zoomedScale = 2.0,

    /// [width] (optional double, defaults to 250.0):
    /// Width in logical pixels.
    double? width = 250.0,

    /// [height] (optional double, defaults to 250.0):
    /// Height in logical pixels.
    double? height = 250.0,

    /// [zoomManager] (optional ZoomManager):
    /// ZoomManager instance.
    ZoomManager? zoomManager,

    /// [animationDuration] (optional Duration, defaults to 200ms):
    /// Animation duration.
    Duration animationDuration = const Duration(milliseconds: 200),

    /// [animationCurve] (optional Curve, defaults to Curves.easeOutCubic):
    /// Animation curve.
    Curve animationCurve = Curves.easeOutCubic,

    /// [borderRadius] (optional BorderRadius):
    /// Border radius for container.
    BorderRadius? borderRadius,
  }) {
    return Hover(
      initialScale: initialScale,
      hoverScale: zoomedScale,
      width: width,
      height: height,
      zoomManager: zoomManager,
      animationDuration: animationDuration,
      animationCurve: animationCurve,
      borderRadius: borderRadius,
      child: child,
    );
  }

  @override
  State<Zoom> createState() => _ZoomState();
}

class _ZoomState extends State<Zoom> {
  late TransformationController _transformationController;

  @override
  void initState() {
    super.initState();
    _transformationController = SafeTransformationController();
    if (widget.zoomManager != null) {
      widget.zoomManager!.addListener(_onZoomManagerChanged);
    }
  }

  @override
  void didUpdateWidget(Zoom oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.zoomManager != widget.zoomManager) {
      oldWidget.zoomManager?.removeListener(_onZoomManagerChanged);
      widget.zoomManager?.addListener(_onZoomManagerChanged);
    }
  }

  void _onZoomManagerChanged() {
    if (widget.zoomManager != null && mounted) {
      _transformationController.value = widget.zoomManager!.matrix4;
    }
  }

  @override
  void dispose() {
    widget.zoomManager?.removeListener(_onZoomManagerChanged);
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: InteractiveViewer(
        transformationController: _transformationController,
        clipBehavior: widget.clipBehavior ? Clip.hardEdge : Clip.none,
        minScale: widget.minScale,
        maxScale: widget.maxScale,
        child: AspectRatio(
          aspectRatio: widget.aspectRatio,
          child: ClipRRect(
            borderRadius: widget.borderRadius,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
