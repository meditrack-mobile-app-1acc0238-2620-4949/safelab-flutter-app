/// Port to the changes the general manager makes to their company.
abstract interface class AdministrationGateway {
  /// Reserves a seat and returns the code of the invitation.
  Future<String> invite(
    String organizationId, {
    required String email,
    required String role,
    required List<String> facilityIds,
  });

  Future<void> cancelInvitation(String organizationId, String invitationId);

  /// Replaces all the permissions of an employee.
  Future<void> setPermissions(
    String organizationId,
    String userId,
    List<String> permissions,
  );

  /// Replaces the facilities and the resources of an employee.
  Future<void> setAssignments(
    String organizationId,
    String userId, {
    required List<String> facilityIds,
    required List<String> resourceIds,
  });
}
