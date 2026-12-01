import 'dart:async';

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

  test('strumień odświeża listę po dodaniu, edycji i usunięciu', () async {
    final updates = StreamIterator(contactDatabase.watchContacts());
    expect(await updates.moveNext(), isTrue);
    expect(updates.current, isEmpty);

    final addedUpdate = updates.moveNext();
    final id = await contactDatabase.addContact(_contact('Anna', 'Nowak'));
    expect(await addedUpdate, isTrue);
    expect(updates.current, hasLength(1));

    final edited = Contact.fromMap({
      ...updates.current.single.toMap(),
      'last_name': 'Kowalska',
    });
    final editUpdate = updates.moveNext();
    expect(await contactDatabase.updateContact(edited), 1);
    expect(await editUpdate, isTrue);
    expect(updates.current.single.fullName, 'Anna Kowalska');
    expect(updates.current.single.id, id);

    final deletedUpdate = updates.moveNext();
    await contactDatabase.deleteContact(id);
    expect(await deletedUpdate, isTrue);
    expect(updates.current, isEmpty);

    expect(await contactDatabase.updateContact(edited), 0);
    expect(await contactDatabase.getContacts(), isEmpty);
    await updates.cancel();
  });

  test('sortuje kontakty według polskiego alfabetu', () async {
    await contactDatabase.addContact(_contact('Jan', 'Zając'));
    await contactDatabase.addContact(_contact('Piotr', 'Śliwa'));
    await contactDatabase.addContact(_contact('Adam', 'Adam'));
    await contactDatabase.addContact(_contact('Marek', 'Łukasik'));
    await contactDatabase.addContact(_contact('Tomasz', 'Kowal'));

    final contacts = await contactDatabase.getContacts();

    expect(contacts.map((contact) => contact.lastName).toList(), [
      'Adam',
      'Kowal',
      'Łukasik',
      'Śliwa',
      'Zając',
    ]);
  });

  test('wykrywa duplikat po imieniu, nazwisku i cyfrach telefonu', () async {
    await contactDatabase.addContact(_contact('Anna', 'Nowak'));

    final duplicate = await contactDatabase.hasDuplicate(
      const Contact(
        firstName: 'anna',
        lastName: 'NOWAK',
        birthDate: '1991-01-01',
        phoneNumber: '48123456789',
        email: 'inna@example.com',
        address: 'ul. Inna 2',
      ),
    );

    expect(duplicate, isTrue);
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
