import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'core/router/merchant_router.dart';
import 'features/workspace/presentation/providers/merchant_workspace_provider.dart';

class KuShopMerchantApp extends ConsumerWidget {
  const KuShopMerchantApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(kuLocaleProvider);
    final themeMode = ref.watch(merchantWorkspaceProvider).themeMode;

    return MaterialApp.router(
      title: 'KU SHOP Merchant | كيو شوب للتجار',
      debugShowCheckedModeBanner: false,
      theme: KuTheme.light(),
      darkTheme: KuTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [
        Locale('ar', 'IQ'),
        Locale('en', 'US'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: merchantRouter,
    );
  }
}
