import 'package:flutter/material.dart';

import '../shared/presentation/error_messages.dart';
import 'app_state.dart';

/// Says that the data could not be updated, and offers to try again if
/// [onRetry] is given. The data loaded before stays on screen.
class SyncBanner extends StatelessWidget {
  const SyncBanner({
    super.key,
    required this.state,
    required this.error,
    required this.onRetry,
  });
  final SafeLabState state;
  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
    const padding = EdgeInsets.symmetric(horizontal: 16, vertical: 10);
    final reason = describeError(error, state.t);
    return Semantics(
      liveRegion: true,
      child: SizedBox(
        width: double.infinity,
        child: onRetry == null
            ? Padding(
                key: const Key('syncError'),
                padding: padding,
                child: Text(
                  '${state.t('Sync failed', 'Error de sincronización')}: $reason',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: color),
                ),
              )
            : TextButton(
                key: const Key('syncRetry'),
                onPressed: onRetry,
                style: TextButton.styleFrom(
                  foregroundColor: color,
                  padding: padding,
                ),
                child: Text(
                  '${state.t('Sync failed — retry', 'Error de sincronización — reintentar')}: '
                  '$reason',
                ),
              ),
      ),
    );
  }
}
