import '../../shared/application/api_client.dart';
import '../application/compliance_gateway.dart';

/// [ComplianceGateway] over the SafeLab API.
class ComplianceApi implements ComplianceGateway {
  const ComplianceApi(this._client);

  final ApiClient _client;

  @override
  Future<void> setRuleStatus(String ruleId, String status) => _client.send(
    ApiMethod.patch,
    '/environmentalcompliance/rules/${Uri.encodeComponent(ruleId)}',
    body: {'status': status},
  );
}
