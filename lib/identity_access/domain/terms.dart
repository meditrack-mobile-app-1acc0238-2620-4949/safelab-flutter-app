/// Terms and Conditions a person accepts to register.
library;

/// One numbered part of the terms.
class TermsSection {
  const TermsSection(this.title, this.paragraphs);

  final String title;
  final List<String> paragraphs;
}

class Terms {
  const Terms({
    required this.title,
    required this.version,
    required this.date,
    required this.isDraft,
    required this.sections,
  });

  final String title;
  final String version;
  final String date;

  /// A draft is shown as such and is not the final text.
  final bool isDraft;
  final List<TermsSection> sections;

  /// Details still to be filled in, written between square brackets. A final
  /// version has none.
  List<String> get placeholders {
    final texts = [
      title,
      version,
      date,
      for (final section in sections) ...[section.title, ...section.paragraphs],
    ];
    return [
      for (final text in texts)
        for (final match in RegExp(r'\[[^\]]*\]').allMatches(text)) match[0]!,
    ];
  }
}

/// The terms in the language of the app. Both texts are drafts under review and
/// say the same. The API does not store the acceptance: the app requires it
/// before registering.
Terms safeLabTerms({required bool spanish}) =>
    spanish ? spanishTerms : englishTerms;

const spanishTerms = Terms(
  title: 'Términos y Condiciones de SafeLab',
  version: '0.1',
  date: '[fecha]',
  isDraft: true,
  sections: [
    TermsSection('Qué es SafeLab', [
      'Aplicación de apoyo al monitoreo de la cadena de frío en laboratorios y empresas farmacéuticas. Es un proyecto académico desarrollado por [nombre del equipo]. No es un dispositivo médico ni un sistema certificado, y no reemplaza los controles de calidad, las revisiones presenciales ni las obligaciones regulatorias de tu organización. Contacto: [correo].',
    ]),
    TermsSection('Aceptación', [
      'Para registrarte debes leer y aceptar estos términos. Si no estás de acuerdo, no completes el registro.',
    ]),
    TermsSection('Cuenta', [
      'Entrega información verdadera, protege tu contraseña y no compartas tu cuenta ni tus códigos de invitación. Una cuenta nueva queda pendiente de verificación y puede no activarse. Tu organización administra tus permisos.',
    ]),
    TermsSection('Uso permitido', [
      'No intentes acceder a datos de otras organizaciones, evadir permisos, alterar registros sin autorización ni interferir con el servicio.',
    ]),
    TermsSection('Límites actuales', [
      'Los datos se actualizan mientras la app está abierta y con conexión; no recibirás avisos con la app cerrada. Sin conexión puedes ver una copia de solo lectura con su fecha, que puede estar desactualizada. El control remoto es simulado y no acciona equipos. Los reportes registran sus datos, pero no generan archivos. Las invitaciones no se envían por correo y no hay recuperación de contraseña en la app. El servicio puede demorar o no estar disponible.',
    ]),
    TermsSection('Datos que tratamos', [
      'Nombres, apellidos, correo, celular y contraseña (el servidor la guarda como hash, no en texto); datos de la empresa (razón social, RUC, rubro y correo corporativo); rol, permisos y asignaciones; de forma opcional edad, ciudad y cargo; y registros de actividad para trazabilidad.',
    ]),
    TermsSection('Finalidad y ubicación', [
      'Se usan para autenticarte, aplicar permisos, operar el monitoreo y mantener la trazabilidad. Se almacenan en un proveedor de alojamiento en la nube [confirmar proveedor, región y flujo transfronterizo].',
    ]),
    TermsSection('En tu dispositivo', [
      'Se guardan el idioma, el tema y una copia de solo lectura de sensores, equipos y alertas, que se borra al cerrar sesión o al invalidarse la sesión. No se guardan contraseñas ni tokens de sesión.',
    ]),
    TermsSection('Tus derechos', [
      'Conforme a la Ley N.° 29733, de Protección de Datos Personales, y su Reglamento (D.S. N.° 016-2024-JUS), puedes solicitar acceso, rectificación, cancelación u oposición escribiendo a [correo]. La app no elimina cuentas por sí misma. Conservación: [plazo].',
    ]),
    TermsSection('Responsabilidad ética', [
      'El equipo se guía por:',
      '• Código de Ética de ACM (2018): contribuir al bienestar (1.1), evitar daños (1.2), honestidad sobre capacidades y límites (1.3), no discriminar (1.4), privacidad (1.6), confidencialidad (1.7), evaluación de riesgos (2.5) y seguridad (2.9).',
      '• Código de Ética de Ingeniería de Software de IEEE-CS/ACM (5.2): actuar en interés público, respetar la privacidad (3.12) y usar datos precisos, obtenidos y empleados de forma lícita y autorizada (3.13).',
      '• Código de Ética del Colegio de Ingenieros del Perú: servicio a la sociedad y prioridad de la seguridad (art. 14), veracidad (art. 27), deberes con la sociedad (art. 29) y reserva de la información confidencial (art. 45).',
      'Si detectas un error que afecte la seguridad de muestras, productos o datos, infórmalo a [correo] y aplica los procedimientos de tu organización.',
    ]),
    TermsSection('Responsabilidad', [
      'Las decisiones sobre muestras, productos y equipos corresponden a personal calificado, que debe verificar la información en la fuente. Nada en estos términos limita derechos que la ley reconoce.',
    ]),
    TermsSection('Cambios y ley aplicable', [
      'Los cambios se publicarán con una nueva versión y fecha. Rigen las leyes del Perú.',
    ]),
  ],
);

const englishTerms = Terms(
  title: 'SafeLab Terms and Conditions',
  version: '0.1',
  date: '[date]',
  isDraft: true,
  sections: [
    TermsSection('What SafeLab is', [
      'An application that supports cold chain monitoring in laboratories and pharmaceutical companies. It is an academic project developed by [team name]. It is not a medical device or a certified system, and it does not replace the quality controls, on-site checks or regulatory obligations of your organization. Contact: [email].',
    ]),
    TermsSection('Acceptance', [
      'To register you must read and accept these terms. If you do not agree, do not complete the registration.',
    ]),
    TermsSection('Account', [
      'Provide truthful information, protect your password and do not share your account or your invitation codes. A new account stays pending verification and may not be activated. Your organization manages your permissions.',
    ]),
    TermsSection('Permitted use', [
      'Do not try to access the data of other organizations, bypass permissions, alter records without authorization or interfere with the service.',
    ]),
    TermsSection('Current limits', [
      'Data is updated while the app is open and connected; you will not receive notifications while the app is closed. Without a connection you can see a read-only copy with its date, which may be out of date. Remote control is simulated and operates no equipment. Reports record their data but generate no files. Invitations are not sent by email and the app has no password recovery. The service may be slow or unavailable.',
    ]),
    TermsSection('Data we process', [
      'First names, last names, email, mobile number and password (the server stores it as a hash, not as text); company data (legal name, RUC taxpayer number, segment and corporate email); role, permissions and assignments; optionally age, city and job title; and activity records for traceability.',
    ]),
    TermsSection('Purpose and location', [
      'The data is used to authenticate you, apply permissions, run the monitoring and keep traceability. It is stored with a cloud hosting provider [confirm provider, region and cross-border transfer].',
    ]),
    TermsSection('On your device', [
      'The language, the theme and a read-only copy of sensors, equipment and alerts are stored; the copy is deleted when you sign out or the session stops being valid. Passwords and session tokens are not stored.',
    ]),
    TermsSection('Your rights', [
      'Under Law No. 29733, the Peruvian Personal Data Protection Law, and its Regulation (Supreme Decree No. 016-2024-JUS), you may request access, rectification, cancellation or objection by writing to [email]. The app does not delete accounts by itself. Retention: [retention period].',
    ]),
    TermsSection('Ethical responsibility', [
      'The team follows:',
      '• ACM Code of Ethics (2018): contributing to well-being (1.1), avoiding harm (1.2), honesty about capabilities and limits (1.3), not discriminating (1.4), privacy (1.6), confidentiality (1.7), risk assessment (2.5) and security (2.9).',
      '• IEEE-CS/ACM Software Engineering Code of Ethics (5.2): acting in the public interest, respecting privacy (3.12) and using accurate data, obtained and used in a lawful and authorized way (3.13).',
      '• Code of Ethics of the College of Engineers of Peru (Colegio de Ingenieros del Perú): service to society and priority of safety (art. 14), truthfulness (art. 27), duties to society (art. 29) and protection of confidential information (art. 45).',
      'If you find an error that affects the safety of samples, products or data, report it to [email] and apply the procedures of your organization.',
    ]),
    TermsSection('Liability', [
      'Decisions about samples, products and equipment belong to qualified staff, who must verify the information at its source. Nothing in these terms limits rights recognized by law.',
    ]),
    TermsSection('Changes and applicable law', [
      'Changes will be published with a new version and date. The laws of Peru apply.',
    ]),
  ],
);
