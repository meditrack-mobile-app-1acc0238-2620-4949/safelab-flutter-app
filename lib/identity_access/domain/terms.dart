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
    required this.version,
    required this.date,
    required this.isDraft,
    required this.sections,
  });

  final String version;
  final String date;

  /// A draft is shown as such and is not the final text.
  final bool isDraft;
  final List<TermsSection> sections;

  /// Details still to be filled in, written between square brackets. A final
  /// version has none.
  List<String> get placeholders {
    final texts = [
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

/// Draft under review. The English version is written once it is approved. The
/// API does not store the acceptance: the app requires it before registering.
const safeLabTerms = Terms(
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
