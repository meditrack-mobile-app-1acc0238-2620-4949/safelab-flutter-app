import 'package:flutter/material.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../../core/demo_store.dart';
import '../../shared/widgets/safelab_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.state, required this.onSave});
  final SafeLabState state;

  /// Returns `false` if the changes are rejected.
  final bool Function(ProfileDraft draft) onSave;

  Future<void> _edit(BuildContext context) async {
    final draft = await showDialog<ProfileDraft>(
      context: context,
      builder: (_) => _EditProfileDialog(state: state),
    );
    // The screen may be gone by the time the dialog closes.
    if (draft == null || !context.mounted) return;
    if (!onSave(draft)) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          state.t('Saved in memory (demo)', 'Guardado temporalmente (demo)'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = state.user ?? {};
    final name = personName(user);
    final initials = field(user, 'initials', 'SL');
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
                  'Consulta y modifica tu información personal.',
                ),
                style: TextStyle(color: mutedColor(context), fontSize: 15),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundColor: SafeLabPalette.primary,
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '@${field(user, 'username')}',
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
          trailing: OutlinedButton.icon(
            onPressed: () => _edit(context),
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: Text(state.t('Edit', 'Editar')),
          ),
        ),
        SafeLabPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DataRowItem(
                label: state.t('First names', 'Nombres'),
                value: field(user, 'firstName'),
              ),
              DataRowItem(
                label: state.t('Last names', 'Apellidos'),
                value: field(user, 'lastName'),
              ),
              DataRowItem(
                label: state.t('Username', 'Usuario'),
                value: field(user, 'username'),
              ),
              DataRowItem(
                label: state.t('Email', 'Correo'),
                value: field(user, 'email'),
              ),
              DataRowItem(
                label: state.t('Mobile phone', 'Celular'),
                value: field(user, 'phone'),
              ),
              DataRowItem(
                label: state.t('Role', 'Rol'),
                value: roleName(field(user, 'role')),
              ),
              DataRowItem(
                label: state.t('Organization', 'Organización'),
                value: field(user, 'organization'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 17),
        EmptyState(
          message: state.t(
            'This screen stores profile changes only in memory. It does not modify Neon or the production API.',
            'Los cambios del perfil solo permanecen en memoria. No se modifica Neon ni la API pública.',
          ),
        ),
      ],
    );
  }
}

/// Owns the text controllers, so they live exactly as long as the dialog.
class _EditProfileDialog extends StatefulWidget {
  const _EditProfileDialog({required this.state});
  final SafeLabState state;

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController first;
  late final TextEditingController last;
  late final TextEditingController phone;

  @override
  void initState() {
    super.initState();
    final user = widget.state.user ?? {};
    first = TextEditingController(text: field(user, 'firstName', ''));
    last = TextEditingController(text: field(user, 'lastName', ''));
    phone = TextEditingController(text: field(user, 'phone', ''));
  }

  @override
  void dispose() {
    first.dispose();
    last.dispose();
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    return AlertDialog(
      title: Text(
        state.t('Edit profile (local only)', 'Editar perfil (solo local)'),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('profileFirstName'),
              controller: first,
              decoration: InputDecoration(
                labelText: state.t('First names', 'Nombres'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('profileLastName'),
              controller: last,
              decoration: InputDecoration(
                labelText: state.t('Last names', 'Apellidos'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('profilePhone'),
              controller: phone,
              decoration: InputDecoration(
                labelText: state.t('Phone', 'Teléfono'),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(state.t('Cancel', 'Cancelar')),
        ),
        TextButton(
          onPressed: () => Navigator.pop<ProfileDraft>(context, (
            firstName: first.text,
            lastName: last.text,
            phone: phone.text,
          )),
          child: Text(state.t('Save', 'Guardar')),
        ),
      ],
    );
  }
}
