import 'error_messages.dart';

/// Name of a role, as the Android app writes it. Unknown roles keep their key.
String roleName(String role, Translate t) => switch (role) {
  'platformAdmin' => t('SafeLab Administrator', 'Administrador SafeLab'),
  'organizationAdmin' => t('General Manager', 'Gerente general'),
  'bioclinicalCoordinator' => t(
    'Bioclinical Coordinator',
    'Coordinador bioclínico',
  ),
  'labTechnician' => t('Laboratory Technician', 'Técnico de laboratorio'),
  'pharmaOperationsCoordinator' => t(
    'Pharmaceutical Coordinator',
    'Coordinador farmacéutico',
  ),
  'pharmaTechnician' => t('Pharmaceutical Technician', 'Técnico farmacéutico'),
  'complianceOfficer' => t('Quality Officer', 'Responsable de calidad'),
  'maintenanceOperator' => t(
    'Maintenance Technician',
    'Técnico de mantenimiento',
  ),
  _ => role,
};
