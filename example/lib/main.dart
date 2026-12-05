import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:zoom_hover_pinch_image/zoom_hover_pinch_image.dart';

void main() {
  runApp(const MyApp());
}

const String _imageBase = 'https://swanflutterdev.com/test_image';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zoom Hover Pinch Image Example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const ExampleHomePage(),
    );
  }
}

class ExampleHomePage extends StatefulWidget {
  const ExampleHomePage({super.key});

  @override
  State<ExampleHomePage> createState() => _ExampleHomePageState();
}

class _ExampleHomePageState extends State<ExampleHomePage>
    with TickerProviderStateMixin {
  /// ZoomManager shared by the [Zoom] and [Zoom.pinch] cards to demonstrate
  /// synchronized zoom across multiple widgets.
  final ZoomManager _zoomManager = ZoomManager(
    minScale: 1.0,
    maxScale: 4.0,
    defaultZoomScale: 2.0,
  );

  /// ZoomController used with a plain InteractiveViewer to expose its
  /// zoomToPoint / toggleZoom / resetZoom / animateTo methods.
  late final ZoomController _zoomController;

  final ValueNotifier<double> _enhancedZoomScale = ValueNotifier<double>(1.0);
  final ValueNotifier<bool> _hoverOverlayActive = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    _zoomController = ZoomController(
      minScale: 1.0,
      maxScale: 5.0,
      animationDuration: const Duration(milliseconds: 400),
      animationCurve: Curves.easeInOut,
    )..initAnimationController(this);
  }

  @override
  void dispose() {
    _zoomManager.dispose();
    _zoomController.dispose();
    _enhancedZoomScale.dispose();
    _hoverOverlayActive.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Zoom Hover Pinch Image v2.0.0'),
        actions: [
          IconButton(
            icon: const Icon(Icons.zoom_in),
            onPressed: () => _zoomManager.zoomIn(scale: 2.5),
            tooltip: 'ZoomManager.zoomIn',
          ),
          IconButton(
            icon: const Icon(Icons.zoom_out),
            onPressed: () => _zoomManager.zoomOut(),
            tooltip: 'ZoomManager.zoomOut',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildManagerPanel(),
            const SizedBox(height: 24),
            const Text(
              'All Widgets & Methods',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              alignment: WrapAlignment.center,
              children: [
                // 1. Zoom — main constructor, synced with ZoomManager.
                _buildCard(
                  title: 'Zoom()',
                  subtitle:
                      'Main constructor + zoomManager\n(image test_1.jpg)',
                  child: Zoom(
                    zoomManager: _zoomManager,
                    minScale: 1.0,
                    maxScale: 4.0,
                    aspectRatio: 1.0,
                    clipBehavior: true,
                    width: 250,
                    height: 250,
                    borderRadius: BorderRadius.circular(12),
                    child: _netImage(1),
                  ),
                ),
                // 2. Zoom.pinch — shares the same ZoomManager as card 1.
                _buildCard(
                  title: 'Zoom.pinch()',
                  subtitle:
                      'Pinch zooms, snaps back on release\n'
                      'Synced with ZoomManager (test_2.jpg)',
                  child: Zoom.pinch(
                    zoomManager: _zoomManager,
                    minScale: 1.0,
                    maxScale: 4.0,
                    aspectRatio: 1.0,
                    clipBehavior: true,
                    width: 250,
                    height: 250,
                    borderRadius: BorderRadius.circular(12),
                    child: _netImage(2),
                  ),
                ),
                // 3. Zoom.hover — static helper with custom animation.
                _buildCard(
                  title: 'Zoom.hover()',
                  subtitle: 'Hover zoom + animationDuration/Curve\n(image test_3.jpg)',
                  child: Zoom.hover(
                    initialScale: 1.0,
                    zoomedScale: 1.3,
                    width: 250,
                    height: 250,
                    animationDuration: const Duration(milliseconds: 300),
                    animationCurve: Curves.easeOutBack,
                    borderRadius: BorderRadius.circular(12),
                    child: _netImage(3),
                  ),
                ),
                // 4. Zoom.hoverMouseRegion — grows on hover.
                _buildCard(
                  title: 'Zoom.hoverMouseRegion()',
                  subtitle: 'Grows to 300x300 on hover\n(image test_4.jpg)',
                  child: Zoom.hoverMouseRegion(
                    initialScale: 1.0,
                    zoomedScale: 2.0,
                    maxScale: 5.0,
                    width: 250,
                    height: 250,
                    hoverWidth: 300,
                    hoverHeight: 300,
                    animationDuration: const Duration(milliseconds: 400),
                    animationCurve: Curves.easeOutCubic,
                    child: _netImage(4),
                  ),
                ),
                // 5. Zoom.zoomOnTap — double tap zoom.
                _buildCard(
                  title: 'Zoom.zoomOnTap() · doubleTap',
                  subtitle: 'doubleTapZoom: true, oneTapZoom: false\n(image test_5.jpg)',
                  child: Zoom.zoomOnTap(
                    zoomedScale: 2.0,
                    width: 250,
                    height: 250,
                    aspectRatio: 1.0,
                    clipBehavior: true,
                    oneTapZoom: false,
                    doubleTapZoom: true,
                    child: _netImage(5),
                  ),
                ),
                // 6. Zoom.zoomOnTap — single tap zoom.
                _buildCard(
                  title: 'Zoom.zoomOnTap() · oneTap',
                  subtitle: 'oneTapZoom: true, doubleTapZoom: false\n(image test_6.jpg)',
                  child: Zoom.zoomOnTap(
                    zoomedScale: 1.8,
                    width: 250,
                    height: 250,
                    aspectRatio: 1.0,
                    clipBehavior: true,
                    oneTapZoom: true,
                    doubleTapZoom: false,
                    child: _netImage(6),
                  ),
                ),
                // 7. EnhancedZoom — ZoomConfig.forImages preset + callbacks.
                _buildCard(
                  title: 'EnhancedZoom · forImages',
                  subtitle: 'ZoomConfig preset, double tap + pinch\n(image test_7.jpg)',
                  child: SizedBox(
                    width: 250,
                    height: 250,
                    child: EnhancedZoom(
                      config: ZoomConfig.forImages,
                      borderRadius: BorderRadius.circular(12),
                      onZoomChanged: (scale) =>
                          _enhancedZoomScale.value = scale,
                      semanticLabel: 'Enhanced zoom demo image 7',
                      child: _netImage(7),
                    ),
                  ),
                  footer: ValueListenableBuilder<double>(
                    valueListenable: _enhancedZoomScale,
                    builder: (context, scale, _) => Text(
                      'onZoomChanged: ${(scale * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ),
                // 8. EnhancedZoom — ZoomConfig.forMaps preset + indicator.
                _buildCard(
                  title: 'EnhancedZoom · forMaps',
                  subtitle:
                      'ZoomSensitivity 1.2, zoom indicator\n(image test_8.jpg)',
                  child: SizedBox(
                    width: 250,
                    height: 250,
                    child: EnhancedZoom(
                      config: ZoomConfig.forMaps.copyWith(
                        showZoomIndicators: true,
                        indicatorColor: Colors.deepPurple,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      semanticLabel: 'Enhanced zoom demo image 8',
                      child: _netImage(8),
                    ),
                  ),
                ),
                // 9. ZoomController — programmatic zoom methods.
                _buildCard(
                  title: 'ZoomController',
                  subtitle:
                      'zoomToPoint / toggleZoom / resetZoom / animateTo\n'
                      '(image test_9.jpg)',
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 250,
                        height: 180,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: InteractiveViewer(
                            transformationController: _zoomController,
                            minScale: 1.0,
                            maxScale: 5.0,
                            child: _netImage(9),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        alignment: WrapAlignment.center,
                        children: [
                          ActionChip(
                            label: const Text(
                              'zoomToPoint',
                              style: TextStyle(fontSize: 11),
                            ),
                            onPressed: () => _zoomController.zoomToPoint(
                              const Offset(125, 90),
                              3.0,
                            ),
                          ),
                          ActionChip(
                            label: const Text(
                              'toggleZoom',
                              style: TextStyle(fontSize: 11),
                            ),
                            onPressed: () => _zoomController.toggleZoom(
                              const Offset(125, 90),
                              2.5,
                            ),
                          ),
                          ActionChip(
                            label: const Text(
                              'resetZoom',
                              style: TextStyle(fontSize: 11),
                            ),
                            onPressed: () => _zoomController.resetZoom(),
                          ),
                          ActionChip(
                            label: const Text(
                              'animateTo',
                              style: TextStyle(fontSize: 11),
                            ),
                            onPressed: () => _zoomController.animateTo(
                              Matrix4.identity()
                                ..rotateZ(0.08)
                                ..scaleByDouble(1.5, 1.5, 1.0, 1.0),
                            ),
                          ),
                          ActionChip(
                            label: const Text(
                              'isZoomed?',
                              style: TextStyle(fontSize: 11),
                            ),
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  duration: const Duration(seconds: 1),
                                  content: Text(
                                    'ZoomController.isZoomed = '
                                    '${_zoomController.isZoomed}',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // 10. Hover — raw widget with overlay + callback.
                _buildCard(
                  title: 'Hover()',
                  subtitle:
                      'hoverOverlay + onHoverChanged + smoothTracking: false\n'
                      '(image test_10.jpg)',
                  child: Hover(
                    initialScale: 1.0,
                    hoverScale: 1.4,
                    width: 250,
                    height: 250,
                    animationDuration: const Duration(milliseconds: 250),
                    animationCurve: Curves.easeOutCubic,
                    smoothTracking: false,
                    borderRadius: BorderRadius.circular(12),
                    hoverOverlay: Container(
                      decoration: BoxDecoration(
                        color: Colors.black38,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Hovering!',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    onHoverChanged: (isHovered) =>
                        _hoverOverlayActive.value = isHovered,
                    child: _netImage(10),
                  ),
                  footer: ValueListenableBuilder<bool>(
                    valueListenable: _hoverOverlayActive,
                    builder: (context, hovered, _) => Text(
                      'onHoverChanged: $hovered',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ),
                // 11. Zoom.touchHover — touch focal zoom for mobile: press
                //     and drag a finger to zoom toward it, lift to restore.
                _buildCard(
                  title: 'Zoom.touchHover()',
                  subtitle:
                      'Touch: drag finger to zoom there\n'
                      'Lift finger to restore (test_4.jpg)',
                  child: Zoom.touchHover(
                    initialScale: 1.0,
                    zoomedScale: 2.0,
                    maxScale: 5.0,
                    width: 250,
                    height: 250,
                    animationDuration: const Duration(milliseconds: 300),
                    animationCurve: Curves.easeOutCubic,
                    child: _netImage(4),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Demonstrates every public method of [ZoomManager].
  Widget _buildManagerPanel() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListenableBuilder(
          listenable: _zoomManager,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'ZoomManager Control Panel',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'scale: ${_zoomManager.scale.toStringAsFixed(2)} · '
                'rotation: ${(_zoomManager.rotation * 180 / math.pi).toStringAsFixed(0)}° · '
                'focalPoint: ${_zoomManager.focalPoint.toString()} · '
                'isZoomed: ${_zoomManager.isZoomed}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  ActionChip(
                    label: const Text('zoomIn()'),
                    onPressed: () => _zoomManager.zoomIn(
                      scale: 2.5,
                      focalPoint: Offset.zero,
                    ),
                  ),
                  ActionChip(
                    label: const Text('zoomOut()'),
                    onPressed: () => _zoomManager.zoomOut(),
                  ),
                  ActionChip(
                    label: const Text('toggleZoom()'),
                    onPressed: () => _zoomManager.toggleZoom(scale: 2.0),
                  ),
                  ActionChip(
                    label: const Text('reset()'),
                    onPressed: () => _zoomManager.reset(),
                  ),
                  ActionChip(
                    label: const Text('setScale(3.0)'),
                    onPressed: () => _zoomManager.setScale(3.0),
                  ),
                  ActionChip(
                    label: const Text('setRotation(15°)'),
                    onPressed: () => _zoomManager.setRotation(
                      _zoomManager.rotation == 0 ? math.pi / 12 : 0,
                    ),
                  ),
                  ActionChip(
                    label: const Text('setFocalPoint(50, 50)'),
                    onPressed: () => _zoomManager.setFocalPoint(
                      _zoomManager.focalPoint == Offset.zero
                          ? const Offset(50, 50)
                          : Offset.zero,
                    ),
                  ),
                  ActionChip(
                    label: const Text('updateTransformation(3x, 30°)'),
                    onPressed: () => _zoomManager.updateTransformation(
                      scale: 3.0,
                      rotation: math.pi / 6,
                      focalPoint: const Offset(40, 40),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _netImage(int index) {
    return Image.network(
      '$_imageBase/test_$index.jpg',
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: Colors.grey.shade200,
          child: Center(
            child: CircularProgressIndicator(
              value: progress.expectedTotalBytes != null
                  ? progress.cumulativeBytesLoaded /
                        progress.expectedTotalBytes!
                  : null,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => Container(
        color: Colors.red.shade50,
        child: const Center(child: Icon(Icons.broken_image, size: 48)),
      ),
    );
  }

  Widget _buildCard({
    required String title,
    String? subtitle,
    required Widget child,
    Widget? footer,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
            const SizedBox(height: 8),
            child,
            if (footer != null) ...[const SizedBox(height: 8), footer],
          ],
        ),
      ),
    );
  }
}
