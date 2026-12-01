import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_state.dart';
import '../../shared/domain/input_problem.dart';
import '../../shared/domain/session_user.dart';
import '../../shared/presentation/error_messages.dart';
import '../../shared/presentation/input_messages.dart';
import '../../shared/presentation/record_action.dart';
import '../application/profile_gateway.dart';
import '../domain/profile_changes.dart';

/// Edition of the profile. Updates of the data do not replace what is typed.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.state,
    required this.user,
    required this.gateway,
    required this.onSave,
    required this.onSaved,
    required this.onCancel,
  });
  final SafeLabState state;
  final SessionUser user;
  final ProfileGateway gateway;

  /// `null` while nothing can be sent.
  final SubmitChange? onSave;
  final VoidCallback onSaved;
  final VoidCallback onCancel;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm>
    with AutomaticKeepAliveClientMixin {
  late final _firstName = TextEditingController(text: widget.user.firstName);
  late final _lastName = TextEditingController(text: widget.user.lastName);
  late final _email = TextEditingController(text: widget.user.email);
  late final _phone = TextEditingController(text: widget.user.phone);
  late final _age = TextEditingController(text: widget.user.age);
  late final _city = TextEditingController(text: widget.user.city);
  late final _jobTitle = TextEditingController(text: widget.user.jobTitle);

  /// The email when the form was opened, to tell whether it was changed.
  late final String _openedEmail;
  bool _saving = false;
  InputProblem? _problem;
  Object? _failure;

  @override
  void initState() {
    super.initState();
    _openedEmail = widget.user.email;
  }

  /// Scrolling the screen must not lose what was typed.
  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    for (final controller in [
      _firstName,
      _lastName,
      _email,
      _phone,
      _age,
      _city,
      _jobTitle,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final save = widget.onSave;
    if (_saving || save == null) return;
    final changes = ProfileChanges(
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      phone: _phone.text.trim(),
      age: _age.text.trim(),
      city: _city.text.trim(),
      jobTitle: _jobTitle.text.trim(),
    );
    // The email is never sent, so it is not checked unless it was changed.
    final problem =
        _email.text.trim().toLowerCase() != _openedEmail.toLowerCase()
        ? InputProblem.emailChange
        : checkProfileChanges(changes);
    setState(() {
      _problem = problem;
      _failure = null;
      _saving = problem == null;
    });
    if (problem != null) return;
    final saved = await save(
      () => widget.gateway.update(changes),
      onFailure: (error) => _failure = error,
    );
    if (!mounted) return;
    if (saved) {
      widget.onSaved();
    } else {
      setState(() => _saving = false);
    }
  }

  Widget _field(
    String key,
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextField(
      key: Key(key),
      controller: controller,
      keyboardType: keyboard,
      inputFormatters: formatters,
      readOnly: _saving,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(labelText: label),
    ),
  );

  static List<TextInputFormatter> _digits(int max) => [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(max),
  ];

  static List<TextInputFormatter> _max(int length) => [
    LengthLimitingTextInputFormatter(length),
  ];

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final t = widget.state.t;
    final problem = _problem;
    final failure = _failure;
    final message = problem != null
        ? describeProblem(problem, t)
        : failure != null
        ? describeFailedChange(failure, t)
        : widget.onSave == null && !_saving
        ? t(
            'Changes cannot be saved right now.',
            'Ahora no se pueden guardar cambios.',
          )
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(
          'profileFirstNames',
          _firstName,
          t('First names', 'Nombres'),
          formatters: _max(70),
        ),
        _field(
          'profileLastNames',
          _lastName,
          t('Last names', 'Apellidos'),
          formatters: _max(70),
        ),
        _field(
          'profileEmail',
          _email,
          t('Email', 'Correo'),
          keyboard: TextInputType.emailAddress,
          formatters: _max(254),
        ),
        _field(
          'profilePhone',
          _phone,
          t('Mobile phone', 'Celular'),
          keyboard: TextInputType.phone,
          formatters: _digits(15),
        ),
        _field(
          'profileAge',
          _age,
          t('Age (optional)', 'Edad (opcional)'),
          keyboard: TextInputType.number,
          formatters: _digits(3),
        ),
        _field(
          'profileCity',
          _city,
          t('City (optional)', 'Ciudad (opcional)'),
          formatters: _max(60),
        ),
        _field(
          'profileJobTitle',
          _jobTitle,
          t('Job title (optional)', 'Cargo (opcional)'),
          formatters: _max(60),
        ),
        if (message != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Semantics(
              liveRegion: true,
              child: Text(
                message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          alignment: WrapAlignment.end,
          children: [
            OutlinedButton(
              onPressed: _saving ? null : widget.onCancel,
              child: Text(t('Cancel', 'Cancelar')),
            ),
            FilledButton(
              key: const Key('saveProfile'),
              onPressed: _saving || widget.onSave == null ? null : _save,
              child: Text(
                _saving ? t('Saving...', 'Guardando...') : t('Save', 'Guardar'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
