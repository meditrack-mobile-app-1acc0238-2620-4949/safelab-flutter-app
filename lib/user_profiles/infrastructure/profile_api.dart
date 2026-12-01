import '../../shared/application/api_client.dart';
import '../application/profile_gateway.dart';
import '../domain/profile_changes.dart';

/// [ProfileGateway] over the SafeLab REST API.
class ProfileApi implements ProfileGateway {
  ProfileApi(this._client);

  final ApiClient _client;

  @override
  Future<void> update(ProfileChanges changes) => _client.send(
    ApiMethod.patch,
    '/userprofiles/me',
    body: {
      'firstName': changes.firstName,
      'lastName': changes.lastName,
      'phone': changes.phone,
      'city': changes.city,
      'jobTitle': changes.jobTitle,
      'age': ?int.tryParse(changes.age),
    },
  );
}
