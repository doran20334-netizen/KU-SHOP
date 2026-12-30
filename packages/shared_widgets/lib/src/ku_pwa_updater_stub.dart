Future<void> triggerPwaHardUpdate() async {
  // No-op on non-web platforms; on web, ku_pwa_updater_web.dart clears caches & reloads.
}
