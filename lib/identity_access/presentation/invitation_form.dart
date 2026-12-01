import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../../shared/domain/session_user.dart';
import '../../shared/presentation/error_messages.dart';
import '../../shared/presentation/record_action.dart';
import '../../shared/presentation/role_names.dart';
import '../application/administration_gateway.dart';
import '../domain/permission_catalog.dart';
import '../domain/registration.dart';

/// Invites an employee, who receives a code and not an email.
class InvitationForm extends StatefulWidget {
  const InvitationForm({
    super.key,
    required this.state,
    required this.manager,
    required this.gateway,
    required this.onSave,
  });
  final SafeLabState state;
  final SessionUser manager;
  final AdministrationGateway gateway;

  /// `null` while nothing can be sent.
  final SubmitChange? onSave;

  @override
  State<InvitationForm> createState() => _InvitationFormState();
}

class _InvitationFormState extends State<InvitationForm>
    with AutomaticKeepAliveClientMixin {
  final _email = TextEditingController();
  String? _role;
  bool _invalid = false;
  Object? _failure;

  /// Code of the invitation just created.
  String? _code;

  /// Scrolling the list must not lose what was typed.
  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _invite(String role) async {
    final save = widget.onSave;
    if (save == null) return;
    final email = _email.text.trim();
    final valid = isValidEmail(email);
    setState(() {
      _invalid = !valid;
      _failure = null;
      _code = null;
    });
    if (!valid) return;
    final manager = widget.manager;
    var code = '';
    final saved = await save(() async {
      code = await widget.gateway.invite(
        manager.organizationId,
        email: email,
        role: role,
        facilityIds: manager.facilityIds,
      );
    }, onFailure: (error) => _failure = error);
    if (!mounted) return;
    setState(() {
      if (saved) {
        _email.clear();
        _code = code;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final t = widget.state.t;
    final roles = segmentRoles[widget.manager.segment] ?? const <String>[];
    final role = roles.contains(_role) ? _role! : roles.firstOrNull;
    final failure = _failure;
    final code = _code;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 9,
      children: [
        Semantics(
          header: true,
          child: Text(
            t('Invite an employee', 'Invitar empleado'),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
        ),
        TextField(
          key: const Key('inviteEmail'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: t('Employee email', 'Correo del empleado'),
          ),
        ),
        if (role != null)
          DropdownButtonFormField<String>(
            key: ValueKey(role),
            initialValue: role,
            isExpanded: true,
            itemHeight: null,
            decoration: InputDecoration(labelText: t('Role', 'Rol')),
            items: [
              for (final option in roles)
                DropdownMenuItem(
                  value: option,
                  child: Text(roleName(option, t)),
                ),
            ],
            onChanged: (chosen) => setState(() => _role = chosen),
          ),
        FilledButton(
          key: const Key('createInvitation'),
          onPressed: widget.onSave == null || role == null
              ? null
              : () => _invite(role),
          child: Text(t('Create invitation', 'Crear invitación')),
        ),
        if (_invalid || failure != null)
          Semantics(
            liveRegion: true,
            child: Text(
              _invalid
                  ? t('Invalid email.', 'Correo inválido.')
                  : describeFailedChange(failure!, t),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (code != null)
          Semantics(
            liveRegion: true,
            child: SelectableText(
              '${t('Invitation created. Code: ', 'Invitación creada. Código: ')}$code',
              style: TextStyle(color: accentColor(context)),
            ),
          ),
        Text(
          t(
            'Invitations are individual, valid for 72 hours and reserve one seat.',
            'Las invitaciones son individuales, duran 72 horas y reservan un cupo.',
          ),
          style: TextStyle(color: mutedColor(context), fontSize: 13),
        ),
      ],
    );
  }
}
