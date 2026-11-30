import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../../shared/domain/session_user.dart';
import '../../shared/presentation/role_names.dart';
import '../../shared/widgets/safelab_widgets.dart';

/// Personal information of the signed-in user. Editing is not available yet.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.state,
    required this.user,
    this.onOpenSubscription,
  });
  final SafeLabState state;
  final SessionUser user;

  /// Offered to the general manager only.
  final VoidCallback? onOpenSubscription;

  @override
  Widget build(BuildContext context) {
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
                  'View your personal information.',
                  'Consulta tus datos personales.',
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
        SectionTitle(state.t('Personal information', 'Información personal')),
        SafeLabPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (label, value) in rows)
                DataRowItem(label: label, value: value.isEmpty ? '—' : value),
            ],
          ),
        ),
        if (onOpenSubscription != null) ...[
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
