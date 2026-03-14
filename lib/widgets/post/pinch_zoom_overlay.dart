// lib/widgets/post/pinch_zoom_overlay.dart

import 'package:flutter/material.dart';

/// A widget that wraps its child and provides pinch-to-zoom behavior.
/// When pinching, the image scales over the UI in an overlay.
/// On release, it animates back to its original position.
class PinchZoomOverlay extends StatefulWidget {
  final Widget child;
  final double minScale;
  final double maxScale;

  const PinchZoomOverlay({
    super.key,
    required this.child,
    this.minScale = 1.0,
    this.maxScale = 4.0,
  });

  @override
  State<PinchZoomOverlay> createState() => _PinchZoomOverlayState();
}

class _PinchZoomOverlayState extends State<PinchZoomOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<Matrix4> _matrixAnimation;

  // Overlay entry for full-screen zoom
  OverlayEntry? _overlayEntry;

  // The current transform matrix
  Matrix4 _matrix = Matrix4.identity();
  Matrix4 _previousMatrix = Matrix4.identity();

  // Gesture state
  Offset _focalPoint = Offset.zero;
  bool _isZooming = false;

  // Global key to get position of widget on screen
  final GlobalKey _widgetKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    )..addListener(_onAnimationTick);
  }

  @override
  void dispose() {
    _removeOverlay();
    _controller.dispose();
    super.dispose();
  }

  void _onAnimationTick() {
    _overlayEntry?.markNeedsBuild();
  }

  Rect _getWidgetRect() {
    final renderBox =
        _widgetKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return Rect.zero;
    final offset = renderBox.localToGlobal(Offset.zero);
    final size = renderBox.size;
    return Rect.fromLTWH(offset.dx, offset.dy, size.width, size.height);
  }

  void _showOverlay() {
    final widgetRect = _getWidgetRect();
    if (widgetRect == Rect.zero) return;

    _overlayEntry = OverlayEntry(
      builder: (context) {
        // The overlay child renders the same child widget, transformed
        return Positioned(
          left: widgetRect.left,
          top: widgetRect.top,
          width: widgetRect.width,
          height: widgetRect.height,
          child: IgnorePointer(
            child: Transform(
              transform: _controller.isAnimating
                  ? _matrixAnimation.value
                  : _matrix,
              alignment: Alignment.center,
              child: Material(
                color: Colors.transparent,
                child: widget.child,
              ),
            ),
          ),
        );
      },
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _animateReset() {
    _matrixAnimation = Matrix4Tween(
      begin: _matrix,
      end: Matrix4.identity(),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward(from: 0).then((_) {
      _removeOverlay();
      setState(() {
        _matrix = Matrix4.identity();
        _isZooming = false;
      });
    });
  }

  double _getScale() {
    final values = _matrix.storage;
    // Scale is the magnitude of the first column vector
    return (values[0] * values[0] + values[1] * values[1]).abs() > 0
        ? (values[0] * values[0] + values[1] * values[1]).abs().clamp(0.5, 5.0)
        : 1.0;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: (details) {
        if (details.pointerCount < 2) return;

        setState(() {
          _isZooming = true;
          _focalPoint = details.localFocalPoint;
          _previousMatrix = _matrix;
        });

        if (_overlayEntry == null) {
          _showOverlay();
        }
      },
      onScaleUpdate: (details) {
        if (!_isZooming) return;

        final scale = details.scale.clamp(widget.minScale, widget.maxScale);
        final newMatrix = Matrix4.identity()
          ..translate(
            details.focalPoint.dx - _focalPoint.dx,
            details.focalPoint.dy - _focalPoint.dy,
          )
          ..scale(scale);

        setState(() {
          _matrix = newMatrix;
        });

        _overlayEntry?.markNeedsBuild();
      },
      onScaleEnd: (_) {
        if (!_isZooming) return;
        _animateReset();
      },
      child: Opacity(
        // Slightly dim original when zooming
        opacity: _isZooming ? 0.0 : 1.0,
        child: SizedBox(
          key: _widgetKey,
          child: widget.child,
        ),
      ),
    );
  }
}
