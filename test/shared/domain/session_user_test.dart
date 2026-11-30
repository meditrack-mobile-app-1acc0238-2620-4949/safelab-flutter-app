import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/shared/domain/session_user.dart';

SessionUser _named(String first, String last) =>
    SessionUser(id: 'u', role: 'r', firstName: first, lastName: last);

void main() {
  test('abbreviates the second name and surname', () {
    expect(_named('Ana María', 'Rojas Torres').displayName, 'Ana M. Rojas T.');
    expect(_named(' Ana ', 'Rojas').displayName, 'Ana Rojas');
    expect(_named('', '').displayName, isEmpty);
  });

  test('builds the avatar initials like Android', () {
    expect(_named('ana maría', 'rojas').initials, 'AR');
    expect(_named('Ana María', '').initials, 'AM');
    expect(_named('Ana', '').initials, 'AN');
    expect(_named('', '').initials, 'SL');
  });
}
