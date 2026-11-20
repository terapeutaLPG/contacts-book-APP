import 'package:flutter_test/flutter_test.dart';
import 'package:ksiazka_kontaktow/database/contact_database.dart';
import 'package:ksiazka_kontaktow/models/contact.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late ContactDatabase contactDatabase;

  setUp(() {
    contactDatabase = ContactDatabase(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await contactDatabase.close();
  });

  test('kontakt jest zapisywany i odczytywany z unikalnym id', () async {
    final firstId = await contactDatabase.addContact(_contact('Anna', 'Nowak'));
    final secondId = await contactDatabase.addContact(
      _contact('Jan', 'Kowalski'),
    );

    final contacts = await contactDatabase.getContacts();

    expect(firstId, isNot(secondId));
    expect(contacts, hasLength(2));
    expect(contacts.first.fullName, 'Jan Kowalski');
    expect(contacts.last.fullName, 'Anna Nowak');
    expect(contacts.every((contact) => contact.id != null), isTrue);
  });

  test('kontakt jest usuwany z bazy', () async {
    final id = await contactDatabase.addContact(_contact('Anna', 'Nowak'));

    final deletedRows = await contactDatabase.deleteContact(id);
    final contacts = await contactDatabase.getContacts();

    expect(deletedRows, 1);
    expect(contacts, isEmpty);
  });
}

Contact _contact(String firstName, String lastName) {
  return Contact(
    firstName: firstName,
    lastName: lastName,
    birthDate: '1990-01-15',
    phoneNumber: '+48 123 456 789',
    email: '${firstName.toLowerCase()}@example.com',
    address: 'ul. Testowa 1',
  );
}
