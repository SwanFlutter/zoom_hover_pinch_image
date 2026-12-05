import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;
import 'package:zoom_hover_pinch_image/zoom_hover_pinch_image.dart';

/// Enhanced Hover widget for smooth zoom on mouse hover
class Hover extends StatefulWidget {
  /// The widget to apply hover zoom functionality to
  final Widget child;

  /// Initial scale factor
  final double initialScale;

  /// Scale factor when hovered
  final double hoverScale;

  /// Container width
  final double? width;

  /// Container height
  final double? height;

  /// Animation duration for transitioning between states
  final Duration animationDuration;

  /// Animation curve for transitioning between states
  final Curve animationCurve;

  /// Whether to enable smooth focal point tracking
  final bool smoothTracking;

  /// Border radius for container
  final BorderRadius? borderRadius;

  /// Optional overlay widget to show on hover
  final Widget? hoverOverlay;

  /// Callback when hover state changes
  final void Function(bool isHovered)? onHoverChanged;

  /// ZoomManager to manage scale state
  final ZoomManager? zoomManager;

  const Hover({
    super.key,
    required this.child,
    this.initialScale = 1.0,
    this.hoverScale = 1.1,
    this.width = 250.0,
    this.height = 250.0,
    this.animationDuration = const Duration(milliseconds: 200),
    this.animationCurve = Curves.easeOutCubic,
    this.smoothTracking = true,
    this.borderRadius,
    this.hoverOverlay,
    this.zoomManager,
    this.onHoverChanged,
  });

  @override
  State<Hover> createState() => _HoverState();
}

class _HoverState extends State<Hover> with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  Offset _focalPoint = Offset.zero;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    _scaleAnimation =
        Tween<double>(
          begin: widget.initialScale,
          end: widget.hoverScale,
        ).animate(
          CurvedAnimation(parent: _controller, curve: widget.animationCurve),
        );

    if (widget.zoomManager != null) {
      widget.zoomManager!.addListener(_onZoomManagerChanged);
    }
  }

  @override
  void didUpdateWidget(Hover oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationDuration != widget.animationDuration) {
      _controller.duration = widget.animationDuration;
    }
    if (oldWidget.initialScale != widget.initialScale ||
        oldWidget.hoverScale != widget.hoverScale ||
        oldWidget.animationCurve != widget.animationCurve) {
      _scaleAnimation =
          Tween<double>(
            begin: widget.initialScale,
            end: widget.hoverScale,
          ).animate(
            CurvedAnimation(parent: _controller, curve: widget.animationCurve),
          );
    }
    if (oldWidget.zoomManager != widget.zoomManager) {
      oldWidget.zoomManager?.removeListener(_onZoomManagerChanged);
      widget.zoomManager?.addListener(_onZoomManagerChanged);
    }
  }

  void _onZoomManagerChanged() {
    if (widget.zoomManager != null && mounted) {
      final isZoomed = widget.zoomManager!.isZoomed;
      if (isZoomed && !_controller.isCompleted) {
        _controller.forward();
      } else if (!isZoomed && !_controller.isDismissed) {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    widget.zoomManager?.removeListener(_onZoomManagerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _handleHoverChanged(bool isHovered) {
    if (_isHovered != isHovered) {
      setState(() {
        _isHovered = isHovered;
      });

      if (isHovered) {
        _controller.forward();
        widget.zoomManager?.setScale(widget.hoverScale);
      } else {
        _controller.reverse();
        widget.zoomManager?.setScale(widget.initialScale);
      }

      widget.onHoverChanged?.call(isHovered);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _handleHoverChanged(true),
      onExit: (_) => _handleHoverChanged(false),
      onHover: widget.smoothTracking
          ? (event) {
              setState(() {
                final size = Size(
                  widget.width ?? 250.0,
                  widget.height ?? 250.0,
                );
                _focalPoint = Offset(
                  (event.localPosition.dx / size.width) - 0.5,
                  (event.localPosition.dy / size.height) - 0.5,
                );
              });
            }
          : null,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final double currentScale = _scaleAnimation.value;
          final transformMatrix = Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..translateByVector3(Vector3(0, 0, 0))
            ..scaleByDouble(currentScale, currentScale, 1.0, 1.0)
            ..rotateX(widget.smoothTracking ? _focalPoint.dy * 0.05 : 0)
            ..rotateY(widget.smoothTracking ? -_focalPoint.dx * 0.05 : 0);

          return Container(
            width: widget.width,
            height: widget.height,
            clipBehavior: widget.borderRadius != null
                ? Clip.antiAlias
                : Clip.none,
            decoration: BoxDecoration(borderRadius: widget.borderRadius),
            child: Stack(
              children: [
                Transform(
                  alignment: Alignment.center,
                  transform: transformMatrix,
                  child: widget.child,
                ),
                if (widget.hoverOverlay != null)
                  Positioned.fill(
                    child: FadeTransition(
                      opacity: _controller,
                      child: widget.hoverOverlay,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
