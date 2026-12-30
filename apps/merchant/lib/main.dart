import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_shared_services/ku_shared_services.dart';
import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Future.wait([
    KuTheme.preloadFonts(),
    KuFirebaseClient.initialize(
      options: DefaultFirebaseOptions.currentPlatform,
    ),
  ]);
  runApp(const ProviderScope(child: KuShopMerchantApp()));
}
