import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../shared/domain/data_record.dart';
import '../../shared/domain/workspace.dart';
import '../../shared/presentation/record_action.dart';
import '../../shared/presentation/role_names.dart';
import '../../shared/widgets/safelab_widgets.dart';
import '../../subscription_billing/domain/seats.dart';
import '../application/administration_gateway.dart';
import '../domain/organization_staff.dart';
import 'access_draft.dart';
import 'access_editor.dart';
import 'invitation_form.dart';

enum _Section { employees, invitations, permissions }

/// Employees, invitations and access of the company, for its general manager.
class UsersScreen extends StatefulWidget {
  const UsersScreen({
    super.key,
    required this.state,
    required this.workspace,
    required this.draft,
    required this.gateway,
    required this.onSave,
    required this.onOpenEmployee,
    required this.onCloseEmployee,
    required this.onDiscard,
    required this.onDraftChanged,
  });
  final SafeLabState state;
  final Workspace workspace;
  final AccessDraft draft;
  final AdministrationGateway gateway;

  /// `null` while nothing can be sent.
  final SubmitChange? onSave;
  final ValueChanged<String> onOpenEmployee;
  final VoidCallback onCloseEmployee;
  final VoidCallback onDiscard;
  final VoidCallback onDraftChanged;

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  _Section _section = _Section.employees;

  @override
  Widget build(BuildContext context) {
    final workspace = widget.workspace;
    final employee = widget.draft.employee(workspace);
    // The back button leaves the editor first.
    return PopScope(
      canPop: employee == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.onCloseEmployee();
      },
      child: employee == null
          ? _list()
          : AccessEditor(
              key: ValueKey(employee.id),
              state: widget.state,
              workspace: workspace,
              employee: employee,
              draft: widget.draft,
              gateway: widget.gateway,
              onSave: widget.onSave,
              onClose: widget.onCloseEmployee,
              onDiscard: widget.onDiscard,
              onDraftChanged: widget.onDraftChanged,
            ),
    );
  }

  Widget _list() {
    final state = widget.state;
    final t = state.t;
    final workspace = widget.workspace;
    final user = workspace.user;
    final staff = employeesOf(
      workspace.of(RecordCollection.users),
      user.organizationId,
    );
    final invitations = workspace.of(RecordCollection.invitations);
    final seats = Seats.of(
      subscription: workspace.of(RecordCollection.subscriptions).firstOrNull,
      employees: staff,
      invitations: invitations,
    );

    void choose(_Section section) {
      // The field of a hidden form must not keep the keyboard.
      FocusScope.of(context).unfocus();
      setState(() => _section = section);
    }

    return ScreenBody(
      children: [
        HeroPanel(
          title: t('Users & Permissions', 'Usuarios y permisos'),
          subtitle: t(
            "Manage your organization's staff, invitations, permissions and assignments.",
            'Administra empleados, invitaciones, permisos y asignaciones de tu empresa.',
          ),
        ),
        const SizedBox(height: 17),
        MetricRow(
          children: [
            MetricCard(
              title: t('Active employees', 'Empleados activos'),
              value:
                  '${staff.where((member) => member.status == 'active').length}',
              subtitle: t('Current staff', 'Personal actual'),
              color: const Color(0xFF10B981),
            ),
            MetricCard(
              title: t('Available seats', 'Cupos disponibles'),
              value: '${seats.available}',
              subtitle: t('Base plan + extras', 'Plan base + extras'),
              color: const Color(0xFF4F35E8),
            ),
          ],
        ),
        const SizedBox(height: 9),
        Wrap(
          spacing: 8,
          children: [
            for (final (section, label) in [
              (_Section.employees, t('Employees', 'Empleados')),
              (_Section.invitations, t('Invitations', 'Invitaciones')),
              (_Section.permissions, t('Permissions', 'Permisos')),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _section == section,
                onSelected: (_) => choose(section),
              ),
          ],
        ),
        const SizedBox(height: 13),
        // Kept in the tree while hidden, so that what was typed is not lost.
        Offstage(
          offstage: _section != _Section.invitations,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 17),
            child: InvitationForm(
              state: state,
              manager: user,
              gateway: widget.gateway,
              onSave: widget.onSave,
            ),
          ),
        ),
        ...switch (_section) {
          _Section.employees => [
            SectionTitle(
              t('Employees in your organization', 'Empleados de tu empresa'),
            ),
            for (final member in staff) _employee(member, withStatus: true),
          ],
          _Section.invitations => [
            for (final invitation in invitations) _invitation(invitation),
          ],
          _Section.permissions => [
            SectionTitle(t('Select an employee', 'Selecciona un empleado')),
            for (final member in staff) _employee(member, withStatus: false),
          ],
        },
        if (_section != _Section.invitations && staff.isEmpty)
          EmptyState(
            message: t('There are no employees yet.', 'Aún no hay empleados.'),
          ),
      ],
    );
  }

  Widget _employee(DataRecord member, {required bool withStatus}) {
    final t = widget.state.t;
    final role = roleName(member.text('role'), t);
    return RecordCard(
      key: ValueKey('employee-${member.id}'),
      title: member.text('fullName'),
      subtitle: withStatus ? '$role · ${member.text('email')}' : role,
      status: withStatus
          ? StatusPill(member.status, collection: RecordCollection.users, t: t)
          : null,
      onTap: () => widget.onOpenEmployee(member.id),
    );
  }

  Widget _invitation(DataRecord invitation) {
    final t = widget.state.t;
    final save = widget.onSave;
    final organizationId = widget.workspace.user.organizationId;
    return RecordCard(
      key: ValueKey('invitation-${invitation.id}'),
      title: invitation.text('email'),
      subtitle:
          '${roleName(invitation.text('role'), t)} · ${invitation.text('code')}',
      status: StatusPill(
        invitation.status,
        collection: RecordCollection.invitations,
        t: t,
      ),
      actions: invitation.status == 'pending'
          ? TextButton(
              onPressed: save == null
                  ? null
                  : () => save(
                      () => widget.gateway.cancelInvitation(
                        organizationId,
                        invitation.id,
                      ),
                    ),
              child: Text(
                t('Cancel', 'Cancelar'),
                semanticsLabel:
                    '${t('Cancel the invitation of', 'Cancelar la invitación de')} '
                    '${invitation.text('email')}',
              ),
            )
          : null,
    );
  }
}
