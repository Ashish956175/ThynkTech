import 'package:flutter/material.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';
import 'package:tradeportal_frontend/shared/widgets/glass_components.dart';
import 'dart:ui';

class PredictiveChart extends StatelessWidget {
  final String product;
  final String location;
  final double marketPrice;
  final double suggestedOffer;

  const PredictiveChart({
    super.key,
    required this.product,
    required this.location,
    required this.marketPrice,
    required this.suggestedOffer,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return GlassBox(
      intensity: GlassIntensity.high,
      borderRadius: 24,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AI PROCUREMENT INSIGHTS',
                      style: TextStyle(
                        color: AppTheme.neonBlue,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                _TrendBadge(isUp: true, percentage: '2.4%'),
              ],
            ),
            const SizedBox(height: 24),
            
            // Visual Waveform/Chart Placeholder
            Container(
              height: 150,
              width: double.infinity,
              child: CustomPaint(
                painter: _ChartPainter(
                  color: AppTheme.neonBlue,
                  isDark: isDark,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _StatBadge(
                  label: 'Confidence',
                  value: '94%',
                  color: AppTheme.neonBlue.withAlpha(25),
                ),
                const SizedBox(width: 8),
                _StatBadge(
                  label: 'Volatility',
                  value: 'Low',
                  color: Colors.greenAccent.withAlpha(25),
                ),
                const Spacer(),
                _ChartLegend(label: 'Avg. Market', color: (isDark ? Colors.white : AppTheme.primaryBlue).withAlpha(128)),
                const SizedBox(width: 16),
                _ChartLegend(label: 'AI Forecast', color: AppTheme.neonBlue),
              ],
            ),
            
            const SizedBox(height: 24),
            
            Row(
              children: [
                _PriceMetric(
                  label: 'Market Price',
                  value: '₹${marketPrice.toStringAsFixed(0)}',
                  color: isDark ? Colors.white : AppTheme.primaryBlue,
                ),
                const Spacer(),
                _PriceMetric(
                  label: 'Suggested Offer',
                  value: '₹${suggestedOffer.toStringAsFixed(0)}',
                  color: AppTheme.saffronAccent,
                  isHighlighted: true,
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.neonBlue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.neonBlue.withOpacity(0.1)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 16, color: AppTheme.neonBlue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Predicted price stability in $location hub is HIGH for the next 48 hours.',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendBadge extends StatelessWidget {
  final bool isUp;
  final String percentage;

  const _TrendBadge({required this.isUp, required this.percentage});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (isUp ? Colors.green : Colors.red).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUp ? Icons.north_east : Icons.south_east,
            size: 12,
            color: isUp ? Colors.greenAccent : Colors.redAccent,
          ),
          const SizedBox(width: 4),
          Text(
            percentage,
            style: TextStyle(
              color: isUp ? Colors.greenAccent : Colors.redAccent,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool isHighlighted;

  const _PriceMetric({
    required this.label,
    required this.value,
    required this.color,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
            shadows: isHighlighted ? [
              Shadow(
                color: color.withOpacity(0.5),
                blurRadius: 8,
              )
            ] : null,
          ),
        ),
      ],
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 10,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartLegend extends StatelessWidget {
  final String label;
  final Color color;

  const _ChartLegend({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}

class _ChartPainter extends CustomPainter {
  final Color color;
  final bool isDark;

  _ChartPainter({required this.color, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(0, size.height * 0.7);
    path.quadraticBezierTo(size.width * 0.2, size.height * 0.4, size.width * 0.4, size.height * 0.6);
    path.quadraticBezierTo(size.width * 0.6, size.height * 0.8, size.width * 0.8, size.height * 0.2);
    path.lineTo(size.width, size.height * 0.3);

    // Fade effect underneath
    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withAlpha(51), color.withAlpha(0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
