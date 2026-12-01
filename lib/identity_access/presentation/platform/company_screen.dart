import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../shared/domain/data_record.dart';
import '../../../shared/domain/workspace.dart';
import '../../../shared/presentation/collection_view.dart';
import '../../../shared/widgets/safelab_widgets.dart';
import '../../../subscription_billing/presentation/billing_screen.dart';
import '../../domain/platform_scope.dart';
import 'compact_list.dart';
import 'platform_navigation.dart';
import 'platform_views.dart';

/// The detail of one company, for the platform administrator.
class CompanyScreen extends StatefulWidget {
  const CompanyScreen({
    super.key,
    required this.state,
    required this.workspace,
    required this.route,
    required this.onOpen,
    required this.onOpenRecord,
    required this.onChangeTab,
  });
  final SafeLabState state;

  /// The data of the whole platform.
  final Workspace workspace;
  final CompanyRoute route;
  final ValueChanged<PlatformRoute> onOpen;
  final void Function(CollectionView view, DataRecord record) onOpenRecord;

  /// Called when another part of the company is chosen.
  final VoidCallback onChangeTab;

  @override
  State<CompanyScreen> createState() => _CompanyScreenState();
}

class _CompanyScreenState extends State<CompanyScreen> {
  late CompanyTab _tab = widget.route.tab;

  void _select(CompanyTab tab) {
    if (tab == _tab) return;
    setState(() => _tab = tab);
    widget.onChangeTab();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.state.t;
    final id = widget.route.organizationId;
    final company = companyWorkspace(widget.workspace, id);
    final record = company.of(RecordCollection.organizations).firstOrNull;
    // The shell closes this screen when its company disappears.
    if (record == null) return const ScreenBody(children: []);
    return ScreenBody(
      children: [
        HeroPanel(
          title: record.text('name'),
          subtitle: t('Organization details', 'Detalle de la empresa'),
        ),
        const SizedBox(height: 17),
        MetricRow(
          children: [
            MetricCard(
              title: t('Users', 'Usuarios'),
              value: '${company.of(RecordCollection.users).length}',
              subtitle: t('Registered accounts', 'Cuentas registradas'),
              color: const Color(0xFF4F35E8),
            ),
            MetricCard(
              title: t('Sensors', 'Sensores'),
              value: '${company.of(RecordCollection.sensors).length}',
              subtitle: t('Registered', 'Registrados'),
              color: const Color(0xFF10B981),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Wrap(
          spacing: 8,
          children: [
            for (final tab in CompanyTab.values)
              ChoiceChip(
                key: Key('companyTab-${tab.name}'),
                label: Text(t(tab.en, tab.es)),
                selected: _tab == tab,
                onSelected: (_) => _select(tab),
              ),
          ],
        ),
        const SizedBox(height: 11),
        ..._content(company, record),
      ],
    );
  }

  List<Widget> _content(Workspace company, DataRecord record) {
    final t = widget.state.t;
    final id = record.id;
    CompactList list(RecordCollection collection, [CollectionView? view]) {
      final shown = view ?? platformListView(collection);
      return CompactList(
        state: widget.state,
        view: shown,
        records: company.of(collection),
        onOpenRecord: widget.onOpenRecord,
        onViewAll: () =>
            widget.onOpen(ListRoute(collection, organizationId: id)),
      );
    }

    return switch (_tab) {
      CompanyTab.general => [
        RecordCard(
          title: t('Company details', 'Datos empresariales'),
          subtitle:
              '${record.text('name')} · RUC ${record.text('ruc')} · '
              '${record.text('city')}',
          status: record.status.isEmpty
              ? null
              : StatusPill(
                  record.status,
                  collection: RecordCollection.organizations,
                  t: t,
                ),
        ),
        RecordCard(
          key: const Key('companyUsers'),
          title: t('Users', 'Usuarios'),
          subtitle: '${company.of(RecordCollection.users).length}',
          onTap: () => _select(CompanyTab.users),
        ),
        RecordCard(
          key: const Key('companySubscription'),
          title: t('Subscription', 'Suscripción'),
          subtitle:
              company
                  .of(RecordCollection.subscriptions)
                  .firstOrNull
                  ?.text('plan') ??
              '',
          onTap: () => _select(CompanyTab.billing),
        ),
      ],
      CompanyTab.users => [list(RecordCollection.users, platformUsersView)],
      CompanyTab.devices => [
        list(RecordCollection.assets),
        list(RecordCollection.sensors),
        list(RecordCollection.actuators),
      ],
      CompanyTab.billing => [
        ...subscriptionSummary(
          widget.state,
          company,
          organizationId: id,
          organizationName: record.text('name'),
          onOpenInvoice: (invoice) => widget.onOpenRecord(
            platformListView(RecordCollection.invoices),
            invoice,
          ),
        ),
        RecordCard(
          key: const Key('allInvoices'),
          title: t('All invoices', 'Todos los recibos'),
          subtitle: t('View documents', 'Consultar documentos'),
          onTap: () => widget.onOpen(
            ListRoute(RecordCollection.invoices, organizationId: id),
          ),
        ),
      ],
      CompanyTab.operations => [
        list(RecordCollection.alerts),
        list(RecordCollection.incidents),
        list(RecordCollection.auditLogs),
      ],
    };
  }
}
