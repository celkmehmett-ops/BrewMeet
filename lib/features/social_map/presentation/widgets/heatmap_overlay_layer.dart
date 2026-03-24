import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class HeatmapOverlayLayer extends StatelessWidget {
  const HeatmapOverlayLayer({super.key});

  static const List<_HeatmapSpot> _spots = [
    _HeatmapSpot(
      leftFactor: 0.18,
      topFactor: 0.18,
      radiusFactor: 0.17,
      color: AppTheme.neonPurple,
    ),
    _HeatmapSpot(
      leftFactor: 0.56,
      topFactor: 0.28,
      radiusFactor: 0.14,
      color: AppTheme.neonOrange,
    ),
    _HeatmapSpot(
      leftFactor: 0.34,
      topFactor: 0.52,
      radiusFactor: 0.21,
      color: Color(0xFFB66BFF),
    ),
    _HeatmapSpot(
      leftFactor: 0.66,
      topFactor: 0.62,
      radiusFactor: 0.16,
      color: Color(0xFFFF7A45),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox.expand(
          child: CustomPaint(
            painter: _HeatmapPainter(spots: _spots),
          ),
        ),
      ),
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  const _HeatmapPainter({required this.spots});

  final List<_HeatmapSpot> spots;

  @override
  void paint(Canvas canvas, Size size) {
    for (final spot in spots) {
      final center = Offset(size.width * spot.leftFactor, size.height * spot.topFactor);
      final radius = size.width * spot.radiusFactor;

      final corePaint = Paint()
        ..shader = RadialGradient(
          colors: [
            spot.color.withValues(alpha: 0.30),
            spot.color.withValues(alpha: 0.16),
            spot.color.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.48, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: radius));

      canvas.drawCircle(center, radius, corePaint);

      final glowPaint = Paint()
        ..color = spot.color.withValues(alpha: 0.08)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.20);

      canvas.drawCircle(center, radius * 0.74, glowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HeatmapPainter oldDelegate) {
    return false;
  }
}

class _HeatmapSpot {
  const _HeatmapSpot({
    required this.leftFactor,
    required this.topFactor,
    required this.radiusFactor,
    required this.color,
  });

  final double leftFactor;
  final double topFactor;
  final double radiusFactor;
  final Color color;
}
