/// Port for the changes of environmental rules.
abstract interface class ComplianceGateway {
  /// [status] is `active` or `paused`.
  Future<void> setRuleStatus(String ruleId, String status);
}
