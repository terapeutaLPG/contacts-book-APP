import 'package:flutter_test/flutter_test.dart';
import 'package:ksiazka_kontaktow/validation/contact_validator.dart';

void main() {
  final today = DateTime(2026, 11, 20);

  Map<String, String> validate({
    String firstName = 'Jan',
    String lastName = 'Kowalski',
    String birthDate = '1995-04-12',
    String phoneNumber = '+48 123 456 789',
    String email = 'jan.kowalski@example.com',
    String address = 'ul. Testowa 1, Warszawa',
  }) {
    return ContactValidator.validate(
      firstName: firstName,
      lastName: lastName,
      birthDate: birthDate,
      phoneNumber: phoneNumber,
      email: email,
      address: address,
      today: today,
    );
  }

  test('poprawne dane nie zawierają błędów', () {
    expect(validate(), isEmpty);
  });

  test('puste pola są odrzucane', () {
    final errors = validate(
      firstName: '',
      lastName: '',
      birthDate: '',
      phoneNumber: '',
      email: '',
      address: '',
    );

    expect(errors.length, 6);
  });

  test('nieprawidłowy e-mail jest odrzucany', () {
    expect(validate(email: 'jan@'), contains('email'));
  });

  test('nieprawidłowy numer telefonu jest odrzucany', () {
    expect(validate(phoneNumber: 'telefon'), contains('phoneNumber'));
    expect(validate(phoneNumber: '1-----'), contains('phoneNumber'));
  });

  test('nieistniejąca data jest odrzucana', () {
    expect(validate(birthDate: '2024-02-30'), contains('birthDate'));
  });

  test('przyszła data jest odrzucana', () {
    expect(validate(birthDate: '2026-11-21'), contains('birthDate'));
  });

  test('dzisiejsza data jest akceptowana', () {
    expect(validate(birthDate: '2026-11-20'), isEmpty);
  });

  group('telefon', () {
    test('akceptuje poprawne numery', () {
      expect(validate(phoneNumber: '123456789'), isEmpty);
      expect(validate(phoneNumber: '+48 123 456 789'), isEmpty);
      expect(validate(phoneNumber: '(71) 123 45 67'), isEmpty);
    });

    test('odrzuca nieprawidłowe numery', () {
      expect(validate(phoneNumber: '1-----'), contains('phoneNumber'));
      expect(validate(phoneNumber: '1((((( '), contains('phoneNumber'));
      expect(validate(phoneNumber: '12345678'), contains('phoneNumber'));
      expect(validate(phoneNumber: 'telefon'), contains('phoneNumber'));
      expect(validate(phoneNumber: '( )123456789'), contains('phoneNumber'));
    });

    test('akceptuje nawias z cyframi', () {
      expect(validate(phoneNumber: '(71) 123 45 67'), isEmpty);
    });
  });

  group('imię i nazwisko', () {
    test('akceptuje poprawne wartości', () {
      expect(validate(firstName: 'Łukasz'), isEmpty);
      expect(validate(firstName: 'Anna Maria'), isEmpty);
      expect(validate(lastName: 'Nowak-Kowalska'), isEmpty);
      expect(validate(lastName: "O'Connor"), isEmpty);
    });

    test('odrzuca nieprawidłowe wartości', () {
      expect(validate(firstName: '123'), contains('firstName'));
      expect(validate(firstName: '!!!'), contains('firstName'));
      expect(validate(firstName: '-Jan'), contains('firstName'));
      expect(validate(firstName: 'Jan--'), contains('firstName'));
      expect(validate(lastName: '123'), contains('lastName'));
      expect(validate(lastName: '!!!'), contains('lastName'));
      expect(validate(lastName: '-Jan'), contains('lastName'));
      expect(validate(lastName: 'Jan--'), contains('lastName'));
    });
  });

  group('adres', () {
    test('akceptuje poprawny adres', () {
      expect(validate(address: 'ul. Długa 5'), isEmpty);
    });

    test('odrzuca zbyt krótki adres i adres bez liter', () {
      expect(validate(address: 'abc'), contains('address'));
      expect(validate(address: '12345'), contains('address'));
    });
  });

  group('e-mail', () {
    test('odrzuca nieprawidłowe adresy', () {
      expect(validate(email: 'a..b@x.pl'), contains('email'));
      expect(validate(email: 'a@x..pl'), contains('email'));
      expect(validate(email: '.a@x.pl'), contains('email'));
      expect(validate(email: 'jan@-.com'), contains('email'));
      expect(validate(email: 'jan@'), contains('email'));
    });

    test('akceptuje poprawny adres e-mail', () {
      expect(validate(email: 'jan.kowalski@example.com'), isEmpty);
    });
  });

  group('data urodzenia', () {
    test('odrzuca daty sprzed 1900', () {
      expect(validate(birthDate: '0000-01-01'), contains('birthDate'));
      expect(validate(birthDate: '1899-12-31'), contains('birthDate'));
    });

    test('akceptuje datę 1900-01-01', () {
      expect(validate(birthDate: '1900-01-01'), isEmpty);
    });
  });

  group('duplikaty', () {
    test(
      'wykrywa ten sam kontakt bez względu na wielkość liter i format telefonu',
      () {
        expect(
          ContactValidator.isDuplicateOf(
            firstName: 'Anna',
            lastName: 'Nowak',
            phoneNumber: '+48 123 456 789',
            otherFirstName: 'anna',
            otherLastName: 'NOWAK',
            otherPhoneNumber: '48123456789',
          ),
          isTrue,
        );
      },
    );

    test('nie uznaje różnego telefonu za duplikat', () {
      expect(
        ContactValidator.isDuplicateOf(
          firstName: 'Anna',
          lastName: 'Nowak',
          phoneNumber: '+48 123 456 789',
          otherFirstName: 'Anna',
          otherLastName: 'Nowak',
          otherPhoneNumber: '+48 987 654 321',
        ),
        isFalse,
      );
    });
  });
}
