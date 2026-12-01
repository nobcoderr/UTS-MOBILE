import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Original wordmark and emblem; no third-party automotive logo.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: const Color(0xFF26191C),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: const Color(0xFF5D3034)),
          ),
          alignment: Alignment.center,
          child: const CustomPaint(
            painter: _VeloceEmblem(), size: Size(24, 24),
          ),
        ),
        const SizedBox(width: 10),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('VELOCE.', style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.w800,
              letterSpacing: 2.2, height: 1.05, color: VeloceTheme.text,
            )),
            SizedBox(height: 4),
            Text('MOTOR GALLERY', style: TextStyle(
              fontSize: 9, letterSpacing: 1.4,
              fontWeight: FontWeight.w600, color: VeloceTheme.muted,
            )),
          ],
        ),
      ],
    );
  }
}

class _VeloceEmblem extends CustomPainter {
  const _VeloceEmblem();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 24;
    final sy = size.height / 24;
    canvas.save();
    canvas.scale(sx, sy);
    final p = Paint()..color = VeloceTheme.primary;
    final first = Path()
      ..moveTo(1, 5)..lineTo(7, 5)..lineTo(12, 16)
      ..lineTo(10, 21)..close();
    final second = Path()
      ..moveTo(17, 3)..lineTo(23, 3)..lineTo(13, 21)
      ..lineTo(10, 21)..close();
    canvas.drawPath(first, p);
    canvas.drawPath(second, p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
