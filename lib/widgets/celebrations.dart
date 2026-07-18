import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme.dart';
import 'confetti.dart';

/// Shows the right celebration overlay for a [CelebrationEvent].
Future<void> showCelebration(BuildContext context, CelebrationEvent event) {
  switch (event) {
    case CelebrationEvent.none:
      return Future.value();
    case CelebrationEvent.perfectDay:
      return _show(
        context,
        icon: Icons.star_rounded,
        title: 'Perfect Day!',
        message: 'Every single habit completed today. Unstoppable.',
        color: SFColors.gold,
        fireworks: true,
      );
    case CelebrationEvent.streak7:
      return _show(
        context,
        icon: Icons.local_fire_department_rounded,
        title: '7-Day Streak!',
        message: 'One full week of consistency. This is how it starts.',
        color: SFColors.streakFire,
      );
    case CelebrationEvent.streak30:
      return _show(
        context,
        icon: Icons.bolt_rounded,
        title: '30-Day Streak!',
        message: 'A whole month. This is no longer luck — it\'s who you are.',
        color: SFColors.info,
        fireworks: true,
      );
    case CelebrationEvent.streak100:
      return _show(
        context,
        icon: Icons.workspace_premium_rounded,
        title: '100-DAY STREAK!',
        message: 'Legendary. Very few people ever get here.',
        color: SFColors.gold,
        fireworks: true,
      );
    case CelebrationEvent.challengeComplete:
      return _show(
        context,
        icon: Icons.emoji_events_rounded,
        title: 'Challenge Complete!',
        message: '30 days conquered. You proved you could — because you did.',
        color: SFColors.gold,
        fireworks: true,
      );
  }
}

Future<void> _show(
  BuildContext context, {
  required IconData icon,
  required String title,
  required String message,
  required Color color,
  bool fireworks = false,
}) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: title,
    barrierColor: Colors.black.withOpacity(0.72),
    transitionDuration: const Duration(milliseconds: 350),
    transitionBuilder: (context, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.elasticOut);
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(scale: curved, child: child),
      );
    },
    pageBuilder: (context, _, __) => _CelebrationDialog(
      icon: icon,
      title: title,
      message: message,
      color: color,
      fireworks: fireworks,
    ),
  );
}

class _CelebrationDialog extends StatefulWidget {
  final IconData icon;
  final String title;
  final String message;
  final Color color;
  final bool fireworks;

  const _CelebrationDialog({
    required this.icon,
    required this.title,
    required this.message,
    required this.color,
    required this.fireworks,
  });

  @override
  State<_CelebrationDialog> createState() => _CelebrationDialogState();
}

class _CelebrationDialogState extends State<_CelebrationDialog> {
  int _burst = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() => _burst = 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        if (widget.fireworks) const Positioned.fill(child: Fireworks()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
              decoration: BoxDecoration(
                color: SFColors.cardAlt,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: widget.color.withOpacity(0.5)),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(0.35),
                    blurRadius: 40,
                    spreadRadius: 4,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 140,
                        height: 100,
                        child: ConfettiBurst(
                            burst: _burst, baseColor: widget.color),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.3, end: 1),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.elasticOut,
                        builder: (context, v, child) =>
                            Transform.scale(scale: v, child: child),
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.color.withOpacity(0.16),
                            border: Border.all(
                                color: widget.color.withOpacity(0.5),
                                width: 1.6),
                          ),
                          child:
                              Icon(widget.icon, size: 46, color: widget.color),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: widget.color,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: SFColors.textSecondary, fontSize: 14, height: 1.4),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: widget.color,
                      foregroundColor: Colors.black87,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Keep going',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
