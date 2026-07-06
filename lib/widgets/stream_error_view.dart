import 'package:flutter/material.dart';
import '../services/locale_service.dart';

/// Centered load error with a retry action — use with [StreamBuilder] by
/// bumping a parent [ValueKey] when [onRetry] fires to re-subscribe.
class StreamErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const StreamErrorView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 40,
              color: Theme.of(context).colorScheme.error.withValues(alpha: 0.85),
            ),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}
