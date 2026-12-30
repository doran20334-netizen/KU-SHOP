import 'dart:js_interop';
import 'package:web/web.dart' as web;

/// Unregisters stale PWA service workers, clears browser Cache Storage, and
/// performs a cache-busting reload so installed PWAs pick up design & code
/// updates immediately without uninstalling/reinstalling.
Future<void> triggerPwaHardUpdate() async {
  try {
    final sw = web.window.navigator.serviceWorker;
    final regs = await sw.getRegistrations().toDart;
    for (final reg in regs.toDart) {
      await reg.unregister().toDart;
    }
  } catch (_) {}

  try {
    final cacheKeys = await web.window.caches.keys().toDart;
    for (final key in cacheKeys.toDart) {
      await web.window.caches.delete(key.toDart).toDart;
    }
  } catch (_) {}

  try {
    final loc = web.window.location;
    final ts = DateTime.now().millisecondsSinceEpoch;
    loc.replace('${loc.origin}${loc.pathname}?ku_v=$ts');
  } catch (_) {
    web.window.location.reload();
  }
}
