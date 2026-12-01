import '../../shared/domain/data_record.dart';
import '../../shared/domain/session_user.dart';

bool canToggleRules(SessionUser user) => user.can(Permissions.complianceManage);

/// The status a rule changes to: active ones are paused, the rest activated.
String toggledRuleStatus(DataRecord rule) =>
    rule.status == 'active' ? 'paused' : 'active';
