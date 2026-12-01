import '../domain/input_problem.dart';
import 'error_messages.dart';

String describeProblem(InputProblem problem, Translate t) => switch (problem) {
  InputProblem.missingNameOrFacility => t(
    'Enter a name and select an assigned facility.',
    'Ingresa el nombre y selecciona una sede asignada.',
  ),
  InputProblem.equipmentRequired => t(
    'An authorized piece of equipment is needed to register this.',
    'Se necesita un equipo autorizado para registrarlo.',
  ),
  InputProblem.assetNameLength => t(
    'The name must have 3 to 120 characters.',
    'El nombre debe tener entre 3 y 120 caracteres.',
  ),
  InputProblem.assetFields => t(
    'Name (3 to 120 characters), category and facility are required.',
    'Se requieren nombre (de 3 a 120 caracteres), categoría y sede.',
  ),
  InputProblem.inspectionDate => t(
    'Date format must be YYYY-MM-DD',
    'La fecha debe ser AAAA-MM-DD',
  ),
  InputProblem.responsibleNotAllowed => t(
    'Select an employee from the facility.',
    'Selecciona un empleado autorizado para la sede.',
  ),
  InputProblem.incidentDescriptionLength => t(
    'The description must have 8 to 500 characters.',
    'La descripción debe tener entre 8 y 500 caracteres.',
  ),
  InputProblem.sensorRange => t(
    'Invalid name or threshold range',
    'Nombre o umbrales incorrectos',
  ),
  InputProblem.readingNotNumeric => t(
    'Reading must be numeric',
    'La lectura debe ser numérica',
  ),
  InputProblem.platformReadingOutOfRange => t(
    'The server cannot record a reading outside the limits from a platform account.',
    'El servidor no puede registrar una lectura fuera de los límites desde una cuenta de plataforma.',
  ),
  InputProblem.names => t(
    'Enter valid names (letters only).',
    'Ingresa nombres válidos (solo letras).',
  ),
  InputProblem.phone => t(
    'Invalid phone number.',
    'Número de celular inválido.',
  ),
  InputProblem.email => t('Invalid email.', 'Correo inválido.'),
  InputProblem.password => t(
    'Check the password rules and confirmation.',
    'Verifica las reglas y confirmación de contraseña.',
  ),
  InputProblem.invitationCode => t(
    'Enter the invitation code.',
    'Ingresa el código de invitación.',
  ),
  InputProblem.companyDetails => t(
    'Review the company details, RUC and corporate email.',
    'Verifica la empresa, el RUC y el correo corporativo.',
  ),
  InputProblem.termsNotAccepted => t(
    'Accept the Terms and Conditions to create your account.',
    'Acepta los Términos y condiciones para crear tu cuenta.',
  ),
  InputProblem.profileFirstNames => t(
    'Use letters only for first names (2–70 characters).',
    'Escribe solo letras en nombres (2–70 caracteres).',
  ),
  InputProblem.profileLastNames => t(
    'Use letters only for last names (2–70 characters).',
    'Escribe solo letras en apellidos (2–70 caracteres).',
  ),
  InputProblem.profilePhone => t(
    'Enter 9 to 15 digits for the mobile phone.',
    'Ingresa de 9 a 15 dígitos para el celular.',
  ),
  InputProblem.age => t(
    'Age must be between 18 and 120, or left blank.',
    'La edad debe estar entre 18 y 120, o dejarse vacía.',
  ),
  InputProblem.city => t(
    'City must contain letters only (2–60 characters).',
    'La ciudad debe contener solo letras (2–60 caracteres).',
  ),
  InputProblem.jobTitle => t(
    'Job title must contain letters only (2–60 characters).',
    'El cargo debe contener solo letras (2–60 caracteres).',
  ),
  InputProblem.emailChange => t(
    'Email changes are not enabled in this API version.',
    'El cambio de correo no está habilitado en esta versión de la API.',
  ),
};
