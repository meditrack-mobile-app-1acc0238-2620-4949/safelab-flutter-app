import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../../shared/domain/data_record.dart';
import '../../shared/presentation/record_action.dart';
import '../../shared/widgets/safelab_widgets.dart';
import '../application/alerts_gateway.dart';
import '../domain/alert_actions.dart';
import 'alert_views.dart';

/// Shortcut to acknowledge the active alerts with one tap, as in Android.
class AcknowledgePanel extends StatelessWidget {
  const AcknowledgePanel({
    super.key,
    required this.state,
    required this.alerts,
    required this.gateway,
    required this.onSubmit,
  });
  final SafeLabState state;

  /// The alerts this user can acknowledge now.
  final List<DataRecord> alerts;
  final AlertsGateway gateway;

  /// `null` while another change is being sent.
  final SubmitChange? onSubmit;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) return const SizedBox.shrink();
    final submit = onSubmit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionTitle(state.t('Acknowledge alerts', 'Reconocer alertas')),
        for (final alert in alerts)
          RecordCard(
            title: alertsView.title(alert),
            subtitle: alert.text('severity'),
            status: Text(
              state.t('Acknowledge', 'Reconocer'),
              style: TextStyle(
                color: accentColor(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            showChevron: false,
            onTap: submit == null
                ? null
                : () => submit(
                    () =>
                        gateway.changeAlert(alert.id, AlertAction.acknowledge),
                  ),
          ),
      ],
    );
  }
}
