import 'package:material_ui/material_ui.dart';

import 'zoom_manager.dart';

/// [TouchHoverRegion] is the touch equivalent of [HoverMouseRegion].
///
/// While the user presses and drags a finger (or the mouse) over the child,
/// the child zooms toward the pointer position — like a hover that follows
/// the pointer. When the pointer is lifted, the child animates back to the
/// initial state.
///
/// This exists because [MouseRegion] never fires for fingers on touch
/// devices (Android/iOS), so a plain hover implementation cannot work there.
///
/// Example:
/// ```dart
/// TouchHoverRegion(
///   zoomedScale: 2.0,
///   width: 250.0,
///   height: 250.0,
///   child: Image.network('https://example.com/image.jpg'),
/// );
/// ```
class TouchHoverRegion extends StatefulWidget {
  /// Core child widget
  final Widget child;

  /// Initial scale level (defaults to 1.0)
  final double initialScale;

  /// Zoom level while dragging (defaults to 2.0), clamped to [maxScale]
  final double zoomedScale;

  /// Maximum scale limit (defaults to 5.0)
  final double maxScale;

  /// Container width in logical pixels (defaults to 250.0)
  final double? width;

  /// Container height in logical pixels (defaults to 250.0)
  final double? height;

  /// Animation duration for zoom in/out transitions (defaults to 300ms)
  final Duration animationDuration;

  /// Animation curve for zoom in/out transitions (defaults to
  /// Curves.easeOutCubic)
  final Curve animationCurve;

  /// Optional ZoomManager to notify about scale changes so other widgets
  /// synced to the same manager follow along.
  final ZoomManager? zoomManager;

  const TouchHoverRegion({
    super.key,
    required this.child,
    this.initialScale = 1.0,
    this.zoomedScale = 2.0,
    this.maxScale = 5.0,
    this.width = 250.0,
    this.height = 250.0,
    this.animationDuration = const Duration(milliseconds: 300),
    this.animationCurve = Curves.easeOutCubic,
    this.zoomManager,
  });

  @override
  State<TouchHoverRegion> createState() => _TouchHoverRegionState();
}

class _TouchHoverRegionState extends State<TouchHoverRegion>
    with SingleTickerProviderStateMixin {
  static const double _defaultSize = 250.0;

  Offset normalizedPosition = Offset.zero;
  final GlobalKey _containerKey = GlobalKey();
  bool _isDragging = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  double get _targetScale =>
      widget.zoomedScale.clamp(widget.initialScale, widget.maxScale);

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    _updateScaleAnimation();
  }

  @override
  void didUpdateWidget(TouchHoverRegion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animationDuration != widget.animationDuration ||
        oldWidget.initialScale != widget.initialScale ||
        oldWidget.zoomedScale != widget.zoomedScale ||
        oldWidget.maxScale != widget.maxScale ||
        oldWidget.animationCurve != widget.animationCurve) {
      _animationController.duration = widget.animationDuration;
      _updateScaleAnimation();
    }
  }

  void _updateScaleAnimation() {
    _scaleAnimation =
        Tween<double>(begin: widget.initialScale, end: _targetScale).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: widget.animationCurve,
          ),
        );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _updatePosition(Offset localPosition) {
    final RenderBox? box =
        _containerKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;

    final Size size = box.size;
    final double dx = (localPosition.dx / size.width) - 0.5;
    final double dy = (localPosition.dy / size.height) - 0.5;

    setState(() {
      normalizedPosition = Offset(dx.clamp(-0.5, 0.5), dy.clamp(-0.5, 0.5));
    });
  }

  void _handlePointerDown(PointerDownEvent event) {
    if (_isDragging) return;
    _isDragging = true;
    _updatePosition(event.localPosition);
    widget.zoomManager?.setScale(_targetScale);
    _animationController.forward();
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (!_isDragging) return;
    _updatePosition(event.localPosition);
  }

  void _handlePointerEnd(PointerEvent event) {
    if (!_isDragging) return;
    _isDragging = false;
    widget.zoomManager?.setScale(widget.initialScale);
    setState(() {
      normalizedPosition = Offset.zero;
    });
    _animationController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final double width = widget.width ?? _defaultSize;
    final double height = widget.height ?? _defaultSize;

    return Container(
      key: _containerKey,
      width: width,
      height: height,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Listener(
        onPointerDown: _handlePointerDown,
        onPointerMove: _handlePointerMove,
        onPointerUp: _handlePointerEnd,
        onPointerCancel: _handlePointerEnd,
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            final double currentScale = _scaleAnimation.value;

            return Stack(
              children: [
                Positioned.fill(
                  child: Transform.translate(
                    offset: Offset(
                      -normalizedPosition.dx * width * (currentScale - 1),
                      -normalizedPosition.dy * height * (currentScale - 1),
                    ),
                    child: Transform.scale(
                      scale: currentScale,
                      child: widget.child,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
