import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/locale_service.dart';
import '../services/network_status_service.dart';
import '../theme/app_theme.dart';

/// Thin strip shown when the device has no network connection.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final offline = context.watch<NetworkStatusService>().isOffline;
    if (!offline) return const SizedBox.shrink();

    final l10n = context.l10n;
    return Material(
      color: AppTheme.warn.withValues(alpha: 0.15),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(Icons.cloud_off, size: 18, color: AppTheme.warn),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.offlineBannerMessage,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
