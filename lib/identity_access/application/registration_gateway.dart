import '../domain/registration.dart';

/// Port to the public registration endpoints. The new account stays pending
/// until it is verified.
///
/// Both calls return the reference of the account and fail with an
/// `ApiException`. They are never repeated.
abstract interface class RegistrationGateway {
  Future<String> registerCompany(CompanyRegistration data);

  Future<String> registerInvited(InvitationRegistration data);
}
