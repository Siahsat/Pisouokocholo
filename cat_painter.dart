import 'dart:math' as math;
import 'package:flutter/material.dart';

class CatPainter extends CustomPainter {
  final String mood; // 'sad' | 'normal' | 'happy'
  final double blink; // 1 = open, 0 = fully closed
  final double tailAngle; // radians, small wag offset
  final Color bowColor;
  final Color bowDark;
  final bool sleeping;

  CatPainter({
    required this.mood,
    required this.blink,
    required this.tailAngle,
    required this.bowColor,
    required this.bowDark,
    this.sleeping = false,
  });

  static const double vbW = 200;
  static const double vbH = 190;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / vbW, size.height / vbH);
    final dx = (size.width - vbW * scale) / 2;
    final dy = (size.height - vbH * scale) / 2;
    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);

    if (mood == 'sad') {
      _drawLying(canvas);
    } else {
      _drawStanding(canvas);
    }

    canvas.restore();
  }

  Offset p(double x, double y) => Offset(x, y);

  void _drawStanding(Canvas canvas) {
    const cream = Color(0xFFFFF6EA);
    const amber = Color(0xFFFAC775);
    const pink = Color(0xFFF4C0D1);
    const dark = Color(0xFF2C2C2A);

    final fillAmber = Paint()..color = amber;
    final fillCream = Paint()..color = cream;
    final fillPink = Paint()..color = pink;
    final fillDark = Paint()..color = dark;

    // tail (wagging)
    canvas.save();
    canvas.translate(158, 122);
    canvas.rotate(tailAngle);
    canvas.translate(-158, -122);
    final tailPaint = Paint()
      ..color = amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17
      ..strokeCap = StrokeCap.round;
    final tailPath = Path()
      ..moveTo(138, 116)
      ..quadraticBezierTo(170, 108, 168, 74)
      ..quadraticBezierTo(167, 62, 156, 60);
    canvas.drawPath(tailPath, tailPaint);
    canvas.drawCircle(const Offset(156, 60), 9, fillCream);
    canvas.restore();

    // body
    canvas.drawOval(Rect.fromCenter(center: p(100, 128), width: 80, height: 54), fillAmber);
    canvas.drawOval(Rect.fromCenter(center: p(100, 140), width: 48, height: 26), fillCream);
    // front paws
    canvas.drawOval(Rect.fromCenter(center: p(72, 150), width: 20, height: 16), fillAmber);
    canvas.drawOval(Rect.fromCenter(center: p(128, 150), width: 20, height: 16), fillAmber);
    canvas.drawOval(Rect.fromCenter(center: p(72, 153), width: 14, height: 8), fillCream);
    canvas.drawOval(Rect.fromCenter(center: p(128, 153), width: 14, height: 8), fillCream);

    // head
    canvas.drawCircle(p(100, 66), 42, fillAmber);
    canvas.drawOval(Rect.fromCenter(center: p(100, 84), width: 44, height: 30), fillCream);

    // ears
    _poly(canvas, [p(68, 40), p(60, 10), p(86, 38)], fillAmber);
    _poly(canvas, [p(132, 40), p(140, 10), p(114, 38)], fillAmber);
    _poly(canvas, [p(71, 36), p(67, 20), p(81, 34)], fillPink);
    _poly(canvas, [p(129, 36), p(133, 20), p(119, 34)], fillPink);

    // blush
    final blush = Paint()..color = pink.withOpacity(0.6);
    canvas.drawCircle(p(68, 72), 9, blush);
    canvas.drawCircle(p(132, 72), 9, blush);

    // eyes (with blink)
    final eyeH = 16 * blink.clamp(0.08, 1.0);
    canvas.drawOval(Rect.fromCenter(center: p(82, 68), width: 26, height: eyeH * 2), fillDark);
    canvas.drawOval(Rect.fromCenter(center: p(118, 68), width: 26, height: eyeH * 2), fillDark);
    if (blink > 0.4) {
      canvas.drawCircle(p(86, 60), 4.4, Paint()..color = Colors.white);
      canvas.drawCircle(p(122, 60), 4.4, Paint()..color = Colors.white);
      canvas.drawCircle(p(78, 74), 2.4, Paint()..color = Colors.white.withOpacity(0.9));
      canvas.drawCircle(p(114, 74), 2.4, Paint()..color = Colors.white.withOpacity(0.9));
    }

    // mouth
    final mouthPaint = Paint()
      ..color = dark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final mouthPath = Path();
    if (mood == 'happy') {
      mouthPath.moveTo(87, 86);
      mouthPath.quadraticBezierTo(100, 99, 113, 86);
    } else {
      mouthPath.moveTo(91, 88);
      mouthPath.quadraticBezierTo(100, 92, 109, 88);
    }
    canvas.drawPath(mouthPath, mouthPaint);

    // nose
    _poly(canvas, [p(100, 85), p(96, 89), p(104, 89)],
        Paint()..color = const Color(0xFFD4537E));

    // whiskers
    final whiskerPaint = Paint()
      ..color = dark
      ..strokeWidth = 1.2;
    canvas.drawLine(p(70, 86), p(46, 82), whiskerPaint);
    canvas.drawLine(p(70, 90), p(46, 92), whiskerPaint);
    canvas.drawLine(p(130, 86), p(154, 82), whiskerPaint);
    canvas.drawLine(p(130, 90), p(154, 92), whiskerPaint);

    // flower (only when happy)
    if (mood == 'happy') {
      _drawFlower(canvas, p(99, 104));
    }

    // bow
    _poly(canvas, [p(100, 118), p(84, 109), p(84, 127)], Paint()..color = bowColor);
    _poly(canvas, [p(100, 118), p(116, 109), p(116, 127)], Paint()..color = bowColor);
    canvas.drawCircle(p(100, 118), 6, Paint()..color = bowDark);
  }

  void _drawFlower(Canvas canvas, Offset center) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    final stemPaint = Paint()
      ..color = const Color(0xFF3B6D11)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(0, 0), const Offset(0, 36), stemPaint);
    canvas.drawCircle(const Offset(0, -6), 10, Paint()..color = const Color(0xFF993556));
    canvas.drawCircle(const Offset(-8, 0), 8, Paint()..color = const Color(0xFFD4537E));
    canvas.drawCircle(const Offset(8, 0), 8, Paint()..color = const Color(0xFFD4537E));
    canvas.drawCircle(const Offset(0, 6), 8, Paint()..color = const Color(0xFFD85A30));
    canvas.drawCircle(const Offset(0, -2), 4, Paint()..color = const Color(0xFFEF9F27));
    canvas.restore();
  }

  void _drawLying(Canvas canvas) {
    const cream = Color(0xFFFFF6EA);
    const amber = Color(0xFFFAC775);
    const dark = Color(0xFF2C2C2A);
    final fillAmber = Paint()..color = amber;
    final fillCream = Paint()..color = cream;

    final tailPaint = Paint()
      ..color = amber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    final tailPath = Path()
      ..moveTo(105, 148)
      ..quadraticBezierTo(150, 136, 152, 152);
    canvas.drawPath(tailPath, tailPaint);

    canvas.drawOval(Rect.fromCenter(center: p(100, 150), width: 120, height: 40), fillAmber);
    canvas.drawOval(Rect.fromCenter(center: p(100, 158), width: 80, height: 18), fillCream);
    canvas.drawCircle(p(55, 138), 30, fillAmber);
    canvas.drawOval(Rect.fromCenter(center: p(55, 148), width: 34, height: 22), fillCream);

    _poly(canvas, [p(38, 118), p(32, 96), p(51, 116)], fillAmber);
    _poly(canvas, [p(75, 118), p(81, 96), p(62, 116)], fillAmber);

    final linePaint = Paint()
      ..color = dark
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(p(43, 135), p(51, 139), linePaint);
    canvas.drawLine(p(66, 135), p(58, 139), linePaint);

    final mouthPaint = Paint()
      ..color = dark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final mouthPath = Path()
      ..moveTo(45, 152)
      ..quadraticBezierTo(55, 148, 62, 152);
    canvas.drawPath(mouthPath, mouthPaint);

    canvas.drawCircle(p(48, 147), 1.8, Paint()..color = const Color(0xFF85B7EB).withOpacity(0.85));
    canvas.drawCircle(p(63, 147), 1.8, Paint()..color = const Color(0xFF85B7EB).withOpacity(0.6));
  }

  void _poly(Canvas canvas, List<Offset> pts, Paint paint) {
    final path = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (final pt in pts.skip(1)) {
      path.lineTo(pt.dx, pt.dy);
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CatPainter oldDelegate) {
    return oldDelegate.mood != mood ||
        oldDelegate.blink != blink ||
        oldDelegate.tailAngle != tailAngle ||
        oldDelegate.bowColor != bowColor ||
        oldDelegate.sleeping != sleeping;
  }
}
