import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../identity_access/domain/organization_staff.dart';
import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/widgets/safelab_widgets.dart';
import '../domain/seats.dart';
import 'invoice_views.dart';

/// Plan, seats and receipts of the company. Read only.
class BillingScreen extends StatelessWidget {
  const BillingScreen({
    super.key,
    required this.state,
    required this.workspace,
    required this.onOpenInvoice,
  });
  final SafeLabState state;
  final Workspace workspace;
  final ValueChanged<DataRecord> onOpenInvoice;

  @override
  Widget build(BuildContext context) => ScreenBody(
    children: subscriptionSummary(
      state,
      workspace,
      organizationId: workspace.user.organizationId,
      organizationName: workspace.user.organizationName,
      onOpenInvoice: onOpenInvoice,
    ),
  );
}

/// The plan, seats and receipts of one company, whose records are the ones in
/// [workspace].
List<Widget> subscriptionSummary(
  SafeLabState state,
  Workspace workspace, {
  required String organizationId,
  required String organizationName,
  required ValueChanged<DataRecord> onOpenInvoice,
}) {
  final t = state.t;
  final subscription = workspace.of(RecordCollection.subscriptions).firstOrNull;
  final seats = Seats.of(
    subscription: subscription,
    employees: employeesOf(
      workspace.of(RecordCollection.users),
      organizationId,
    ),
    invitations: workspace.of(RecordCollection.invitations),
  );
  return [
    HeroPanel(
      title: t('Subscription & billing', 'Suscripción y pagos'),
      subtitle: organizationName,
    ),
    const SizedBox(height: 17),
    if (subscription == null)
      EmptyState(
        message: t(
          'There is no subscription information.',
          'No hay información de la suscripción.',
        ),
      )
    else ...[
      RecordCard(
        title: subscription.text('plan'),
        subtitle:
            'PEN ${subscription.text('monthlyCost')} / ${t('month', 'mes')}',
        status: StatusPill(
          subscription.status,
          collection: RecordCollection.subscriptions,
          t: t,
        ),
      ),
      MetricCard(
        title: t('Employee seats', 'Cupos de empleados'),
        value: '${seats.used} / ${seats.capacity}',
        subtitle: t('Manager not counted', 'Gerente no incluido'),
        color: const Color(0xFF4F35E8),
      ),
      SectionTitle(t('Upcoming and paid receipts', 'Próximos recibos y pagos')),
      for (final invoice in workspace.of(RecordCollection.invoices))
        RecordCard(
          title: invoicesView.title(invoice),
          subtitle: invoicesView.subtitle(invoice),
          status: StatusPill(
            invoice.status,
            collection: RecordCollection.invoices,
            t: t,
          ),
          showChevron: false,
          onTap: () => onOpenInvoice(invoice),
        ),
    ],
  ];
}
