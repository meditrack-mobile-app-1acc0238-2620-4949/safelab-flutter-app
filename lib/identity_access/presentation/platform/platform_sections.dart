import 'package:flutter/material.dart';

import '../../../app/app_state.dart';
import '../../../shared/domain/data_record.dart';
import '../../../shared/domain/workspace.dart';
import '../../../shared/presentation/collection_view.dart';
import '../../../shared/widgets/safelab_widgets.dart';
import 'compact_list.dart';
import 'platform_navigation.dart';
import 'platform_views.dart';

/// One of the screens of the More tab of the console.
class PlatformSectionScreen extends StatelessWidget {
  const PlatformSectionScreen({
    super.key,
    required this.state,
    required this.workspace,
    required this.section,
    required this.onOpen,
    required this.onOpenRecord,
  });
  final SafeLabState state;
  final Workspace workspace;
  final PlatformSection section;
  final ValueChanged<PlatformRoute> onOpen;
  final void Function(CollectionView view, DataRecord record) onOpenRecord;

  @override
  Widget build(BuildContext context) => ScreenBody(
    children: switch (section) {
      PlatformSection.users => _users(),
      PlatformSection.subscriptions => _subscriptions(),
      PlatformSection.settings => _settings(),
    },
  );

  List<Widget> _users() => [
    HeroPanel(
      title: state.t('Global users', 'Usuarios globales'),
      subtitle: state.t(
        'Employees and managers across all companies.',
        'Empleados y gerentes de todas las empresas.',
      ),
    ),
    CompactList(
      state: state,
      view: platformUsersView,
      records: workspace.of(RecordCollection.users),
      onOpenRecord: onOpenRecord,
      onViewAll: () => onOpen(const ListRoute(RecordCollection.users)),
    ),
  ];

  List<Widget> _subscriptions() {
    final t = state.t;
    final names = {
      for (final company in workspace.of(RecordCollection.organizations))
        company.id: company.text('name'),
    };
    final subscriptions = workspace.of(RecordCollection.subscriptions);
    return [
      HeroPanel(
        title: t('Subscriptions', 'Suscripciones'),
        subtitle: t('Plans, seats and receipts.', 'Planes, cupos y recibos.'),
      ),
      const SizedBox(height: 17),
      for (final subscription in subscriptions)
        RecordCard(
          key: Key('subscription-${subscription.id}'),
          title:
              names[subscription.text('organizationId')] ?? 'SafeLab Platform',
          subtitle:
              'PEN ${subscription.text('monthlyCost')} · '
              '${t('Seats', 'Cupos')}: ${_seats(subscription)}',
          status: StatusPill(
            subscription.status,
            collection: RecordCollection.subscriptions,
            t: t,
          ),
          onTap: () => onOpen(
            CompanyRoute(
              subscription.text('organizationId'),
              tab: CompanyTab.billing,
            ),
          ),
        ),
      if (subscriptions.isEmpty)
        EmptyState(
          message: t('No matching records', 'Sin registros coincidentes'),
        ),
    ];
  }

  static int _seats(DataRecord subscription) {
    int number(String key) => int.tryParse(subscription.text(key)) ?? 0;
    return number('includedSeats') + number('additionalSeats');
  }

  /// The server has no settings: these are the fixed values of the Android app.
  List<Widget> _settings() {
    final t = state.t;
    return [
      HeroPanel(
        title: t('Platform settings', 'Configuración de plataforma'),
        subtitle: t(
          'General preferences and policies.',
          'Preferencias y políticas generales.',
        ),
      ),
      const SizedBox(height: 17),
      EmptyState(
        message: t(
          'Editing platform settings requires a backend endpoint and is disabled. These values are fixed in the app.',
          'La configuración de plataforma requiere un endpoint del backend y está deshabilitada. Estos valores son fijos en la app.',
        ),
      ),
      const SizedBox(height: 11),
      for (final (label, value) in [
        (t('Platform name', 'Nombre de plataforma'), 'SafeLab'),
        (t('Support email', 'Correo de soporte'), 'support@safelab.test'),
        (t('Timezone', 'Zona horaria'), 'America/Lima'),
        (t('Included employees', 'Empleados incluidos'), '10'),
        (t('Invitation lifetime', 'Duración de invitaciones'), '72 h'),
        (
          t('Manager seat', 'Cupo del gerente'),
          t('Not counted', 'No consume cupo'),
        ),
      ])
        MergeSemantics(
          child: RecordCard(title: label, subtitle: value),
        ),
    ];
  }
}
