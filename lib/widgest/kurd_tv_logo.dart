import 'package:flutter/material.dart';

class KurdTvLogo extends StatelessWidget {
  final double size;
  final bool showTitle;

  const KurdTvLogo({
    super.key,
    this.size = 38,
    this.showTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _TvLogoPainter(),
          ),
        ),
        if (showTitle) ...[
          const SizedBox(width: 10),
          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
              children: [
                TextSpan(
                  text: 'Kurd',
                  style: TextStyle(color: Colors.white),
                ),
                TextSpan(
                  text: 'Xtream',
                  style: TextStyle(color: Color(0xFF00E5FF)),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _TvLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final antennaPaint = Paint()
      ..color = const Color(0xFF00E5FF)
      ..strokeWidth = w * 0.065
      ..strokeCap = StrokeCap.round;

    // Left & Right TV Antennas
    canvas.drawLine(
      Offset(w * 0.32, h * 0.08),
      Offset(w * 0.48, h * 0.26),
      antennaPaint,
    );
    canvas.drawLine(
      Offset(w * 0.68, h * 0.08),
      Offset(w * 0.52, h * 0.26),
      antennaPaint,
    );

    // TV Outer Body Gradient
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.26, w * 0.84, h * 0.62),
      Radius.circular(w * 0.16),
    );
    final bodyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF00E5FF), Color(0xFF2979FF)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bodyRect.outerRect);
    canvas.drawRRect(bodyRect, bodyPaint);

    // Inner Dark Screen
    final screenRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.16, h * 0.34, w * 0.68, h * 0.46),
      Radius.circular(w * 0.10),
    );
    canvas.drawRRect(
      screenRect,
      Paint()..color = const Color(0xFF0B0F19),
    );

    // Play Triangle Inside Screen
    final playPath = Path()
      ..moveTo(w * 0.43, h * 0.46)
      ..lineTo(w * 0.43, h * 0.68)
      ..lineTo(w * 0.62, h * 0.57)
      ..close();
    canvas.drawPath(
      playPath,
      Paint()..color = const Color(0xFFFFD600),
    );

    // TV Stand Feet
    canvas.drawLine(
      Offset(w * 0.28, h * 0.88),
      Offset(w * 0.22, h * 0.96),
      antennaPaint,
    );
    canvas.drawLine(
      Offset(w * 0.72, h * 0.88),
      Offset(w * 0.78, h * 0.96),
      antennaPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
