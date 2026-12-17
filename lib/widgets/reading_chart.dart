import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../app_theme.dart';
import '../models/health_reading.dart';

class ReadingChart extends StatelessWidget {
  final List<HealthReading> readings;
  final bool isBloodPressure;

  const ReadingChart({
    super.key,
    required this.readings,
    required this.isBloodPressure,
  });

  @override
  Widget build(BuildContext context) {
    // Take last 7 readings ordered oldest -> newest for left-to-right chart
    final ordered = readings.take(7).toList().reversed.toList();
    if (ordered.length < 2) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 160,
      width: double.infinity,
      child: CustomPaint(
        painter: _TrendChartPainter(
          readings: ordered,
          isBloodPressure: isBloodPressure,
          fontFamily: DefaultTextStyle.of(context).style.fontFamily,
        ),
      ),
    );
  }
}

class _TrendChartPainter extends CustomPainter {
  final List<HealthReading> readings;
  final bool isBloodPressure;
  final String? fontFamily;

  _TrendChartPainter({
    required this.readings,
    required this.isBloodPressure,
    this.fontFamily,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 36.0;
    const rightPad = 14.0;
    const topPad = 16.0;
    const bottomPad = 26.0;

    final chartWidth = size.width - leftPad - rightPad;
    final chartHeight = size.height - topPad - bottomPad;
    if (chartWidth <= 0 || chartHeight <= 0) return;

    final allValues = <double>[];
    for (final r in readings) {
      allValues.add(r.value1);
      if (isBloodPressure && r.value2 != null) {
        allValues.add(r.value2!);
      }
    }

    double minVal = allValues.reduce(min) - 10;
    double maxVal = allValues.reduce(max) + 10;
    if (minVal < 0) minVal = 0;
    if (maxVal - minVal < 20) maxVal = minVal + 20;

    double yFor(double val) {
      final norm = (val - minVal) / (maxVal - minVal);
      return topPad + chartHeight * (1 - norm);
    }

    double xFor(int index) {
      if (readings.length == 1) return leftPad + chartWidth / 2;
      return leftPad + (chartWidth * index / (readings.length - 1));
    }

    // Horizontal grid lines + Y labels
    final gridPaint = Paint()
      ..color = AppTheme.border
      ..strokeWidth = 1;

    final labelStyle = TextStyle(
      color: AppTheme.textSecondary,
      fontSize: 10,
      fontFamily: fontFamily,
    );

    for (int i = 0; i <= 2; i++) {
      final val = minVal + (maxVal - minVal) * (i / 2);
      final y = yFor(val);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );

      final tp = TextPainter(
        text: TextSpan(text: val.round().toString(), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(2, y - tp.height / 2));
    }

    // Primary line (Systolic or Sugar)
    _drawSeries(
      canvas: canvas,
      points: [
        for (int i = 0; i < readings.length; i++)
          Offset(xFor(i), yFor(readings[i].value1)),
      ],
      color: AppTheme.primary,
    );

    // Secondary line for Diastolic
    if (isBloodPressure) {
      final diastolicPoints = <Offset>[];
      for (int i = 0; i < readings.length; i++) {
        if (readings[i].value2 != null) {
          diastolicPoints.add(Offset(xFor(i), yFor(readings[i].value2!)));
        }
      }
      if (diastolicPoints.length >= 2) {
        _drawSeries(
          canvas: canvas,
          points: diastolicPoints,
          color: const Color(0xFF6366F1),
        );
      }
    }

    // X-axis date labels
    final df = DateFormat('d/M');
    for (int i = 0; i < readings.length; i++) {
      final label = df.format(readings[i].recordedAt);
      final tp = TextPainter(
        text: TextSpan(text: label, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(xFor(i) - tp.width / 2, size.height - 16));
    }
  }

  void _drawSeries({
    required Canvas canvas,
    required List<Offset> points,
    required Color color,
  }) {
    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(path, linePaint);

    final fillPaint = Paint()..color = Colors.white;
    final dotBorder = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke;

    for (final p in points) {
      canvas.drawCircle(p, 4, fillPaint);
      canvas.drawCircle(p, 4, dotBorder);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendChartPainter oldDelegate) {
    return oldDelegate.readings != readings ||
        oldDelegate.isBloodPressure != isBloodPressure;
  }
}
