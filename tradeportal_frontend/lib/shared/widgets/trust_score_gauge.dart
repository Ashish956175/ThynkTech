import 'dart:math';
import 'package:flutter/material.dart';
import 'package:tradeportal_frontend/core/theme/app_theme.dart';

class TrustScoreGauge extends StatefulWidget {
  final double score;
  final double size;

  const TrustScoreGauge({
    super.key,
    required this.score,
    this.size = 120,
  });

  @override
  State<TrustScoreGauge> createState() => _TrustScoreGaugeState();
}

class _TrustScoreGaugeState extends State<TrustScoreGauge> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: widget.score).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double strokeWidth = widget.size * 0.08;
    double scoreFontSize = widget.size * 0.3;
    double labelFontSize = widget.size * 0.12;

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _GaugePainter(
                  value: _animation.value,
                  isDark: Theme.of(context).brightness == Brightness.dark,
                  strokeWidth: strokeWidth,
                ),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _animation.value.toInt().toString(),
                  style: TextStyle(
                        fontSize: scoreFontSize,
                        fontWeight: FontWeight.bold,
                        color: _getColor(_animation.value),
                      ),
                ),
                if (widget.size > 50)
                  Text(
                    'TRUST',
                    style: TextStyle(
                          fontSize: labelFontSize,
                          letterSpacing: 2,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }

  Color _getColor(double value) {
    if (value < 40) return Colors.red;
    if (value < 75) return Colors.orange;
    return Colors.green;
  }
}

class _GaugePainter extends CustomPainter {
  final double value;
  final bool isDark;
  final double strokeWidth;

  _GaugePainter({
    required this.value, 
    required this.isDark,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);

    // Track
    final trackPaint = Paint()
      ..color = (isDark ? Colors.white : Colors.black).withOpacity(0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Progress Arc
    final progressPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Colors.red,
          Colors.orange,
          Colors.green,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const startAngle = pi * 0.75;
    const sweepAngle = pi * 1.5;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      startAngle,
      (value / 100) * sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
