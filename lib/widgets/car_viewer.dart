import 'package:flutter/material.dart';

import '../models/car.dart';
import '../theme/app_theme.dart';

/// Offline 360° turntable from the bundled Ferrari 458 Italia material variants.
/// Base mesh by vicent091036, CC BY 4.0; materials and studio renders modified.
/// This is frame-based interaction, not a real-time 3D engine or an API.
class CarViewer extends StatefulWidget {
  const CarViewer({super.key, required this.car});
  final Car car;

  @override
  State<CarViewer> createState() => _CarViewerState();
}

class _CarViewerState extends State<CarViewer> {
  int _frame = 0;
  double _dragRemainder = 0;
  static const double _pixelsPerFrame = 13;
  bool _preloadScheduled = false;
  int _preloadGeneration = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _schedulePreload();
  }

  @override
  void didUpdateWidget(covariant CarViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.car.id != widget.car.id) {
      _frame = 0;
      _dragRemainder = 0;
      _schedulePreload();
    }
  }

  ImageProvider _image(Car car, int frame) => ResizeImage.resizeIfNeeded(
    1200, null, AssetImage(car.frameAsset(frame)),
  );

  // Warm the nearby frames after rendering; cache size remains bounded by
  // Flutter's normal image cache. No timer and no animation when idle.
  void _schedulePreload() {
    _preloadGeneration++;
    if (_preloadScheduled) return;
    _preloadScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _preloadScheduled = false;
      if (!mounted) return;
      final car = widget.car;
      final frame = _frame;
      final generation = _preloadGeneration;
      for (final offset in [1, -1, 2, -2, 3, -3]) {
        if (!mounted || widget.car.id != car.id || generation != _preloadGeneration) return;
        await precacheImage(_image(car, frame + offset), context,
            onError: (exception, stackTrace) {});
      }
    });
  }

  void _rotate(int steps) {
    if (steps == 0) return;
    setState(() => _frame = (_frame + steps) % Car.frameCount);
    _schedulePreload();
  }

  void _onDrag(DragUpdateDetails details) {
    _dragRemainder -= details.delta.dx;
    final steps = (_dragRemainder / _pixelsPerFrame).truncate();
    if (steps != 0) {
      _dragRemainder -= steps * _pixelsPerFrame;
      _rotate(steps);
    }
  }

  @override
  Widget build(BuildContext context) {
    final car = widget.car;
    final angle = _frame * 15;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // A horizontal drag rotates the model; vertical drags still scroll the page.
        Semantics(
          label: 'Tampilan 3D 360 derajat ${car.displayName}',
          value: '$angle derajat',
          onIncrease: () => _rotate(1),
          onDecrease: () => _rotate(-1),
          child: GestureDetector(
            key: const ValueKey('car-360-gesture'),
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) => _dragRemainder = 0,
            onHorizontalDragUpdate: _onDrag,
            child: AspectRatio(
              aspectRatio: 2.06,
              child: Stack(
                fit: StackFit.expand,
                alignment: Alignment.center,
                children: [
                  CustomPaint(painter: _StagePainter(car.color)),
                  Align(
                    alignment: const Alignment(0, -.50),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ExcludeSemantics(child: Text(car.code, style: TextStyle(
                        fontSize: 96, fontWeight: FontWeight.w900,
                        color: car.color.withAlpha(24), letterSpacing: -6,
                      ))),
                    ),
                  ),
                  Transform.scale(
                    scale: 1.10,
                    child: Image(
                      key: ValueKey('view-${car.id}'),
                      image: _image(car, _frame),
                      fit: BoxFit.cover,
                      gaplessPlayback: true,
                      filterQuality: FilterQuality.medium,
                      excludeFromSemantics: true,
                      errorBuilder: (_, __, ___) => const Center(
                        child: Icon(Icons.directions_car_outlined, size: 64),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(
            children: [
              _RotateButton(
                key: const ValueKey('rotate-left'),
                tooltip: 'Putar ke kiri 15 derajat',
                icon: Icons.chevron_left_rounded,
                onPressed: () => _rotate(-1),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.threesixty_rounded, color: car.color, size: 20),
                        const SizedBox(width: 5),
                        Flexible(child: Text('$angle° / 360°',
                          key: const ValueKey('rotation-angle'),
                          maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12,
                            fontWeight: FontWeight.w700, color: VeloceTheme.text),
                        )),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: (_frame + 1) / Car.frameCount,
                        backgroundColor: Colors.white.withAlpha(25),
                        color: car.color,
                        minHeight: 2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text('Geser untuk memutar',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 10, color: VeloceTheme.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _RotateButton(
                key: const ValueKey('rotate-right'),
                tooltip: 'Putar ke kanan 15 derajat',
                icon: Icons.chevron_right_rounded,
                onPressed: () => _rotate(1),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RotateButton extends StatelessWidget {
  const _RotateButton({super.key, required this.tooltip, required this.icon, required this.onPressed});
  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 23),
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withAlpha(13),
        foregroundColor: VeloceTheme.text,
        minimumSize: const Size(44, 44),
        side: BorderSide(color: Colors.white.withAlpha(26)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _StagePainter extends CustomPainter {
  const _StagePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * .5, size.height * .79);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8
      ..color = color.withAlpha(43);
    for (var i = 0; i < 3; i++) {
      canvas.drawOval(Rect.fromCenter(
        center: center,
        width: size.width * (.72 + i * .105),
        height: size.height * (.16 + i * .045),
      ), ringPaint);
    }
    final line = Paint()..color = Colors.white.withAlpha(11)..strokeWidth = .7;
    for (var i = -3; i <= 3; i++) {
      canvas.drawLine(Offset(size.width * .5 + i * 11, size.height * .68),
        Offset(size.width * .5 + i * size.width * .13, size.height), line);
    }
  }

  @override
  bool shouldRepaint(covariant _StagePainter oldDelegate) => oldDelegate.color != color;
}
