import '../../shared/domain/input_problem.dart';

/// What a person can change in their profile. The API does not accept a new
/// email.
class ProfileChanges {
  const ProfileChanges({
    required this.firstName,
    required this.lastName,
    required this.phone,
    this.age = '',
    this.city = '',
    this.jobTitle = '',
  });

  final String firstName;
  final String lastName;
  final String phone;

  /// Digits, or empty to leave it as it is.
  final String age;
  final String city;
  final String jobTitle;
}

final _words = RegExp(r'^\p{L}+(?: \p{L}+)*$', unicode: true);
final _phone = RegExp(r'^[0-9]{9,15}$');

bool _isText(String text, int max) =>
    text.length >= 2 && text.length <= max && _words.hasMatch(text);

/// The rules of the Android form and the ages the API accepts. Texts come
/// already trimmed.
InputProblem? checkProfileChanges(ProfileChanges changes) {
  if (!_isText(changes.firstName, 70)) return InputProblem.profileFirstNames;
  if (!_isText(changes.lastName, 70)) return InputProblem.profileLastNames;
  if (!_phone.hasMatch(changes.phone)) return InputProblem.profilePhone;
  if (changes.age.isNotEmpty) {
    final age = int.tryParse(changes.age);
    if (age == null || age < 18 || age > 120) return InputProblem.age;
  }
  if (changes.city.isNotEmpty && !_isText(changes.city, 60)) {
    return InputProblem.city;
  }
  if (changes.jobTitle.isNotEmpty && !_isText(changes.jobTitle, 60)) {
    return InputProblem.jobTitle;
  }
  return null;
}
