import 'package:flutter/material.dart';
import 'package:ku_design_system/ku_design_system.dart';
import 'package:ku_localization/ku_localization.dart';
import 'ku_pwa_updater_stub.dart'
    if (dart.library.js_interop) 'ku_pwa_updater_web.dart' as pwa;

/// One-tap "تحديث التطبيق" button that refreshes live data and hard-updates
/// installed PWAs without needing to uninstall/reinstall.
class KuUpdateAppButton extends StatefulWidget {
  final Future<void> Function()? onRefreshData;
  final bool compact;

  const KuUpdateAppButton({
    super.key,
    this.onRefreshData,
    this.compact = true,
  });

  @override
  State<KuUpdateAppButton> createState() => _KuUpdateAppButtonState();
}

class _KuUpdateAppButtonState extends State<KuUpdateAppButton> {
  bool _updating = false;

  Future<void> _handleUpdate() async {
    if (_updating) return;
    setState(() => _updating = true);
    final s = KuStrings.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          s.t(
            'جاري جلب أحدث نسخة وتحديث التطبيق...',
            'Fetching latest version and updating app...',
          ),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
    if (widget.onRefreshData != null) {
      await widget.onRefreshData!();
    }
    await pwa.triggerPwaHardUpdate();
    if (mounted) setState(() => _updating = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = KuStrings.of(context);
    if (widget.compact) {
      return IconButton(
        tooltip: s.t('تحديث التطبيق لآخر نسخة', 'Update App'),
        onPressed: _updating ? null : _handleUpdate,
        icon: _updating
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: KuColors.accent,
                ),
              )
            : const Icon(Icons.system_update_alt_rounded, color: KuColors.accent),
      );
    }

    return OutlinedButton.icon(
      onPressed: _updating ? null : _handleUpdate,
      style: OutlinedButton.styleFrom(
        foregroundColor: KuColors.accent,
        side: const BorderSide(color: KuColors.accentBorder),
      ),
      icon: _updating
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: KuColors.accent,
              ),
            )
          : const Icon(Icons.system_update_alt_rounded, size: 18),
      label: Text(
        s.t('تحديث التطبيق لآخر إصدار', 'Update App to Latest Version'),
      ),
    );
  }
}
