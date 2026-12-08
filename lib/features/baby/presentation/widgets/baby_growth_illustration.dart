import 'package:material_ui/material_ui.dart';

/// A decorative, symbolic illustration that changes across broad pregnancy
/// stages. It is intentionally not anatomically exact or drawn to scale.
class BabyGrowthIllustration extends StatelessWidget {
  const BabyGrowthIllustration({super.key, required this.week});

  final int week;

  @override
  Widget build(BuildContext context) {
    final safeWeek = week.clamp(1, 40).toInt();
    final stage = safeWeek <= 2
        ? 0
        : safeWeek <= 8
        ? 1
        : safeWeek <= 13
        ? 2
        : safeWeek <= 27
        ? 3
        : 4;

    return Semantics(
      image: true,
      label: 'সপ্তাহ $safeWeek-এর জন্য প্রতীকী শিশুর বিকাশের চিত্র',
      child: SizedBox(
        height: 210,
        width: double.infinity,
        child: CustomPaint(
          painter: _BabyGrowthPainter(stage: stage, week: safeWeek),
        ),
      ),
    );
  }
}

class _BabyGrowthPainter extends CustomPainter {
  const _BabyGrowthPainter({required this.stage, required this.week});

  final int stage;
  final int week;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final backgroundPaint = Paint()..color = const Color(0xFFFFE9EF);
    canvas.drawCircle(center, 91, backgroundPaint);

    final wombPaint = Paint()
      ..color = const Color(0xFFEFA8B9).withValues(alpha: 0.42)
      ..style = PaintingStyle.fill;
    final wombRect = Rect.fromCenter(
      center: center.translate(0, 4),
      width: 112,
      height: 150,
    );
    canvas.drawOval(wombRect, wombPaint);

    final outlinePaint = Paint()
      ..color = const Color(0xFFD889A2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawOval(wombRect, outlinePaint);

    if (stage == 0) {
      _drawPreconceptionMark(canvas, center);
    } else if (stage == 1) {
      _drawEarlyEmbryo(canvas, center, week);
    } else {
      _drawFetus(canvas, center, week);
    }

    final sparklePaint = Paint()..color = const Color(0xFFE9A2B7);
    canvas.drawCircle(center.translate(-76, -65), 4, sparklePaint);
    canvas.drawCircle(center.translate(78, 42), 3, sparklePaint);
    canvas.drawCircle(center.translate(67, -72), 2.5, sparklePaint);
  }

  void _drawPreconceptionMark(Canvas canvas, Offset center) {
    final paint = Paint()..color = const Color(0xFFB68ACB);
    canvas.drawCircle(center.translate(-10, 0), 8, paint);
    canvas.drawCircle(center.translate(10, 0), 8, paint);
    canvas.drawCircle(center.translate(0, -13), 7, paint);
    canvas.drawCircle(center.translate(0, 13), 7, paint);
  }

  void _drawEarlyEmbryo(Canvas canvas, Offset center, int week) {
    final scale = 0.35 + ((week - 3) / 5) * 0.18;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.translate(-center.dx, -center.dy);
    final embryoPaint = Paint()..color = const Color(0xFFB97891);
    final path = Path()
      ..moveTo(center.dx - 10, center.dy - 23)
      ..cubicTo(
        center.dx + 15,
        center.dy - 30,
        center.dx + 22,
        center.dy + 1,
        center.dx + 5,
        center.dy + 20,
      )
      ..cubicTo(
        center.dx - 5,
        center.dy + 31,
        center.dx - 22,
        center.dy + 12,
        center.dx - 10,
        center.dy - 23,
      )
      ..close();
    canvas.drawPath(path, embryoPaint);
    canvas.drawCircle(
      center.translate(3, -13),
      3,
      Paint()..color = const Color(0xFFFFDCE6),
    );
    canvas.restore();
  }

  void _drawFetus(Canvas canvas, Offset center, int week) {
    final scale = 0.28 + ((week - 3) / 37) * 0.72;
    canvas.save();
    canvas.translate(center.dx, center.dy + 3);
    canvas.scale(scale);

    final skin = Paint()..color = const Color(0xFFB97891);
    final highlight = Paint()..color = const Color(0xFFD99BAE);

    // Head and curled torso are deliberately simplified shapes.
    canvas.drawCircle(const Offset(-18, -34), 23, skin);
    final torso = Path()
      ..moveTo(-5, -18)
      ..cubicTo(31, -16, 39, 19, 15, 40)
      ..cubicTo(-5, 58, -35, 42, -30, 17)
      ..cubicTo(-27, 1, -18, -10, -5, -18)
      ..close();
    canvas.drawPath(torso, skin);

    final arm = Path()
      ..moveTo(-4, -6)
      ..quadraticBezierTo(15, 0, 6, 15)
      ..quadraticBezierTo(-1, 21, -9, 12);
    canvas.drawPath(
      arm,
      Paint()
        ..color = const Color(0xFFFFDDE6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );

    final leg = Path()
      ..moveTo(7, 35)
      ..quadraticBezierTo(28, 45, 18, 57)
      ..moveTo(-12, 35)
      ..quadraticBezierTo(-29, 48, -18, 56);
    canvas.drawPath(
      leg,
      Paint()
        ..color = const Color(0xFFFFDDE6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(-24, -40), 4, highlight);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _BabyGrowthPainter oldDelegate) =>
      oldDelegate.stage != stage || oldDelegate.week != week;
}
