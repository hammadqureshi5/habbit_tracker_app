import 'package:flutter/material.dart';

import '../theme.dart';

/// Staggered entrance: fades + slides a child in after [delayMs].
class Entrance extends StatefulWidget {
  final Widget child;
  final int delayMs;

  const Entrance({super.key, required this.child, this.delayMs = 0});

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 350));

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
      child: SlideTransition(
        position: Tween<Offset>(
                begin: const Offset(0, 0.08), end: Offset.zero)
            .animate(CurvedAnimation(
                parent: _controller, curve: Curves.easeOutCubic)),
        child: widget.child,
      ),
    );
  }
}

/// Pulsing glow used behind streak flames and highlights.
class PulseGlow extends StatefulWidget {
  final Widget child;
  final Color color;
  final bool active;

  const PulseGlow(
      {super.key, required this.child, required this.color, this.active = true});

  @override
  State<PulseGlow> createState() => _PulseGlowState();
}

class _PulseGlowState extends State<PulseGlow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    if (widget.active) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(PulseGlow old) {
    super.didUpdateWidget(old);
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat(reverse: true);
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: widget.color
                  .withOpacity(0.15 + 0.35 * _controller.value),
              blurRadius: 10 + 10 * _controller.value,
              spreadRadius: 1 + 2 * _controller.value,
            ),
          ],
        ),
        child: child,
      ),
      child: widget.child,
    );
  }
}

/// Circular progress ring with rounded cap, animates value changes.
class ProgressRing extends StatelessWidget {
  final double value; // 0..1
  final double size;
  final double stroke;
  final Color color;
  final Widget? center;

  const ProgressRing({
    super.key,
    required this.value,
    this.size = 44,
    this.stroke = 4,
    required this.color,
    this.center,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: Size.square(size),
              painter: _RingPainter(v, color, stroke),
            ),
            if (center != null) center!,
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  final Color color;
  final double stroke;
  _RingPainter(this.value, this.color, this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inner = rect.deflate(stroke / 2);
    final bg = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color.withOpacity(0.15);
    canvas.drawArc(inner, 0, 6.28318, false, bg);
    if (value > 0) {
      final fg = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: -1.5708,
          endAngle: 4.71239,
          colors: [color.withOpacity(0.7), color],
          transform: const GradientRotation(-1.5708),
        ).createShader(rect);
      canvas.drawArc(inner, -1.5708, 6.28318 * value, false, fg);
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color;
}

/// Small flame + streak number, glowing when the streak is alive.
class StreakFlame extends StatelessWidget {
  final int streak;
  final double fontSize;

  const StreakFlame({super.key, required this.streak, this.fontSize = 12});

  @override
  Widget build(BuildContext context) {
    final active = streak > 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.local_fire_department_rounded,
            size: fontSize + 4,
            color: active
                ? SFColors.streakFire
                : SFColors.textSecondary.withOpacity(0.6)),
        const SizedBox(width: 3),
        Text(
          '$streak',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: active ? SFColors.streakFire : SFColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Animated horizontal completion bar (used in Week view header).
class LiquidBar extends StatelessWidget {
  final double value; // 0..1
  final Color color;
  final double height;

  const LiquidBar(
      {super.key, required this.value, required this.color, this.height = 10});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Stack(
        children: [
          Container(height: height, color: color.withOpacity(0.12)),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => FractionallySizedBox(
              widthFactor: v,
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withOpacity(0.75), color],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
