import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

/// Lightweight confetti burst rendered with a CustomPainter.
/// Increment [burst] to fire a new burst of particles.
class ConfettiBurst extends StatefulWidget {
  final int burst;
  final Color? baseColor;
  final int particleCount;

  const ConfettiBurst({
    super.key,
    required this.burst,
    this.baseColor,
    this.particleCount = 14,
  });

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _Particle {
  final double angle;
  final double speed;
  final double size;
  final Color color;
  final double spin;
  final bool isCircle;

  _Particle(math.Random rng, Color? base)
      : angle = rng.nextDouble() * 2 * math.pi,
        speed = 60 + rng.nextDouble() * 120,
        size = 4 + rng.nextDouble() * 5,
        spin = (rng.nextDouble() - 0.5) * 10,
        isCircle = rng.nextBool(),
        color = (base != null && rng.nextBool())
            ? base
            : SFColors
                .habitPalette[rng.nextInt(SFColors.habitPalette.length)];
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 800));
  List<_Particle> _particles = [];

  @override
  void didUpdateWidget(ConfettiBurst old) {
    super.didUpdateWidget(old);
    if (widget.burst != old.burst && widget.burst > 0) {
      final rng = math.Random(widget.burst * 7919);
      _particles = List.generate(
          widget.particleCount, (_) => _Particle(rng, widget.baseColor));
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.isDismissed || _particles.isEmpty) {
            return const SizedBox.expand();
          }
          return CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(_particles, _controller.value),
          );
        },
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final List<_Particle> particles;
  final double t;

  _ConfettiPainter(this.particles, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint();
    for (final p in particles) {
      final dist = p.speed * Curves.decelerate.transform(t);
      final gravity = 60 * t * t;
      final pos = center +
          Offset(math.cos(p.angle) * dist, math.sin(p.angle) * dist + gravity);
      paint.color = p.color.withOpacity((1 - t).clamp(0.0, 1.0));
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.spin * t);
      if (p.isCircle) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(
                  center: Offset.zero, width: p.size, height: p.size * 0.6),
              const Radius.circular(1.5)),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) =>
      old.t != t || old.particles != particles;
}

/// Full-screen fireworks used for challenge completions & milestones.
class Fireworks extends StatefulWidget {
  const Fireworks({super.key});

  @override
  State<Fireworks> createState() => _FireworksState();
}

class _FireworksState extends State<Fireworks>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 2200))
    ..repeat();
  final _rng = math.Random(42);
  late final List<_Rocket> _rockets = List.generate(
      5,
      (i) => _Rocket(
            delay: i * 0.18,
            x: 0.15 + _rng.nextDouble() * 0.7,
            y: 0.15 + _rng.nextDouble() * 0.35,
            color: SFColors.habitPalette[i * 2 % SFColors.habitPalette.length],
          ));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: _FireworksPainter(_rockets, _controller.value),
        ),
      ),
    );
  }
}

class _Rocket {
  final double delay;
  final double x;
  final double y;
  final Color color;
  _Rocket({required this.delay, required this.x, required this.y, required this.color});
}

class _FireworksPainter extends CustomPainter {
  final List<_Rocket> rockets;
  final double t;
  _FireworksPainter(this.rockets, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (final r in rockets) {
      var local = (t - r.delay) % 1.0;
      if (local < 0) local += 1.0;
      final center = Offset(size.width * r.x, size.height * r.y);
      const rays = 12;
      for (var i = 0; i < rays; i++) {
        final angle = i * 2 * math.pi / rays;
        final dist = 70 * Curves.decelerate.transform(local);
        final fade = (1 - local).clamp(0.0, 1.0);
        paint
          ..color = r.color.withOpacity(fade)
          ..strokeWidth = 3 * fade;
        final from = center +
            Offset(math.cos(angle), math.sin(angle)) * (dist * 0.6);
        final to = center +
            Offset(math.cos(angle), math.sin(angle)) * dist;
        canvas.drawLine(from, to, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_FireworksPainter old) => old.t != t;
}
