import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class KuLocaleNotifier extends StateNotifier<Locale> {
  KuLocaleNotifier() : super(const Locale('ar', 'IQ'));

  bool get isArabic => state.languageCode == 'ar';

  void setArabic() => state = const Locale('ar', 'IQ');
  void setEnglish() => state = const Locale('en', 'US');

  void toggle() {
    state = isArabic ? const Locale('en', 'US') : const Locale('ar', 'IQ');
  }
}

final kuLocaleProvider = StateNotifierProvider<KuLocaleNotifier, Locale>(
  (ref) => KuLocaleNotifier(),
);
