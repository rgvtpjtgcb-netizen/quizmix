import 'package:flutter/material.dart';

class RewardPopup extends StatefulWidget {
  final String text;
  final Color color;
  final IconData icon;

  const RewardPopup({
    super.key,
    required this.text,
    required this.color,
    required this.icon,
  });

  @override
  State<RewardPopup> createState() => _RewardPopupState();
}

class _RewardPopupState extends State<RewardPopup>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  late final Animation<double> opacity;
  late final Animation<double> offset;
  late final Animation<double> scale;

  @override
  void initState() {
    super.initState();

    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: controller, curve: const Interval(0.0, 0.25)),
    );

    offset = Tween<double>(
      begin: 40,
      end: -60,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeOutCubic));

    scale = Tween<double>(
      begin: 0.6,
      end: 1.15,
    ).animate(CurvedAnimation(parent: controller, curve: Curves.elasticOut));

    controller.forward();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          final fade = controller.value < 0.75
              ? opacity.value
              : (1 - controller.value) * 4;

          return Opacity(
            opacity: fade.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, offset.value),
              child: Transform.scale(scale: scale.value, child: child),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(30),
            boxShadow: const [
              BoxShadow(
                blurRadius: 12,
                color: Colors.black26,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(widget.icon, color: widget.color, size: 36),
              const SizedBox(width: 10),
              Text(
                widget.text,
                style: TextStyle(
                  color: widget.color,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  shadows: const [
                    Shadow(
                      blurRadius: 8,
                      color: Colors.black26,
                      offset: Offset(2, 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
