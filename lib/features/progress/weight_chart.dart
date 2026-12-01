import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme.dart';
import 'weight_cubit.dart';

/// Area chart: daily weigh-ins as dots, 7-day average as a filled line.
class WeightChart extends StatelessWidget {
  const WeightChart({super.key, required this.points, required this.averages});

  final List<WeightPoint> points;
  final List<double> averages;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.infinite,
      painter: _ChartPainter(
        points: points,
        averages: averages,
        accent: Peach.accent,
        label: context.muted,
        grid: context.track,
        dotFill: context.colors.surface,
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.points,
    required this.averages,
    required this.accent,
    required this.label,
    required this.grid,
    required this.dotFill,
  });

  final List<WeightPoint> points;
  final List<double> averages;
  final Color accent;
  final Color label;
  final Color grid;
  final Color dotFill;

  static const _left = 40.0;
  static const _bottom = 22.0;
  static const _top = 8.0;

  void _text(Canvas canvas, String s, Offset at, {bool alignRight = false}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: TextStyle(color: label, fontSize: 11, fontWeight: FontWeight.w600)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(alignRight ? at.dx - tp.width : at.dx, at.dy - tp.height / 2));
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final values = [...points.map((p) => p.kg), ...averages];
    var minV = values.reduce(math.min) - 0.5;
    var maxV = values.reduce(math.max) + 0.5;
    if (maxV - minV < 1) {
      minV -= 0.5;
      maxV += 0.5;
    }

    final w = size.width - _left - 8;
    final h = size.height - _bottom - _top;
    final first = points.first.day;
    final span = points.last.day.difference(first).inDays;

    double x(DateTime d) =>
        span == 0 ? _left + w / 2 : _left + w * d.difference(first).inDays / span;
    double y(double v) => _top + h * (1 - (v - minV) / (maxV - minV));

    // Grid + labels
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final v = minV + (maxV - minV) * i / 2;
      final yy = y(v);
      canvas.drawLine(Offset(_left, yy), Offset(size.width - 8, yy), gridPaint);
      _text(canvas, n1(v), Offset(_left - 6, yy), alignRight: true);
    }
    _text(canvas, shortDay(points.first.day), Offset(_left, size.height - 8));
    if (span > 0) {
      _text(canvas, shortDay(points.last.day), Offset(size.width - 8, size.height - 8), alignRight: true);
    }

    // Average line + soft area under it
    if (points.length > 1) {
      final line = Path();
      for (var i = 0; i < points.length; i++) {
        final o = Offset(x(points[i].day), y(averages[i]));
        if (i == 0) {
          line.moveTo(o.dx, o.dy);
        } else {
          line.lineTo(o.dx, o.dy);
        }
      }
      final area = Path.from(line)
        ..lineTo(x(points.last.day), _top + h)
        ..lineTo(x(points.first.day), _top + h)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, _top),
            Offset(0, _top + h),
            [accent.withValues(alpha: 0.35), accent.withValues(alpha: 0.0)],
          ),
      );
      canvas.drawPath(
        line,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    // Daily dots
    for (final p in points) {
      final o = Offset(x(p.day), y(p.kg));
      canvas.drawCircle(o, 5, Paint()..color = dotFill);
      canvas.drawCircle(
        o,
        5,
        Paint()
          ..color = accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter old) =>
      old.points != points || old.averages != averages || old.label != label;
}
