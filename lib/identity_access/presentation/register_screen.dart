import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/app_state.dart';
import '../../app/app_theme.dart';
import '../../app/appearance_controls.dart';
import '../../shared/domain/input_problem.dart';
import '../../shared/presentation/error_messages.dart';
import '../../shared/presentation/input_messages.dart';
import '../../shared/widgets/safelab_widgets.dart';
import '../application/registration_gateway.dart';
import '../domain/registration.dart';

/// Registration of a company, or of a person with an invitation.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.state,
    required this.gateway,
    required this.onBackToLogin,
    required this.onOpenTerms,
    required this.onToggleTheme,
    required this.onToggleLanguage,
  });
  final SafeLabState state;
  final RegistrationGateway gateway;
  final VoidCallback onBackToLogin;
  final VoidCallback onOpenTerms;
  final VoidCallback onToggleTheme;
  final VoidCallback onToggleLanguage;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _company = TextEditingController();
  final _ruc = TextEditingController();
  final _corporateEmail = TextEditingController();
  final _code = TextEditingController();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();

  bool _invited = false;
  String _segment = companySegmentKeys.first;
  bool _showPassword = false;
  bool _accepted = false;
  bool _saving = false;
  InputProblem? _problem;
  Object? _failure;

  /// Reference of the account, once it was created.
  String? _reference;

  @override
  void dispose() {
    for (final controller in [
      _company,
      _ruc,
      _corporateEmail,
      _code,
      _firstName,
      _lastName,
      _phone,
      _email,
      _password,
      _confirmation,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Checks the fields and sends them once. Nothing is sent without accepting
  /// the terms.
  Future<void> _submit() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    final firstName = _firstName.text.trim();
    final lastName = _lastName.text.trim();
    final InputProblem? problem;
    final Future<String> Function() send;
    if (_invited) {
      final data = InvitationRegistration(
        code: _code.text.trim().toUpperCase(),
        firstName: firstName,
        lastName: lastName,
        phone: _phone.text,
        password: _password.text,
      );
      problem = checkInvitationRegistration(data, _confirmation.text);
      send = () => widget.gateway.registerInvited(data);
    } else {
      final data = CompanyRegistration(
        companyName: _company.text.trim(),
        ruc: _ruc.text,
        segment: _segment,
        corporateEmail: _corporateEmail.text.trim(),
        firstName: firstName,
        lastName: lastName,
        phone: _phone.text,
        email: _email.text.trim(),
        password: _password.text,
      );
      problem = checkCompanyRegistration(data, _confirmation.text);
      send = () => widget.gateway.registerCompany(data);
    }
    final blocked =
        problem ?? (_accepted ? null : InputProblem.termsNotAccepted);
    setState(() {
      _problem = blocked;
      _failure = null;
      _saving = blocked == null;
    });
    if (blocked != null) return;
    try {
      final reference = await send();
      if (!mounted) return;
      _password.clear();
      _confirmation.clear();
      setState(() => _reference = reference);
    } on Exception catch (error) {
      if (mounted) setState(() => _failure = error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(
    String key,
    TextEditingController controller,
    String label, {
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    bool secret = false,
  }) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: TextField(
      key: Key(key),
      controller: controller,
      keyboardType: keyboard,
      inputFormatters: formatters,
      obscureText: secret && !_showPassword,
      autocorrect: false,
      enableSuggestions: !secret,
      readOnly: _saving,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(labelText: label),
    ),
  );

  static List<TextInputFormatter> _digits(int max) => [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(max),
  ];

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 17),
    child: Semantics(
      header: true,
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w800)),
    ),
  );

  Widget _kind(bool invited, String label) {
    void choose() => setState(() {
      _invited = invited;
      _problem = null;
      _failure = null;
    });
    final child = Text(label);
    return Semantics(
      selected: _invited == invited,
      child: _invited == invited
          ? FilledButton(onPressed: _saving ? null : choose, child: child)
          : OutlinedButton(onPressed: _saving ? null : choose, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final reference = _reference;
    return PopScope(
      // The answer of a registration on its way must not be lost.
      canPop: !_saving,
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 7, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    ThemeToggleButton(
                      state: state,
                      onPressed: widget.onToggleTheme,
                    ),
                    LanguageToggleButton(
                      state: state,
                      onPressed: widget.onToggleLanguage,
                    ),
                  ],
                ),
                if (reference == null)
                  ..._form(context)
                else
                  ..._created(reference),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _created(String reference) {
    final t = widget.state.t;
    return [
      const SizedBox(height: 17),
      Semantics(
        liveRegion: true,
        child: HeroPanel(
          title: t(
            'Account pending activation',
            'Cuenta pendiente de activación',
          ),
          subtitle:
              '${t('Account pending verification. Reference: ', 'Cuenta pendiente de verificación. Referencia: ')}'
              '$reference',
        ),
      ),
      const SizedBox(height: 17),
      FilledButton(
        onPressed: widget.onBackToLogin,
        child: Text(t('Continue', 'Continuar')),
      ),
    ];
  }

  List<Widget> _form(BuildContext context) {
    final t = widget.state.t;
    final problem = _problem;
    final failure = _failure;
    return [
      const SizedBox(height: 8),
      Semantics(
        header: true,
        child: Text(
          t('Create your SafeLab account', 'Crea tu cuenta SafeLab'),
          style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        t(
          'Register your organization or join an existing one.',
          'Registra tu empresa o únete a una existente.',
        ),
        style: TextStyle(color: mutedColor(context)),
      ),
      const SizedBox(height: 13),
      SafeLabPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _kind(false, t('Register a company', 'Registrar empresa')),
                _kind(true, t('I have an invitation', 'Tengo una invitación')),
              ],
            ),
            if (_invited) ...[
              _heading(t('Invitation details', 'Datos de la invitación')),
              _field(
                'invitationCode',
                _code,
                t('Invitation code', 'Código de invitación'),
                formatters: [
                  TextInputFormatter.withFunction(
                    (_, value) => value.copyWith(
                      text: value.text.toUpperCase(),
                      composing: TextRange.empty,
                    ),
                  ),
                ],
              ),
            ] else ...[
              _heading(t('Company information', 'Información empresarial')),
              _field(
                'companyName',
                _company,
                t('Legal company name', 'Razón social'),
                formatters: [LengthLimitingTextInputFormatter(140)],
              ),
              _field(
                'ruc',
                _ruc,
                'RUC',
                keyboard: TextInputType.number,
                formatters: _digits(11),
              ),
              _heading(t('Business segment', 'Segmento empresarial')),
              Wrap(
                spacing: 8,
                children: [
                  for (final segment in companySegmentKeys)
                    ChoiceChip(
                      label: Text(
                        segment == 'laboratory'
                            ? t('Clinical laboratory', 'Laboratorio clínico')
                            : t('Pharmaceutical', 'Farmacéutica'),
                      ),
                      selected: _segment == segment,
                      onSelected: _saving
                          ? null
                          : (_) => setState(() => _segment = segment),
                    ),
                ],
              ),
              _field(
                'corporateEmail',
                _corporateEmail,
                t(
                  'Corporate verification email',
                  'Correo de verificación empresarial',
                ),
                keyboard: TextInputType.emailAddress,
              ),
            ],
            const SizedBox(height: 17),
            const Divider(),
            _heading(t('Personal information', 'Información personal')),
            _field(
              'firstName',
              _firstName,
              t('First names', 'Nombres'),
              formatters: [LengthLimitingTextInputFormatter(70)],
            ),
            _field(
              'lastName',
              _lastName,
              t('Last names', 'Apellidos'),
              formatters: [LengthLimitingTextInputFormatter(70)],
            ),
            _field(
              'phone',
              _phone,
              t('Mobile phone', 'Celular'),
              keyboard: TextInputType.phone,
              formatters: _digits(15),
            ),
            if (_invited)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  t(
                    'The invitation email is used automatically.',
                    'El correo de la invitación se utiliza automáticamente.',
                  ),
                  style: TextStyle(color: mutedColor(context), fontSize: 13),
                ),
              )
            else
              _field(
                'email',
                _email,
                t('Email', 'Correo'),
                keyboard: TextInputType.emailAddress,
              ),
            _field(
              'password',
              _password,
              t('Password', 'Contraseña'),
              secret: true,
            ),
            _field(
              'confirmation',
              _confirmation,
              t('Confirm password', 'Confirmar contraseña'),
              secret: true,
            ),
            CheckboxListTile(
              value: _showPassword,
              onChanged: (value) =>
                  setState(() => _showPassword = value ?? false),
              title: Text(t('Show password', 'Mostrar contraseña')),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            Text(
              t(
                '10+ characters, including a letter, a number and one of @ % & \$.',
                '10 o más caracteres: una letra, un número y uno de @ % & \$.',
              ),
              style: TextStyle(color: mutedColor(context), fontSize: 13),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const Key('acceptTerms'),
              value: _accepted,
              onChanged: _saving
                  ? null
                  : (value) => setState(() => _accepted = value ?? false),
              title: Text(
                t(
                  'I have read and accept the Terms and Conditions',
                  'He leído y acepto los Términos y condiciones',
                ),
              ),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            TextButton(
              onPressed: widget.onOpenTerms,
              child: Text(
                t(
                  'Read the Terms and Conditions',
                  'Leer los Términos y condiciones',
                ),
              ),
            ),
            if (problem != null || failure != null) ...[
              const SizedBox(height: 8),
              Semantics(
                liveRegion: true,
                child: Text(
                  problem != null
                      ? describeProblem(problem, t)
                      : describeFailedChange(failure!, t),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ],
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('createAccount'),
              onPressed: _saving ? null : _submit,
              child: Text(
                _saving
                    ? t('Creating account...', 'Creando cuenta...')
                    : t('Create account', 'Crear cuenta'),
              ),
            ),
            TextButton(
              onPressed: _saving ? null : widget.onBackToLogin,
              child: Text(
                t(
                  'Already have an account? Sign in',
                  '¿Ya tienes cuenta? Iniciar sesión',
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }
}
