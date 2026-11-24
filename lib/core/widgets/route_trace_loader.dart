import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:waiver_user/core/colors/app_colors.dart';

/// Looping "route trace" loader: pickup pin pulses, a dashed route draws itself along a
/// curve with a cab driving at its head, the drop pin pops in, then everything fades and
/// the loop restarts.
///
/// Drawn entirely in code (no assets). Only the canvas repaints each frame; the widget
/// itself never rebuilds. Honours the system "reduce motion" setting with a static frame.
class RouteTraceLoader extends StatefulWidget {
  const RouteTraceLoader({
    super.key,
    this.width = 260,
    this.height = 120,
    this.duration = const Duration(milliseconds: 2800),
  });

  final double width;
  final double height;
  final Duration duration;

  @override
  State<RouteTraceLoader> createState() => _RouteTraceLoaderState();
}

class _RouteTraceLoaderState extends State<RouteTraceLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: widget.duration);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _controller
        ..stop()
        ..value = _RouteTracePainter.staticFrame;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Loading',
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size(widget.width, widget.height),
          painter: _RouteTracePainter(_controller),
        ),
      ),
    );
  }
}

class _RouteTracePainter extends CustomPainter {
  _RouteTracePainter(this.animation) : super(repaint: animation);

  final Animation<double> animation;

  /// Frame shown when animations are disabled: route drawn, drop pin visible.
  static const double staticFrame = 0.86;

  // Timeline (fractions of one loop).
  static const _drawCurve = Interval(0.06, 0.72, curve: Curves.easeInOutCubic);
  static const _dropPop = Interval(0.70, 0.84, curve: Curves.elasticOut);
  static const _fadeIn = Interval(0.0, 0.06, curve: Curves.easeOut);
  static const _fadeOut = Interval(0.90, 1.0, curve: Curves.easeIn);

  static final Color _ink = AppColors.black;
  static final Color _cab = AppColors.yellow230;
  static final Color _pickup = AppColors.green19;
  static final Color _drop = AppColors.red;
  static final Color _ghost = AppColors.grey229;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value;
    final u =
        size.height / 120; // design unit, so everything scales with the widget

    final start = Offset(size.width * 0.10, size.height * 0.72);
    final end = Offset(size.width * 0.90, size.height * 0.30);
    final route = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(size.width * 0.40, size.height * 1.10, size.width * 0.58,
          size.height * -0.10, end.dx, end.dy);
    final metric = route.computeMetrics().first;
    final length = metric.length;

    final drawn = _drawCurve.transform(t);
    // Fade in at the start too, so the loop restart doesn't pop.
    final opacity = _fadeIn.transform(t) * (1 - _fadeOut.transform(t));

    // 1. Faint full route so the eye knows where it's heading.
    _drawDashes(canvas, metric, 0, length, _ghost, 3 * u, u);

    // 2. Active route up to the cab.
    if (drawn > 0) {
      _drawDashes(canvas, metric, 0, length * drawn,
          _ink.withValues(alpha: opacity), 3.2 * u, u);
    }

    // 3. Cab at the head of the route, facing along it.
    final tangent = metric.getTangentForOffset(length * drawn);
    if (tangent != null && opacity > 0) {
      _drawCab(canvas, tangent.position, -tangent.angle, u, opacity);
    }

    // 4. Pickup pin (always visible) with a soft repeating pulse ring. Drawn over the
    // cab so it stays visible while the cab is still sitting at the pickup point.
    _drawPickup(canvas, start, u, (t * 2) % 1);

    // 5. Drop pin pops in once the cab arrives; drawn last so it sits on top of the cab.
    final pop = _dropPop.transform(t);
    if (pop > 0 && opacity > 0) {
      _drawDropPin(canvas, end, u * 1.15, pop, opacity);
    }
  }

  void _drawDashes(Canvas canvas, PathMetric metric, double from, double to,
      Color color, double strokeWidth, double u) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final dash = 7 * u, gap = 6 * u;
    for (var d = from; d < to; d += dash + gap) {
      canvas.drawPath(metric.extractPath(d, math.min(d + dash, to)), paint);
    }
  }

  void _drawPickup(Canvas canvas, Offset c, double u, double pulse) {
    canvas.drawCircle(
      c,
      (7 + 14 * pulse) * u,
      Paint()..color = _pickup.withValues(alpha: 0.28 * (1 - pulse)),
    );
    canvas.drawCircle(c, 7.5 * u, Paint()..color = _pickup);
    canvas.drawCircle(c, 3.2 * u, Paint()..color = Colors.white);
  }

  void _drawDropPin(
      Canvas canvas, Offset tip, double u, double scale, double opacity) {
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.scale(scale);
    final r = 8 * u;
    final head = Offset(0, -2.2 * r);
    final pin = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-r * 1.05, -r * 1.25, head.dx - r, head.dy)
      ..arcToPoint(Offset(head.dx + r, head.dy),
          radius: Radius.circular(r), clockwise: true)
      ..quadraticBezierTo(r * 1.05, -r * 1.25, 0, 0)
      ..close();
    canvas.drawShadow(
        pin, Colors.black.withValues(alpha: opacity), 2 * u, false);
    canvas.drawPath(pin, Paint()..color = _drop.withValues(alpha: opacity));
    canvas.drawCircle(head, r * 0.42,
        Paint()..color = Colors.white.withValues(alpha: opacity));
    canvas.restore();
  }

  /// Top-down cab pointing along +x before rotation.
  void _drawCab(
      Canvas canvas, Offset at, double angle, double u, double opacity) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);

    final w = 30 * u, h = 16 * u;
    final body = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        Radius.circular(5 * u));

    // Soft ground shadow.
    canvas.drawRRect(
      body.shift(Offset(0, 2.5 * u)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18 * opacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * u),
    );

    // Wheels peeking out at the corners.
    final wheel = Paint()..color = _ink.withValues(alpha: opacity);
    for (final dx in [-w * 0.30, w * 0.30]) {
      for (final dy in [-h * 0.5, h * 0.5]) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset(dx, dy), width: 7 * u, height: 3.4 * u),
              Radius.circular(1.5 * u)),
          wheel,
        );
      }
    }

    // Body.
    canvas.drawRRect(body, Paint()..color = _cab.withValues(alpha: opacity));
    canvas.drawRRect(
      body,
      Paint()
        ..color = _ink.withValues(alpha: opacity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4 * u,
    );

    // Windshield (front) and rear window.
    final glass = Paint()..color = _ink.withValues(alpha: 0.85 * opacity);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.12, -h * 0.34, w * 0.18, h * 0.68),
          Radius.circular(2 * u)),
      glass,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromLTWH(-w * 0.36, -h * 0.30, w * 0.12, h * 0.60),
          Radius.circular(2 * u)),
      glass,
    );

    // Taxi roof sign.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(-w * 0.06, 0), width: w * 0.16, height: h * 0.42),
          Radius.circular(1.5 * u)),
      Paint()..color = _ink.withValues(alpha: opacity),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(_RouteTracePainter oldDelegate) =>
      oldDelegate.animation != animation;
}
