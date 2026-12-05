import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;
import 'package:zoom_hover_pinch_image/zoom_hover_pinch_image.dart';

/// [ZoomOnTap] enables tap-to-zoom functionality on the child widget.
class ZoomOnTap extends StatefulWidget {
  /// Core child widget
  final Widget child;

  /// Scale level when zoomed in (defaults to 2.0)
  final double zoomedScale;

  /// Aspect ratio of the widget (defaults to 1.0)
  final double? aspectRatio;

  /// Whether clipping is applied
  final bool clipBehavior;

  /// Whether zoom is triggered on single tap
  final bool oneTapZoom;

  /// Whether zoom is triggered on double tap
  final bool doubleTapZoom;

  /// Width in logical pixels
  final double? width;

  /// Height in logical pixels
  final double? height;

  /// Optional ZoomManager instance
  final ZoomManager? zoomManager;

  const ZoomOnTap({
    super.key,
    required this.child,
    this.zoomedScale = 2.0,
    this.aspectRatio = 1.0,
    this.clipBehavior = true,
    this.oneTapZoom = false,
    this.doubleTapZoom = true,
    this.width = 250.0,
    this.height = 250.0,
    this.zoomManager,
  });

  @override
  State<ZoomOnTap> createState() => _ZoomOnTapState();
}

class _ZoomOnTapState extends State<ZoomOnTap>
    with SingleTickerProviderStateMixin {
  late TransformationController controller;
  TapDownDetails? tapDownDetails;

  late AnimationController animationController;
  late Animation<Matrix4> animation;

  @override
  void initState() {
    super.initState();
    controller = TransformationController();
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..addListener(() {
        controller.value = animation.value;
      });

    if (widget.zoomManager != null) {
      widget.zoomManager!.addListener(_onZoomManagerChanged);
    }
  }

  @override
  void didUpdateWidget(ZoomOnTap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.zoomManager != widget.zoomManager) {
      oldWidget.zoomManager?.removeListener(_onZoomManagerChanged);
      widget.zoomManager?.addListener(_onZoomManagerChanged);
    }
  }

  void _onZoomManagerChanged() {
    if (widget.zoomManager != null && mounted) {
      controller.value = widget.zoomManager!.matrix4;
    }
  }

  @override
  void dispose() {
    widget.zoomManager?.removeListener(_onZoomManagerChanged);
    controller.dispose();
    animationController.dispose();
    super.dispose();
  }

  void _triggerZoomToggle() {
    final Offset position = tapDownDetails?.localPosition ?? Offset.zero;
    final double scale = widget.zoomedScale;
    final double x = -position.dx * (scale - 1);
    final double y = -position.dy * (scale - 1);

    final Matrix4 zoomed = Matrix4.identity()
      ..translateByVector3(Vector3(x, y, 0))
      ..scaleByDouble(scale, scale, 1.0, 1.0);

    final Matrix4 end = controller.value.isIdentity()
        ? zoomed
        : Matrix4.identity();

    animation = Matrix4Tween(begin: controller.value, end: end).animate(
      CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
    );

    if (widget.zoomManager != null) {
      if (controller.value.isIdentity()) {
        widget.zoomManager!.zoomIn(focalPoint: position, scale: scale);
      } else {
        widget.zoomManager!.zoomOut();
      }
    }

    animationController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final double aspect = widget.aspectRatio ?? 1.0;

    return GestureDetector(
      onTapDown: (TapDownDetails details) => tapDownDetails = details,
      onDoubleTapDown: (TapDownDetails details) => tapDownDetails = details,
      onTap: widget.oneTapZoom && !widget.doubleTapZoom
          ? _triggerZoomToggle
          : null,
      onDoubleTap: widget.doubleTapZoom ? _triggerZoomToggle : null,
      child: SizedBox(
        width: widget.width,
        height: widget.height,
        child: InteractiveViewer(
          transformationController: controller,
          clipBehavior: widget.clipBehavior ? Clip.hardEdge : Clip.none,
          panEnabled: false,
          scaleEnabled: false,
          child: AspectRatio(
            aspectRatio: aspect,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
