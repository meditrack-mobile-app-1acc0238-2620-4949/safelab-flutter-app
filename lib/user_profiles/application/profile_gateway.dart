import '../domain/profile_changes.dart';

/// Port to the profile of the signed-in person.
abstract interface class ProfileGateway {
  Future<void> update(ProfileChanges changes);
}
