import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Fondo con luces que se mueven lentamente.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({super.key, required this.child});

  final Widget child;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground>
    with SingleTickerProviderStateMixin {
  late final _controller =
      AnimationController(vsync: this, duration: const Duration(seconds: 24))
        ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(painter: _AuroraPainter(_controller)),
          ),
        ),
        widget.child,
      ]);
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter(this.t) : super(repaint: t);

  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size size) {
    const colors = [Brand.violet, Brand.coral, Brand.aqua];
    for (var i = 0; i < colors.length; i++) {
      final angle = t.value * 2 * pi + i * 2.1;
      final center = Offset(
        size.width * (0.5 + 0.4 * cos(angle)),
        size.height * (0.35 + 0.3 * sin(angle)),
      );
      final radius = size.shortestSide * 0.7;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(colors: [
            colors[i].withValues(alpha: 0.16),
            colors[i].withValues(alpha: 0),
          ]).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => false;
}
