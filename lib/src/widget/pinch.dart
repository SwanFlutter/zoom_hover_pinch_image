import 'package:material_ui/material_ui.dart';
import 'package:zoom_hover_pinch_image/zoom_hover_pinch_image.dart';

/// [Pinch] enables pinch-to-zoom interaction on the child widget.
class Pinch extends StatefulWidget {
  /// Core child widget
  final Widget child;

  /// Border radius for clipping
  final BorderRadiusGeometry borderRadius;

  /// Aspect ratio of the widget
  final double? aspectRatio;

  /// Minimum zoom level
  final double? minScale;

  /// Maximum zoom level
  final double? maxScale;

  /// Whether clipping is enabled
  final bool clipBehavior;

  /// Container width in logical pixels
  final double? width;

  /// Container height in logical pixels
  final double? height;

  /// Optional ZoomManager to sync zoom state
  final ZoomManager? zoomManager;

  const Pinch({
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

  @override
  State<Pinch> createState() => _PinchState();
}

class _PinchState extends State<Pinch> with SingleTickerProviderStateMixin {
  late TransformationController controller;
  late AnimationController animationController;
  late Animation<Matrix4> animation;

  @override
  void initState() {
    super.initState();
    controller = SafeTransformationController();
    animationController =
        AnimationController(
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
  void didUpdateWidget(Pinch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.zoomManager != widget.zoomManager) {
      oldWidget.zoomManager?.removeListener(_onZoomManagerChanged);
      widget.zoomManager?.addListener(_onZoomManagerChanged);
    }
  }

  void _onZoomManagerChanged() {
    if (widget.zoomManager == null || !mounted) return;
    // While the reset animation is running it drives [controller] itself and
    // ends at the manager's reset state, so skip echo notifications.
    if (animationController.isAnimating) return;
    controller.value = widget.zoomManager!.matrix4;
  }

  @override
  void dispose() {
    widget.zoomManager?.removeListener(_onZoomManagerChanged);
    controller.dispose();
    animationController.dispose();
    super.dispose();
  }

  void resetAnimation() {
    animation = Matrix4Tween(begin: controller.value, end: Matrix4.identity())
        .animate(
          CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
        );
    animationController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final double minS = widget.minScale ?? 1.0;
    final double maxS = widget.maxScale ?? 4.0;
    final double aspect = widget.aspectRatio ?? 1.0;

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: InteractiveViewer(
        transformationController: controller,
        clipBehavior: widget.clipBehavior ? Clip.hardEdge : Clip.none,
        minScale: minS,
        maxScale: maxS,
        onInteractionStart: (_) {
          // Let an in-flight reset animation finish cleanly and stop writing
          // to the controller so the new gesture takes over.
          if (animationController.isAnimating) {
            animationController.stop();
          }
        },
        onInteractionEnd: (details) {
          // Pinch is transient: whatever the gesture did (zoom, pan or both),
          // animate back to the initial state when the fingers are lifted.
          if (controller.value.isIdentity()) return;
          resetAnimation();
          // Keep the manager (and every widget synced to it) at rest too.
          widget.zoomManager?.reset();
        },
        child: AspectRatio(
          aspectRatio: aspect,
          child: ClipRRect(
            borderRadius: widget.borderRadius,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
