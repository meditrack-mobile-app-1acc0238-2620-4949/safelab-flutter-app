import 'package:flutter_test/flutter_test.dart';
import 'package:safelab_flutter_app/identity_access/domain/organization_staff.dart';
import 'package:safelab_flutter_app/identity_access/domain/permission_catalog.dart';
import 'package:safelab_flutter_app/identity_access/domain/registration.dart';
import 'package:safelab_flutter_app/identity_access/domain/terms.dart';
import 'package:safelab_flutter_app/shared/domain/input_problem.dart';
import 'package:safelab_flutter_app/subscription_billing/domain/seats.dart';
import 'package:safelab_flutter_app/user_profiles/domain/profile_changes.dart';

import '../../support/test_data.dart';
import '../../support/test_users.dart';

void main() {
  InputProblem? company({
    String name = 'Test Laboratory',
    String ruc = '20123456789',
    String corporate = 'office@example.test',
    String firstName = 'Ana María',
    String phone = '999888777',
    String email = 'ana@example.test',
    String password = 'Invented123@',
    String? confirmation,
  }) => checkCompanyRegistration(
    CompanyRegistration(
      companyName: name,
      ruc: ruc,
      segment: 'laboratory',
      corporateEmail: corporate,
      firstName: firstName,
      lastName: 'Núñez',
      phone: phone,
      email: email,
      password: password,
    ),
    confirmation ?? password,
  );

  test('company registration follows the Android rules', () {
    expect(company(), isNull);
    expect(company(firstName: 'A'), InputProblem.names);
    expect(company(firstName: 'Ana2'), InputProblem.names);
    expect(company(phone: '12345678'), InputProblem.phone);
    expect(company(phone: '1' * 16), InputProblem.phone);
    expect(company(email: 'ana@example'), InputProblem.email);
    for (final password in [
      'Short1@',
      'NoNumberHere@',
      '1234567890@',
      'NoSymbol12345',
      'Other#symbol12',
    ]) {
      expect(
        company(password: password),
        InputProblem.password,
        reason: password,
      );
    }
    expect(company(confirmation: 'Invented123%'), InputProblem.password);
    expect(company(ruc: '2012345678'), InputProblem.companyDetails);
    expect(company(name: 'Lab'), InputProblem.companyDetails);
    expect(company(corporate: 'office'), InputProblem.companyDetails);
  });

  test('an invitation registration needs the code', () {
    InputProblem? check(String code) => checkInvitationRegistration(
      InvitationRegistration(
        code: code,
        firstName: 'Ana',
        lastName: 'Rojas',
        phone: '999888777',
        password: 'Invented123@',
      ),
      'Invented123@',
    );

    expect(check('ABCD'), isNull);
    expect(check(''), InputProblem.invitationCode);
  });

  test('profile rules, with the ages the API accepts', () {
    InputProblem? check({
      String firstName = 'Ana',
      String phone = '999888777',
      String age = '',
      String city = '',
      String jobTitle = '',
    }) => checkProfileChanges(
      ProfileChanges(
        firstName: firstName,
        lastName: 'Rojas',
        phone: phone,
        age: age,
        city: city,
        jobTitle: jobTitle,
      ),
    );

    expect(check(), isNull);
    expect(check(age: '18', city: 'San Juan', jobTitle: 'Jefa'), isNull);
    expect(check(age: '120'), isNull);
    expect(check(age: '17'), InputProblem.age);
    expect(check(age: '121'), InputProblem.age);
    expect(check(firstName: 'Ana  María'), InputProblem.profileFirstNames);
    expect(check(phone: '+51999888777'), InputProblem.profilePhone);
    expect(check(city: 'L'), InputProblem.city);
    expect(check(jobTitle: 'QA 2'), InputProblem.jobTitle);
  });

  test('the terms stay a draft while details are missing', () {
    // A final version cannot keep fields between square brackets.
    for (final terms in [spanishTerms, englishTerms]) {
      expect(terms.isDraft || terms.placeholders.isEmpty, isTrue);
    }
    expect(
      const Terms(
        title: 'Terms',
        version: '1.0',
        date: '2026-12-01',
        isDraft: false,
        sections: [
          TermsSection('Contact', ['Write to [correo].']),
        ],
      ).placeholders,
      ['[correo]'],
    );
  });

  test(
    'both languages have the same parts, references and missing details',
    () {
      List<int> paragraphs(Terms terms) => [
        for (final section in terms.sections) section.paragraphs.length,
      ];
      List<String> numbers(Terms terms) => [
        for (final section in terms.sections)
          for (final paragraph in section.paragraphs)
            for (final match in RegExp(r'\d+([.-]\w+)*').allMatches(paragraph))
              match[0]!,
      ];
      const translations = {
        '[fecha]': '[date]',
        '[nombre del equipo]': '[team name]',
        '[correo]': '[email]',
        '[confirmar proveedor, región y flujo transfronterizo]':
            '[confirm provider, region and cross-border transfer]',
        '[plazo]': '[retention period]',
      };

      expect(spanishTerms.sections, hasLength(12));
      expect(paragraphs(englishTerms), paragraphs(spanishTerms));
      expect(numbers(englishTerms), numbers(spanishTerms));
      expect(englishTerms.version, spanishTerms.version);
      expect(englishTerms.isDraft, spanishTerms.isDraft);
      expect(englishTerms.placeholders, [
        for (final placeholder in spanishTerms.placeholders)
          translations[placeholder],
      ]);
    },
  );

  test('the catalog matches the default permissions of each role', () {
    for (final MapEntry(key: role, value: permissions)
        in defaultRolePermissions.entries) {
      expect(permissions, defaultPermissions[role], reason: role);
      expect(
        grantableRolePermissions[role]!.containsAll(permissions),
        isTrue,
        reason: role,
      );
    }
    expect(allPermissions.toSet(), hasLength(allPermissions.length));
  });

  test('employee permissions follow the choice within the role', () {
    final technician = record('u1', {'role': 'labTechnician'});

    expect(
      employeePermissions(technician, const {}),
      defaultRolePermissions['labTechnician'],
    );
    // A technician can never be given the control of devices.
    expect(
      employeePermissions(technician, const {
        'u1': {'assets.view', 'actuation.execute'},
      }),
      {'assets.view'},
    );
  });

  test('seats count active employees and pending invitations', () {
    final seats = Seats.of(
      subscription: record('s', {'includedSeats': 3, 'additionalSeats': 1}),
      employees: [
        record('1', {'status': 'active'}),
        record('2', {'status': 'pending_email_verification'}),
      ],
      invitations: [
        record('3', {'status': 'pending'}),
        record('4', {'status': 'cancelled'}),
      ],
    );

    expect((seats.used, seats.capacity, seats.available), (2, 4, 2));
    expect(
      Seats.of(
        subscription: null,
        employees: const [],
        invitations: const [],
      ).capacity,
      0,
    );
  });
}
