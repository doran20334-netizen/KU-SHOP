import 'package:flutter/material.dart';
import 'ku_colors.dart';

class KuRadius {
  KuRadius._();
  static const double sm = 12;
  static const double md = 14;
  static const double lg = 16;
  static const double xl = 18;
  static const double pill = 999;
}

class KuSpacing {
  KuSpacing._();
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

class KuShadows {
  KuShadows._();
  static List<BoxShadow> get card => [
        BoxShadow(
          color: KuColors.charcoal.withValues(alpha: 0.045),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get floating => [
        BoxShadow(
          color: KuColors.charcoal.withValues(alpha: 0.08),
          blurRadius: 22,
          offset: const Offset(0, 8),
        ),
      ];
}
