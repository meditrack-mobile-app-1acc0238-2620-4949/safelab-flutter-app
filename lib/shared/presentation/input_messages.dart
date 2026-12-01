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
};
