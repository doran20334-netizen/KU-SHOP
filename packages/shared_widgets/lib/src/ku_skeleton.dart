import 'package:flutter/material.dart';
import 'package:ku_design_system/ku_design_system.dart';

/// Smooth pulsing skeleton placeholder for loading states.
class KuSkeletonBox extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const KuSkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = KuRadius.md,
  });

  @override
  State<KuSkeletonBox> createState() => _KuSkeletonBoxState();
}

class _KuSkeletonBoxState extends State<KuSkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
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
      builder: (context, _) {
        final color = Color.lerp(
          const Color(0xFFF1F3F5),
          const Color(0xFFE5E7EB),
          _controller.value,
        );
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(widget.borderRadius),
          ),
        );
      },
    );
  }
}
