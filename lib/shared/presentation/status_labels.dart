import '../domain/workspace.dart';
import 'error_messages.dart';

/// Meaning of a status, which decides its color.
enum StatusTone { good, caution, critical, neutral }

const _good = {
  'active', 'normal', 'online', 'ready', 'paid', 'reviewed', 'compliant',
  'confirmed', 'resolved', 'completed', //
};
const _caution = {
  'pending', 'scheduled', 'upcoming', 'in progress', 'acknowledged',
  'maintenance', 'offline', 'warning', 'pending_email_verification',
  'pending_corporate_verification', //
};
const _critical = {
  'critical', 'violation', 'open', 'suspended', 'blocked', 'overdue',
  'out_of_range', 'active_alert', //
};

/// Same groups as the Android app.
StatusTone statusTone(String value, RecordCollection? collection) {
  final status = value.toLowerCase();
  // "Active" is bad news for an alert and good news for a rule or a user.
  const problems = {
    RecordCollection.alerts,
    RecordCollection.incidents,
    RecordCollection.complianceViolations,
  };
  if (status == 'active' && problems.contains(collection)) {
    return StatusTone.critical;
  }
  if (_good.contains(status)) return StatusTone.good;
  if (_critical.contains(status)) return StatusTone.critical;
  if (_caution.contains(status)) return StatusTone.caution;
  return StatusTone.neutral;
}

/// Name of a status in the language of the app. Unknown ones keep their text.
String statusLabel(String value, Translate t) => switch (value.toLowerCase()) {
  'active' => t('Active', 'Activo'),
  'pending' => t('Pending', 'Pendiente'),
  'paid' => t('Paid', 'Pagado'),
  'upcoming' => t('Upcoming', 'Próximo'),
  'offline' => t('Offline', 'Desconectado'),
  'online' => t('Online', 'Conectado'),
  'normal' => t('Normal', 'Normal'),
  'ready' => t('Ready', 'Listo'),
  'open' => t('Open', 'Abierto'),
  'reviewed' => t('Reviewed', 'Revisado'),
  'violation' => t('Violation', 'Incumplimiento'),
  'compliant' => t('Compliant', 'Conforme'),
  'resolved' => t('Resolved', 'Resuelto'),
  'critical' => t('Critical', 'Crítico'),
  'scheduled' => t('Scheduled', 'Programado'),
  'maintenance' => t('Maintenance', 'Mantenimiento'),
  'blocked' => t('Blocked', 'Bloqueado'),
  'cancelled' => t('Cancelled', 'Cancelado'),
  'in progress' || 'in_progress' => t('In progress', 'En progreso'),
  'acknowledged' => t('Acknowledged', 'Reconocido'),
  // Android shows these as the server writes them, also in Spanish.
  'out-of-range' => t('Out-of-range', 'Fuera de rango'),
  'disconnected' => t('Disconnected', 'Sin conexión'),
  'warning' => t('Warning', 'Advertencia'),
  'investigating' => t('Investigating', 'En investigación'),
  'closed' => t('Closed', 'Cerrado'),
  'completed' => t('Completed', 'Completado'),
  'draft' => t('Draft', 'Borrador'),
  'paused' => t('Paused', 'En pausa'),
  'completed-simulated' => t('Completed-simulated', 'Completado (simulado)'),
  'escalated' => t('Escalated', 'Escalado'),
  'used' => t('Used', 'Usada'),
  'expired' => t('Expired', 'Vencida'),
  'pending_email_verification' => t(
    'Pending email verification',
    'Pendiente de verificar el correo',
  ),
  'pending_corporate_verification' => t(
    'Pending company verification',
    'Pendiente de verificar la empresa',
  ),
  'confirmed-sample' => t('Confirmed-sample', 'Confirmado (muestra)'),
  'cancelled-sample' => t('Cancelled-sample', 'Cancelado (muestra)'),
  _ => value.isEmpty ? value : '${value[0].toUpperCase()}${value.substring(1)}',
};
