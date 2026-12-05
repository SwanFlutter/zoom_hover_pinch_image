import 'package:material_ui/material_ui.dart';
import 'package:zoom_hover_pinch_image/zoom_hover_pinch_image.dart';

/// [HoverMouseRegion] enables zooming in on the child widget when the user hovers over it with a mouse.
class HoverMouseRegion extends StatefulWidget {
  /// Core child widget
  final Widget child;

  /// Initial scale level (defaults to 1.0)
  final double initialScale;

  /// Zoom level on hover (defaults to 2.0)
  final double zoomedScale;

  /// Maximum scale limit (defaults to 5.0)
  final double maxScale;

  /// Container width in logical pixels
  final double? width;

  /// Container height in logical pixels
  final double? height;

  /// Target width when hovered
  final double? hoverWidth;

  /// Target height when hovered
  final double? hoverHeight;

  /// Animation duration (defaults to 300ms)
  final Duration animationDuration;

  /// Animation curve (defaults to Curves.easeOutCubic)
  final Curve animationCurve;

  /// Optional ZoomManager to sync scale state
  final ZoomManager? zoomManager;

  const HoverMouseRegion({
    super.key,
    required this.child,
    this.initialScale = 1.0,
    this.zoomedScale = 2.0,
    this.maxScale = 5.0,
    this.width = 250.0,
    this.height = 250.0,
    this.hoverWidth,
    this.hoverHeight,
    this.animationDuration = const Duration(milliseconds: 300),
    this.animationCurve = Curves.easeOutCubic,
    this.zoomManager,
  });

  @override
  State<HoverMouseRegion> createState() => _HoverMouseRegionState();
}

class _HoverMouseRegionState extends State<HoverMouseRegion>
    with SingleTickerProviderStateMixin {
  late double scale;
  Offset normalizedPosition = Offset.zero;
  final GlobalKey _containerKey = GlobalKey();
  bool isHovering = false;
  late AnimationController _animationController;
  late Animation<double> _widthAnimation;
  late Animation<double> _heightAnimation;

  @override
  void initState() {
    super.initState();
    scale = widget.initialScale;

    if (widget.zoomManager != null) {
      scale = widget.zoomManager!.scale;
      widget.zoomManager!.addListener(_updateFromZoomManager);
    }

    _animationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );

    _updateAnimations();
  }

  @override
  void didUpdateWidget(HoverMouseRegion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.width != widget.width ||
        oldWidget.height != widget.height ||
        oldWidget.hoverWidth != widget.hoverWidth ||
        oldWidget.hoverHeight != widget.hoverHeight ||
        oldWidget.animationDuration != widget.animationDuration) {
      _animationController.duration = widget.animationDuration;
      _updateAnimations();
    }
    if (oldWidget.zoomManager != widget.zoomManager) {
      oldWidget.zoomManager?.removeListener(_updateFromZoomManager);
      widget.zoomManager?.addListener(_updateFromZoomManager);
    }
  }

  void _updateFromZoomManager() {
    if (widget.zoomManager != null && mounted) {
      setState(() {
        scale = widget.zoomManager!.scale;
      });
    }
  }

  void _updateAnimations() {
    final double startWidth = widget.width ?? 250.0;
    final double startHeight = widget.height ?? 250.0;
    final double targetWidth = widget.hoverWidth ?? startWidth;
    final double targetHeight = widget.hoverHeight ?? startHeight;

    _widthAnimation = Tween<double>(begin: startWidth, end: targetWidth)
        .animate(
          CurvedAnimation(
            parent: _animationController,
            curve: widget.animationCurve,
          ),
        );

    _heightAnimation = Tween<double>(begin: startHeight, end: targetHeight)
        .animate(
          CurvedAnimation(
            parent: _animationController,
            curve: widget.animationCurve,
          ),
        );
  }

  @override
  void dispose() {
    widget.zoomManager?.removeListener(_updateFromZoomManager);
    _animationController.dispose();
    super.dispose();
  }

  void _updatePosition(Offset localPosition) {
    final RenderBox? box =
        _containerKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && box.hasSize) {
      final Size size = box.size;
      final double dx = (localPosition.dx / size.width) - 0.5;
      final double dy = (localPosition.dy / size.height) - 0.5;

      setState(() {
        normalizedPosition = Offset(dx.clamp(-0.5, 0.5), dy.clamp(-0.5, 0.5));
      });
    }
  }

  void _updateScale(double newScale) {
    if (widget.zoomManager != null) {
      widget.zoomManager!.setScale(newScale);
    } else {
      setState(() {
        scale = newScale;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool hasCustomHoverSize =
        widget.hoverWidth != null || widget.hoverHeight != null;
    final double defaultWidth = widget.width ?? 250.0;
    final double defaultHeight = widget.height ?? 250.0;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        final double currentWidth = hasCustomHoverSize
            ? _widthAnimation.value
            : defaultWidth;
        final double currentHeight = hasCustomHoverSize
            ? _heightAnimation.value
            : defaultHeight;

        return Container(
          key: _containerKey,
          width: currentWidth,
          height: currentHeight,
          clipBehavior: Clip.hardEdge,
          decoration: const BoxDecoration(color: Colors.transparent),
          child: MouseRegion(
            onEnter: (event) {
              setState(() {
                isHovering = true;
              });
              _animationController.forward();
            },
            onHover: (event) {
              _updatePosition(event.localPosition);
              _updateScale(widget.zoomedScale);
              if (!isHovering) {
                setState(() {
                  isHovering = true;
                });
              }
            },
            onExit: (event) {
              _updateScale(widget.initialScale);
              setState(() {
                normalizedPosition = Offset.zero;
                isHovering = false;
              });
              _animationController.reverse();
            },
            child: Stack(
              children: [
                Positioned.fill(
                  child: Transform.translate(
                    offset: Offset(
                      -normalizedPosition.dx * currentWidth * (scale - 1),
                      -normalizedPosition.dy * currentHeight * (scale - 1),
                    ),
                    child: Transform.scale(scale: scale, child: widget.child),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
