import 'package:flutter/material.dart';

import '../shared/application/api_exception.dart';
import '../shared/presentation/error_messages.dart';
import 'app_state.dart';
import 'app_theme.dart';

/// What the user should know about the last change that was sent.
sealed class ChangeNotice {
  const ChangeNotice();
}

/// The server did not save it, or nobody can tell whether it did.
final class ChangeFailed extends ChangeNotice {
  const ChangeFailed(this.error);

  final Object error;
}

/// It was saved, but the data could not be loaded again.
final class ChangeSavedNotRefreshed extends ChangeNotice {
  const ChangeSavedNotRefreshed();
}

String describeNotice(ChangeNotice notice, Translate t) => switch (notice) {
  ChangeSavedNotRefreshed() => t(
    'Saved; the list could not be updated.',
    'Guardado; no se pudo actualizar la lista.',
  ),
  // The request may have reached the server before the connection failed.
  ChangeFailed(error: final ApiNetworkException error) =>
    '${describeError(error, t)} ${t('The change may have been saved: check before repeating it.', 'Es posible que el cambio se haya guardado: revisa antes de repetirlo.')}',
  ChangeFailed(:final error) => describeChangeError(error, t),
};

class ChangeBanner extends StatelessWidget {
  const ChangeBanner({
    super.key,
    required this.state,
    required this.notice,
    required this.onClose,
  });
  final SafeLabState state;
  final ChangeNotice notice;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final color = notice is ChangeFailed
        ? Theme.of(context).colorScheme.error
        : accentColor(context);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                describeNotice(notice, state.t),
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              onPressed: onClose,
              tooltip: state.t('Dismiss message', 'Descartar mensaje'),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}

/// Says that the lists come from the copy on the device.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.state, required this.since});
  final SafeLabState state;
  final DateTime since;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final date = localizations.formatShortDate(since);
    final time = localizations.formatTimeOfDay(TimeOfDay.fromDateTime(since));
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            Icon(Icons.cloud_off_outlined, color: accentColor(context)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                state.t(
                  'No connection. Data saved on $date, $time. Changes are not available.',
                  'Sin conexión. Datos guardados el $date, $time. No se pueden hacer cambios.',
                ),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
