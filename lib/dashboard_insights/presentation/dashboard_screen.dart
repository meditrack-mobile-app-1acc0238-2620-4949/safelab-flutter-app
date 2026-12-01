import 'package:flutter/material.dart';

import '../../alerts_incidents/domain/alert_rules.dart';
import '../../alerts_incidents/presentation/alert_views.dart';
import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../../sensor_monitoring/domain/sensor_rules.dart';
import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/collection_view.dart';
import '../../shared/presentation/record_list.dart';
import '../../shared/widgets/safelab_widgets.dart';

/// Counts of the organization, shortcuts and the first alerts.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.state,
    required this.workspace,
    required this.onOpenRecord,
    this.onOpenSensors,
    this.onOpenAlerts,
  });
  final SafeLabState state;
  final Workspace workspace;
  final void Function(CollectionView view, DataRecord record) onOpenRecord;

  /// `null` if the user may not open that tab.
  final VoidCallback? onOpenSensors;
  final VoidCallback? onOpenAlerts;

  @override
  Widget build(BuildContext context) {
    final t = state.t;
    final sensors = workspace.of(RecordCollection.sensors);
    final alerts = workspace.of(RecordCollection.alerts);
    final incidents = workspace.of(RecordCollection.incidents);
    return ScreenBody(
      children: [
        HeroPanel(
          title: t('Dashboard', 'Panel principal'),
          subtitle: workspace.user.organizationName,
        ),
        const SizedBox(height: 13),
        MetricRow(
          children: [
            MetricCard(
              title: t('Sensors', 'Sensores'),
              value: '${sensors.length}',
              subtitle: t('Assigned devices', 'Dispositivos asignados'),
              color: SafeLabPalette.primary,
            ),
            MetricCard(
              title: t('Online', 'Conectados'),
              value: '${sensors.where(isOnlineSensor).length}',
              subtitle: t('Connected sensors', 'Sensores conectados'),
              color: SafeLabPalette.success,
            ),
          ],
        ),
        MetricRow(
          children: [
            MetricCard(
              title: t('Equipment', 'Equipos'),
              value: '${workspace.of(RecordCollection.assets).length}',
              subtitle: t('Tracked assets', 'Activos registrados'),
              color: SafeLabPalette.cyan,
            ),
            MetricCard(
              title: t('Alerts', 'Alertas'),
              value: '${alerts.where(requiresAttention).length}',
              subtitle: t('Require attention', 'Requieren atención'),
              color: SafeLabPalette.danger,
            ),
          ],
        ),
        MetricRow(
          children: [
            MetricCard(
              title: t('Incidents', 'Incidentes'),
              value: '${incidents.where(isOpenIncident).length}',
              subtitle: t('Open investigations', 'Investigaciones abiertas'),
              color: SafeLabPalette.amber,
            ),
          ],
        ),
        if (onOpenSensors != null || onOpenAlerts != null)
          SectionTitle(t('Quick access', 'Accesos rápidos')),
        if (onOpenSensors != null)
          RecordCard(
            title: t('Sensors', 'Sensores'),
            subtitle: t(
              'Readings and connected devices',
              'Lecturas y dispositivos conectados',
            ),
            onTap: onOpenSensors,
          ),
        if (onOpenAlerts != null) ...[
          RecordCard(
            title: t('Alerts & incidents', 'Alertas e incidentes'),
            subtitle: t('Operational follow-up', 'Seguimiento operativo'),
            onTap: onOpenAlerts,
          ),
          SectionTitle(
            t('Recent alerts', 'Alertas recientes'),
            trailing: TextButton(
              onPressed: onOpenAlerts,
              child: Text(t('View all', 'Ver todos')),
            ),
          ),
          RecordRows(
            state: state,
            view: alertsView,
            records: alerts,
            limit: 4,
            onOpenRecord: (record) => onOpenRecord(alertsView, record),
          ),
        ],
      ],
    );
  }
}
