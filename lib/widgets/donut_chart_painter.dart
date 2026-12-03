import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Data satu segmen untuk diagram donat di halaman statistik.
class DonutSegment {
  final double value;
  final Color color;

  const DonutSegment({
    required this.value,
    required this.color,
  });
}

/// Palet hijau lumut tua (Tercapai) & variasi hijau muda segar (Aktif).
const List<Color> kActiveDonutPalette = [
  AppColors.primaryLight,
  Color(0xFF6CE5A6),
  Color(0xFF9DF0C3),
];

const List<Color> kAchievedDonutPalette = [
  AppColors.mossDark,
  Color(0xFF217450),
];

/// Diagram donat tersegmentasi dengan tipografi tebal & presisi.
class DonutChart extends StatelessWidget {
  final List<DonutSegment> segments;
  final String centerTitle;
  final String centerSubtitle;
  final double size;
  final double strokeWidth;

  const DonutChart({
    super.key,
    required this.segments,
    required this.centerTitle,
    required this.centerSubtitle,
    this.size = 114,
    this.strokeWidth = 13,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _DonutChartPainter(
          segments: segments,
          strokeWidth: strokeWidth,
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(strokeWidth + 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    centerTitle,
                    textAlign: TextAlign.center,
                    style: AppTheme.jakarta(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.w800,
                      fontSize: 19,
                      letterSpacing: -0.4,
                      tabular: true,
                    ),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  centerSubtitle,
                  textAlign: TextAlign.center,
                  style: AppTheme.jakarta(
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  final List<DonutSegment> segments;
  final double strokeWidth;

  const _DonutChartPainter({
    required this.segments,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = AppColors.sageSurface
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    final total = segments.fold<double>(
      0,
      (sum, item) => sum + (item.value > 0 ? item.value : 0),
    );
    if (total <= 0) return;

    const gap = 0.06;
    final activeSegments = segments.where((s) => s.value > 0).toList();
    final effectiveGap = activeSegments.length > 1 ? gap : 0.0;
    var startAngle = -math.pi / 2;

    for (final segment in activeSegments) {
      final rawSweep = (segment.value / total) * (2 * math.pi);
      final sweep = math.max(0.02, rawSweep - effectiveGap);
      final paint = Paint()
        ..color = segment.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += rawSweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.segments != segments ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
