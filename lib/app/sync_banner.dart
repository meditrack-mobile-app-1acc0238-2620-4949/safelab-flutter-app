import 'package:flutter/material.dart';

import '../shared/presentation/error_messages.dart';
import 'app_state.dart';

/// Says that the data could not be updated, and offers to try again. The data
/// loaded before stays on screen.
class SyncBanner extends StatelessWidget {
  const SyncBanner({
    super.key,
    required this.state,
    required this.error,
    required this.onRetry,
  });
  final SafeLabState state;
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: SizedBox(
      width: double.infinity,
      child: TextButton(
        key: const Key('syncRetry'),
        onPressed: onRetry,
        style: TextButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.error,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        ),
        child: Text(
          '${state.t('Sync failed — retry', 'Error de sincronización — reintentar')}: '
          '${describeError(error, state.t)}',
        ),
      ),
    ),
  );
}
