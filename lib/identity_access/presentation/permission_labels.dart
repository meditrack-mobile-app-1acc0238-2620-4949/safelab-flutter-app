import '../../shared/presentation/error_messages.dart';

/// Name of a group of permissions, as the Android app writes it.
String permissionGroupName(String group, Translate t) => switch (group) {
  'users' => t('Users', 'Usuarios'),
  'assets' => t('Facilities and assets', 'Sedes y activos'),
  'sensors' => t('Sensors', 'Sensores'),
  'maintenance' => t('Maintenance', 'Mantenimiento'),
  'incidents' => t('Alerts and incidents', 'Alertas e incidentes'),
  'compliance' => t('Environmental compliance', 'Cumplimiento ambiental'),
  'actuation' => t('Remote control', 'Control remoto'),
  'dashboard' => t('Dashboard', 'Panel principal'),
  'reports' => t('Reports', 'Reportes'),
  'audit' => t('Audit trail', 'Auditoría'),
  _ => group,
};

/// Name and description of a permission, as the Android app writes them.
(String, String) permissionTexts(String permission, Translate t) =>
    switch (permission) {
      'users.view' => (
        t('View employees', 'Consultar empleados'),
        t(
          'View the employee directory for the organization.',
          'Ver la lista de empleados de su organización.',
        ),
      ),
      'users.invite' => (
        t('Invite employees', 'Invitar empleados'),
        t(
          'Issue invitations to new staff.',
          'Enviar invitaciones a nuevos colaboradores.',
        ),
      ),
      'users.permissions.manage' => (
        t('Manage permissions', 'Administrar permisos'),
        t(
          'Edit employee permissions and assignments.',
          'Cambiar permisos y asignaciones de los empleados.',
        ),
      ),
      'assets.view' => (
        t('View assets', 'Consultar activos'),
        t(
          'View assigned facilities, areas and equipment.',
          'Ver sedes, áreas y equipos asignados.',
        ),
      ),
      'assets.manage' => (
        t('Manage assets', 'Administrar activos'),
        t(
          'Create and update authorized equipment.',
          'Registrar y actualizar activos autorizados.',
        ),
      ),
      'sensors.view' => (
        t('View sensors', 'Consultar sensores'),
        t(
          'Read sensors and telemetry for assigned resources.',
          'Ver sensores y lecturas de los recursos asignados.',
        ),
      ),
      'sensors.configure' => (
        t('Configure sensors', 'Configurar sensores'),
        t(
          'Update settings for authorized sensors.',
          'Cambiar parámetros de sensores autorizados.',
        ),
      ),
      'maintenance.view' => (
        t('View maintenance', 'Consultar mantenimiento'),
        t(
          'Read equipment condition and maintenance history.',
          'Consultar historial y estado del mantenimiento.',
        ),
      ),
      'maintenance.manage' => (
        t('Manage maintenance', 'Gestionar mantenimiento'),
        t(
          'Record and update maintenance jobs.',
          'Registrar y actualizar intervenciones de equipos.',
        ),
      ),
      'incidents.view' => (
        t('View incidents', 'Consultar incidentes'),
        t(
          'See permitted alerts and incidents.',
          'Revisar alertas e incidentes autorizados.',
        ),
      ),
      'incidents.create' => (
        t('Create incidents', 'Registrar incidentes'),
        t(
          'Report incidents for assigned equipment.',
          'Registrar nuevas incidencias de los equipos asignados.',
        ),
      ),
      'alerts.acknowledge' => (
        t('Acknowledge alerts', 'Reconocer alertas'),
        t(
          'Acknowledge assigned alerts.',
          'Confirmar recepción de alertas asignadas.',
        ),
      ),
      'incidents.resolve' => (
        t('Resolve incidents', 'Resolver incidentes'),
        t(
          'Close and resolve authorized incidents.',
          'Registrar la resolución y cierre de incidentes.',
        ),
      ),
      'compliance.view' => (
        t('View compliance', 'Consultar cumplimiento'),
        t(
          'Review environmental rules and evaluations.',
          'Consultar reglas y evaluaciones ambientales.',
        ),
      ),
      'compliance.manage' => (
        t('Manage compliance', 'Gestionar cumplimiento'),
        t(
          'Maintain environmental rules and evidence.',
          'Administrar reglas ambientales y evidencias.',
        ),
      ),
      'actuation.view' => (
        t('View remote controls', 'Consultar control remoto'),
        t(
          'View controllers and command history.',
          'Consultar controladores e historial de comandos.',
        ),
      ),
      'actuation.execute' => (
        t('Execute remote actions', 'Ejecutar control remoto'),
        t(
          'Request commands on authorized devices.',
          'Solicitar comandos sobre dispositivos autorizados.',
        ),
      ),
      'dashboard.view' => (
        t('View dashboard', 'Consultar panel principal'),
        t(
          'See assigned resource indicators.',
          'Ver indicadores de los recursos asignados.',
        ),
      ),
      'reports.view' => (
        t('View reports', 'Consultar reportes'),
        t(
          'Browse organization reports and analytics.',
          'Consultar análisis y reportes de la organización.',
        ),
      ),
      'reports.export' => (
        t('Export reports', 'Exportar reportes'),
        t('Download authorized reports.', 'Descargar reportes autorizados.'),
      ),
      'audit.view' => (
        t('View audit trail', 'Consultar auditoría'),
        t(
          'View activities and audit history.',
          'Ver registros de actividades y trazabilidad.',
        ),
      ),
      _ => (permission, ''),
    };
