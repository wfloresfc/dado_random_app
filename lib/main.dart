import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color.fromARGB(255, 161, 53, 53), // gris claro detrás del dado
        brightness: Brightness.light, // fuerza modo claro
      ),
      home: const FullscreenDie(),
    );
  }
}

class FullscreenDie extends StatefulWidget {
  const FullscreenDie({super.key});
  @override
  State<FullscreenDie> createState() => _FullscreenDieState();
}

class _FullscreenDieState extends State<FullscreenDie> {
  final _rng = Random();
  int _value = 3;
  bool _rolling = false;
  Timer? _timer;

  void _rollAnimated() {
    if (_rolling) return;
    _rolling = true;
    int ticks = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 70), (t) {
      setState(() => _value = _rng.nextInt(6) + 1);
      if (++ticks >= 12) {
        t.cancel();
        _rolling = false;
        HapticFeedback.mediumImpact();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _rollAnimated,
      child: LayoutBuilder(
        builder: (context, c) {
          final double padding = 24;
          final double width = c.maxWidth - padding * 2;
          final double height = c.maxHeight - padding * 2;
          final double size = min(width, height);

          return Center(
            child: AnimatedScale(
              duration: const Duration(milliseconds: 120),
              scale: _rolling ? 1.03 : 1.0,
              child: SizedBox(
                width: size,
                height: size,
                child: CustomPaint(
                  painter: _DiePainter(value: _value),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DiePainter extends CustomPainter {
  final int value;
  _DiePainter({required this.value});

  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromLTWH(0, 0, size.width, size.height);
    final radius = size.width * 0.08;

    // ficha estilo dominó con fondo verde suave
    final tilePaint = Paint()..color = const Color(0xFFB6E2B6); // verde pastel
    final border = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.045
      ..color = const Color(0xFF231F20); // borde negro

    canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)), tilePaint);
    canvas.drawRRect(RRect.fromRectAndRadius(r, Radius.circular(radius)), border);

    // puntos negros
    final pipPaint = Paint()..color = const Color(0xFF231F20);
    final pipRadius = size.width * 0.055;

    Offset cell(int cx, int cy) {
      final gap = size.width / 4.0;
      return Offset(gap * (cx + 1), gap * (cy + 1));
    }

    List<Offset> positions;
    switch (value) {
      case 1:
        positions = [cell(1, 1)];
        break;
      case 2:
        positions = [cell(0, 0), cell(2, 2)];
        break;
      case 3:
        positions = [cell(0, 0), cell(1, 1), cell(2, 2)];
        break;
      case 4:
        positions = [cell(0, 0), cell(2, 0), cell(0, 2), cell(2, 2)];
        break;
      case 5:
        positions = [cell(0, 0), cell(2, 0), cell(1, 1), cell(0, 2), cell(2, 2)];
        break;
      default: // 6
        positions = [cell(0, 0), cell(2, 0), cell(0, 1), cell(2, 1), cell(0, 2), cell(2, 2)];
        break;
    }

    for (final p in positions) {
      canvas.drawCircle(p, pipRadius, pipPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DiePainter oldDelegate) => oldDelegate.value != value;
}
