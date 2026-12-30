import 'package:flutter/material.dart';
import 'package:ku_design_system/ku_design_system.dart';

class KuStatusChip extends StatelessWidget {
  final String label;
  final Color textColor;
  final Color backgroundColor;

  const KuStatusChip({
    super.key,
    required this.label,
    required this.textColor,
    required this.backgroundColor,
  });

  factory KuStatusChip.success(String label) => KuStatusChip(
        label: label,
        textColor: KuColors.success,
        backgroundColor: KuColors.successSoft,
      );

  factory KuStatusChip.warning(String label) => KuStatusChip(
        label: label,
        textColor: KuColors.warning,
        backgroundColor: KuColors.warningSoft,
      );

  factory KuStatusChip.danger(String label) => KuStatusChip(
        label: label,
        textColor: KuColors.danger,
        backgroundColor: KuColors.dangerSoft,
      );

  factory KuStatusChip.accent(String label) => KuStatusChip(
        label: label,
        textColor: KuColors.accent,
        backgroundColor: KuColors.accentSoft,
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(KuRadius.pill),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: textColor,
        ),
      ),
    );
  }
}
