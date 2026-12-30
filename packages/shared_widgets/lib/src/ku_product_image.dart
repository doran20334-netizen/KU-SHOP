import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:ku_design_system/ku_design_system.dart';

/// Displays product images seamlessly whether stored as HTTPS URLs or
/// compressed base64 Data URIs (`data:image/...;base64,...`).
class KuProductImage extends StatelessWidget {
  final String? source;
  final BoxFit fit;
  final double? width;
  final double? height;
  final double fallbackIconSize;

  const KuProductImage({
    super.key,
    required this.source,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.fallbackIconSize = 42,
  });

  Widget _fallback() => Container(
        width: width,
        height: height,
        color: KuColors.surfaceSecondary,
        alignment: Alignment.center,
        child: Icon(
          Icons.inventory_2_outlined,
          size: fallbackIconSize,
          color: KuColors.textMuted,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final src = source?.trim();
    if (src == null || src.isEmpty) return _fallback();

    if (src.startsWith('data:image/')) {
      final commaIdx = src.indexOf(',');
      if (commaIdx > 0) {
        try {
          final bytes = base64Decode(src.substring(commaIdx + 1));
          return Image.memory(
            bytes,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, __, ___) => _fallback(),
          );
        } catch (_) {
          return _fallback();
        }
      }
    }

    return Image.network(
      src,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }
}
