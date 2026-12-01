import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../app/sign_out_card.dart';
import '../../../audit_traceability/presentation/audit_views.dart';
import '../../../shared/domain/data_record.dart';
import '../../../shared/domain/workspace.dart';
import '../../../shared/presentation/collection_view.dart';
import '../../../shared/widgets/safelab_widgets.dart';
import '../../domain/platform_scope.dart';
import 'compact_list.dart';
import 'platform_navigation.dart';

/// Counts, companies and latest activity of the platform.
class PlatformOverviewScreen extends StatelessWidget {
  const PlatformOverviewScreen({
    super.key,
    required this.state,
    required this.workspace,
    required this.onOpen,
    required this.onOpenRecord,
  });
  final SafeLabState state;
  final Workspace workspace;
  final ValueChanged<PlatformRoute> onOpen;
  final void Function(CollectionView view, DataRecord record) onOpenRecord;

  @override
  Widget build(BuildContext context) {
    final t = state.t;
    final summary = PlatformSummary.of(workspace);
    MetricCard metric(String title, int value, String subtitle, Color color) =>
        MetricCard(
          title: title,
          value: '$value',
          subtitle: subtitle,
          color: color,
        );
    const blue = Color(0xFF4F35E8);
    return ScreenBody(
      children: [
        HeroPanel(
          title: t('Platform overview', 'Resumen de la plataforma'),
          subtitle: t(
            'Companies, subscriptions and operations.',
            'Empresas, suscripciones y operaciones.',
          ),
        ),
        const SizedBox(height: 17),
        MetricRow(
          children: [
            metric(
              t('Companies', 'Empresas'),
              summary.companies,
              t('Registered', 'Registradas'),
              blue,
            ),
            metric(
              t('Active plans', 'Planes activos'),
              summary.activePlans,
              t('Subscriptions', 'Suscripciones'),
              const Color(0xFF10B981),
            ),
          ],
        ),
        MetricRow(
          children: [
            metric(
              t('Users', 'Usuarios'),
              summary.users,
              t('Accounts', 'Cuentas'),
              blue,
            ),
            metric(
              t('Sensors', 'Sensores'),
              summary.sensors,
              t('Devices', 'Dispositivos'),
              const Color(0xFF0891B2),
            ),
          ],
        ),
        MetricRow(
          children: [
            metric(
              t('Open alerts', 'Alertas abiertas'),
              summary.openAlerts,
              t('Requires review', 'Requieren revisión'),
              const Color(0xFFEF4444),
            ),
            metric(
              t('Receipts', 'Recibos'),
              summary.upcomingReceipts,
              t('Upcoming', 'Próximos'),
              const Color(0xFFF59E0B),
            ),
          ],
        ),
        SectionTitle(t('Organizations', 'Empresas')),
        for (final company in workspace.of(RecordCollection.organizations))
          RecordCard(
            key: Key('company-${company.id}'),
            title: company.text('name'),
            subtitle: joinFields(company, 'city', 'segment'),
            onTap: () => onOpen(CompanyRoute(company.id)),
          ),
        CompactList(
          state: state,
          view: auditLogsView,
          title: t('Recent activity', 'Actividad reciente'),
          records: workspace.of(RecordCollection.auditLogs),
          onOpenRecord: onOpenRecord,
          onViewAll: () => onOpen(const ListRoute(RecordCollection.auditLogs)),
        ),
      ],
    );
  }
}

class CompaniesScreen extends StatelessWidget {
  const CompaniesScreen({
    super.key,
    required this.state,
    required this.workspace,
    required this.onOpen,
  });
  final SafeLabState state;
  final Workspace workspace;
  final ValueChanged<PlatformRoute> onOpen;

  @override
  Widget build(BuildContext context) {
    final t = state.t;
    final companies = workspace.of(RecordCollection.organizations);
    return ScreenBody(
      children: [
        HeroPanel(
          title: t('Organizations', 'Empresas'),
          subtitle: t(
            'Select a company to inspect its operations.',
            'Selecciona una empresa para consultar sus operaciones.',
          ),
        ),
        const SizedBox(height: 17),
        for (final company in companies)
          RecordCard(
            key: Key('company-${company.id}'),
            title: company.text('name'),
            subtitle: joinFields(company, 'ruc', 'city'),
            status: company.status.isEmpty
                ? null
                : StatusPill(
                    company.status,
                    collection: RecordCollection.organizations,
                    t: t,
                  ),
            onTap: () => onOpen(CompanyRoute(company.id)),
          ),
        if (companies.isEmpty)
          EmptyState(
            message: t('No matching records', 'Sin registros coincidentes'),
          ),
      ],
    );
  }
}

class PlatformActivityScreen extends StatelessWidget {
  const PlatformActivityScreen({
    super.key,
    required this.state,
    required this.workspace,
    required this.onOpen,
    required this.onOpenRecord,
  });
  final SafeLabState state;
  final Workspace workspace;
  final ValueChanged<PlatformRoute> onOpen;
  final void Function(CollectionView view, DataRecord record) onOpenRecord;

  @override
  Widget build(BuildContext context) {
    final t = state.t;
    return ScreenBody(
      children: [
        HeroPanel(
          title: t('Activity & audit', 'Actividad y auditoría'),
          subtitle: t(
            'Events across registered companies.',
            'Eventos de las empresas registradas.',
          ),
        ),
        CompactList(
          state: state,
          view: auditLogsView,
          title: t('Recent events', 'Eventos recientes'),
          records: workspace.of(RecordCollection.auditLogs),
          onOpenRecord: onOpenRecord,
          onViewAll: () => onOpen(const ListRoute(RecordCollection.auditLogs)),
        ),
      ],
    );
  }
}

/// Global tools, profile and sign out.
class PlatformMoreScreen extends StatelessWidget {
  const PlatformMoreScreen({
    super.key,
    required this.state,
    required this.onOpen,
    required this.onOpenProfile,
    required this.onSignOut,
  });
  final SafeLabState state;
  final ValueChanged<PlatformRoute> onOpen;
  final VoidCallback onOpenProfile;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final t = state.t;
    return ScreenBody(
      children: [
        HeroPanel(
          title: t('Platform administration', 'Administración de plataforma'),
          subtitle: t('Global tools', 'Herramientas globales'),
        ),
        const SizedBox(height: 17),
        for (final section in PlatformSection.values)
          RecordCard(
            title: t(section.en, section.es),
            onTap: () => onOpen(SectionRoute(section)),
          ),
        RecordCard(title: t('My profile', 'Mi perfil'), onTap: onOpenProfile),
        SignOutCard(state: state, onSignOut: onSignOut),
      ],
    );
  }
}
