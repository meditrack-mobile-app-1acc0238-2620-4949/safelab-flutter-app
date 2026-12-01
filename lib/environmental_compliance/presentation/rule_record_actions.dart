import '../../shared/domain/data_record.dart';
import '../../shared/domain/session_user.dart';
import '../../shared/presentation/record_action.dart';
import '../application/compliance_gateway.dart';
import '../domain/rule_actions.dart';

List<RecordAction> ruleRecordActions(
  DataRecord rule,
  SessionUser user,
  ComplianceGateway gateway,
) {
  if (!canToggleRules(user)) return const [];
  final status = toggledRuleStatus(rule);
  final pauses = status == 'paused';
  return [
    RecordAction(
      labelEn: pauses ? 'Pause rule' : 'Activate rule',
      labelEs: pauses ? 'Pausar regla' : 'Activar regla',
      send: () => gateway.setRuleStatus(rule.id, status),
    ),
  ];
}
