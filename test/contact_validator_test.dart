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
}
