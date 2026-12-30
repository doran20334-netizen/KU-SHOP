import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';

class KuLanguageButton extends ConsumerWidget {
  const KuLanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(kuLocaleProvider);
    final isAr = locale.languageCode == 'ar';

    return InkWell(
      borderRadius: BorderRadius.circular(KuRadius.pill),
      onTap: () => ref.read(kuLocaleProvider.notifier).toggle(),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: KuColors.surfaceSecondary,
          borderRadius: BorderRadius.circular(KuRadius.pill),
          border: Border.all(color: KuColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.translate_rounded, size: 15, color: KuColors.accent),
            const SizedBox(width: 5),
            Text(
              isAr ? 'EN' : 'عربي',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: KuColors.charcoal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
