import 'package:flutter/material.dart';
import 'ku_colors.dart';
import 'ku_tokens.dart';

/// Minimalist luxury brand mark for KU SHOP (Charcoal monogram + Elegant Orange accent).
class KuBrandMark extends StatelessWidget {
  final double height;
  final String? badgeLabel;
  final bool inverted;

  const KuBrandMark({
    super.key,
    this.height = 36,
    this.badgeLabel,
    this.inverted = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = inverted ? KuColors.white : KuColors.charcoal;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: height,
            height: height,
            decoration: BoxDecoration(
              color: inverted ? KuColors.accent : KuColors.charcoal,
              borderRadius: BorderRadius.circular(height * 0.28),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Text(
                  'K',
                  style: TextStyle(
                    color: KuColors.white,
                    fontSize: height * 0.56,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
                Positioned(
                  bottom: height * 0.16,
                  right: height * 0.16,
                  child: Container(
                    width: height * 0.18,
                    height: height * 0.18,
                    decoration: BoxDecoration(
                      color: inverted ? KuColors.white : KuColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: height * 0.26),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'KU',
                    style: TextStyle(
                      fontSize: height * 0.54,
                      fontWeight: FontWeight.w900,
                      color: textColor,
                      letterSpacing: 1.0,
                      height: 1,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'SHOP',
                    style: TextStyle(
                      fontSize: height * 0.54,
                      fontWeight: FontWeight.w400,
                      color: KuColors.accent,
                      letterSpacing: 1.4,
                      height: 1,
                    ),
                  ),
                ],
              ),
              if (badgeLabel != null) ...[
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: KuColors.accentSoft,
                    borderRadius: BorderRadius.circular(KuRadius.sm),
                  ),
                  child: Text(
                    badgeLabel!,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: KuColors.accent,
                      letterSpacing: 0.6,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
