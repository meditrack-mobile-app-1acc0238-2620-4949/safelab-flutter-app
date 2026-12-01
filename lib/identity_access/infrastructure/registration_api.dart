import '../../shared/application/api_client.dart';
import '../application/registration_gateway.dart';
import '../domain/registration.dart';

/// [RegistrationGateway] over the SafeLab REST API.
class RegistrationApi implements RegistrationGateway {
  RegistrationApi(this._client);

  final ApiClient _client;

  @override
  Future<String> registerCompany(CompanyRegistration data) =>
      _register('/auth/register/company', {
        'firstName': data.firstName,
        'lastName': data.lastName,
        'phone': data.phone,
        'password': data.password,
        'companyName': data.companyName,
        'ruc': data.ruc,
        'segment': data.segment,
        'corporateEmail': data.corporateEmail,
        'email': data.email,
      });

  @override
  Future<String> registerInvited(InvitationRegistration data) =>
      _register('/auth/register/invitation', {
        'firstName': data.firstName,
        'lastName': data.lastName,
        'phone': data.phone,
        'password': data.password,
        'code': data.code,
      });

  Future<String> _register(String path, Map<String, dynamic> body) async {
    final answer = await _client.send(
      ApiMethod.post,
      path,
      body: body,
      authorized: false,
    );
    final reference = answer['userId'];
    return reference is String && reference.isNotEmpty ? reference : 'Pending';
  }
}
