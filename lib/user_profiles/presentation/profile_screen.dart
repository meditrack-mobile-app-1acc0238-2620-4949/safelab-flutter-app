import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../../shared/domain/session_user.dart';
import '../../shared/presentation/record_action.dart';
import '../../shared/presentation/role_names.dart';
import '../../shared/widgets/safelab_widgets.dart';
import '../application/profile_gateway.dart';
import 'profile_form.dart';

/// Personal information of the signed-in user, which they can edit.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.state,
    required this.user,
    required this.gateway,
    required this.onSave,
    this.onOpenSubscription,
  });
  final SafeLabState state;
  final SessionUser user;
  final ProfileGateway gateway;

  /// `null` while nothing can be sent.
  final SubmitChange? onSave;

  /// Offered to the general manager only.
  final VoidCallback? onOpenSubscription;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editing = false;
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final user = widget.user;
    final onOpenSubscription = widget.onOpenSubscription;
    final rows = [
      (state.t('First names', 'Nombres'), user.firstName),
      (state.t('Last names', 'Apellidos'), user.lastName),
      (state.t('Username', 'Usuario'), user.username),
      (state.t('Email', 'Correo'), user.email),
      (state.t('Mobile phone', 'Celular'), user.phone),
      (state.t('Age', 'Edad'), user.age),
      (state.t('City', 'Ciudad'), user.city),
      (state.t('Job title', 'Cargo'), user.jobTitle),
      (state.t('Account role', 'Rol de cuenta'), roleName(user.role, state.t)),
      if (!user.isPlatformAdmin)
        (state.t('Organization', 'Empresa'), user.organizationName),
    ];
    return ScreenBody(
      children: [
        SafeLabPanel(
          gradient: true,
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.t('My profile', 'Mi perfil'),
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                state.t(
                  'View and update your personal information.',
                  'Consulta y actualiza tus datos personales.',
                ),
                style: TextStyle(color: mutedColor(context), fontSize: 15),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  ExcludeSemantics(
                    child: CircleAvatar(
                      radius: 38,
                      backgroundColor: SafeLabPalette.primary,
                      child: Text(
                        user.initials,
                        textScaler: TextScaler.noScaling,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.displayName,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '@${user.username}',
                          style: TextStyle(color: mutedColor(context)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        SectionTitle(
          state.t('Personal information', 'Información personal'),
          trailing: _editing
              ? null
              : OutlinedButton.icon(
                  key: const Key('editProfile'),
                  onPressed: () => setState(() {
                    _editing = true;
                    _saved = false;
                  }),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(state.t('Edit', 'Editar')),
                ),
        ),
        SafeLabPanel(
          child: _editing
              ? ProfileForm(
                  state: state,
                  user: user,
                  gateway: widget.gateway,
                  onSave: widget.onSave,
                  onSaved: () => setState(() {
                    _editing = false;
                    _saved = true;
                  }),
                  onCancel: () => setState(() => _editing = false),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final (label, value) in rows)
                      DataRowItem(
                        label: label,
                        value: value.isEmpty ? '—' : value,
                      ),
                    if (_saved)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          state.t('Changes saved.', 'Cambios guardados.'),
                          style: TextStyle(color: accentColor(context)),
                        ),
                      ),
                  ],
                ),
        ),
        if (!_editing && onOpenSubscription != null) ...[
          const SizedBox(height: 17),
          RecordCard(
            title: state.t('Subscription & billing', 'Suscripción y pagos'),
            subtitle: state.t(
              'Current plan, payment history and upcoming invoice.',
              'Plan actual, historial de pagos y próximo recibo.',
            ),
            onTap: onOpenSubscription,
          ),
        ],
      ],
    );
  }
}
