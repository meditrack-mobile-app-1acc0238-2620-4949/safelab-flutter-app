import '../../shared/domain/input_problem.dart';

/// A company registering with its general manager.
class CompanyRegistration {
  const CompanyRegistration({
    required this.companyName,
    required this.ruc,
    required this.segment,
    required this.corporateEmail,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.email,
    required this.password,
  });

  final String companyName;

  /// Peruvian taxpayer number.
  final String ruc;

  /// One of [companySegmentKeys].
  final String segment;
  final String corporateEmail;
  final String firstName;
  final String lastName;
  final String phone;
  final String email;
  final String password;
}

/// A person joining a company with an invitation, which gives the email.
class InvitationRegistration {
  const InvitationRegistration({
    required this.code,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.password,
  });

  final String code;
  final String firstName;
  final String lastName;
  final String phone;
  final String password;
}

const companySegmentKeys = ['laboratory', 'pharmaceutical'];

final _name = RegExp(r'^[\p{L} ]{2,70}$', unicode: true);
final _phone = RegExp(r'^[0-9]{9,15}$');
final _email = RegExp(r'^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$');
final _password = RegExp(
  r'^(?=.*[A-Za-z])(?=.*[0-9])(?=.*[@%&$])[A-Za-z0-9@%&$]{10,}$',
);
final _ruc = RegExp(r'^[0-9]{11}$');

bool isValidEmail(String email) => _email.hasMatch(email);

InputProblem? _checkPerson(
  String firstName,
  String lastName,
  String phone, {
  String? email,
}) {
  if (!_name.hasMatch(firstName) || !_name.hasMatch(lastName)) {
    return InputProblem.names;
  }
  if (!_phone.hasMatch(phone)) return InputProblem.phone;
  if (email != null && !isValidEmail(email)) return InputProblem.email;
  return null;
}

InputProblem? _checkPassword(String password, String confirmation) =>
    _password.hasMatch(password) && confirmation == password
    ? null
    : InputProblem.password;

/// The rules of the Android form, in its order. Texts come already trimmed.
InputProblem? checkCompanyRegistration(
  CompanyRegistration data,
  String confirmation,
) =>
    _checkPerson(
      data.firstName,
      data.lastName,
      data.phone,
      email: data.email,
    ) ??
    _checkPassword(data.password, confirmation) ??
    (_ruc.hasMatch(data.ruc) &&
            data.companyName.length >= 4 &&
            isValidEmail(data.corporateEmail)
        ? null
        : InputProblem.companyDetails);

InputProblem? checkInvitationRegistration(
  InvitationRegistration data,
  String confirmation,
) =>
    _checkPerson(data.firstName, data.lastName, data.phone) ??
    _checkPassword(data.password, confirmation) ??
    (data.code.isEmpty ? InputProblem.invitationCode : null);
