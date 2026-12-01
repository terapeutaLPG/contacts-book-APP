import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ksiazka_kontaktow/database/contact_database.dart';
import 'package:ksiazka_kontaktow/models/contact.dart';
import 'package:ksiazka_kontaktow/screens/add_contact_screen.dart';
import 'package:ksiazka_kontaktow/screens/delete_contact_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  testWidgets('formularz dodaje osobę do bazy', (tester) async {
    final database = _testDatabase();
    await tester.pumpWidget(
      MaterialApp(home: AddContactScreen(database: database)),
    );

    await tester.enterText(_field('Imię'), 'Anna');
    await tester.enterText(_field('Nazwisko'), 'Nowak');
    await tester.enterText(_field('Data urodzenia (RRRR-MM-DD)'), '1992-03-14');
    await tester.enterText(_field('Numer telefonu'), '+48 123 456 789');
    await tester.enterText(_field('E-mail'), 'anna.nowak@example.com');
    await tester.enterText(_field('Adres'), 'ul. Testowa 1');
    final saveButton = find.widgetWithText(FilledButton, 'Zapisz');
    await tester.scrollUntilVisible(
      saveButton,
      120,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    final contacts = await database.getContacts();
    expect(contacts, hasLength(1));
    expect(contacts.single.fullName, 'Anna Nowak');
    expect(find.text('Kontakt został zapisany'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await database.close();
  });

  testWidgets('potwierdzenie usuwa osobę z bazy', (tester) async {
    final database = _testDatabase();
    await database.addContact(_contact());
    await tester.pumpWidget(
      MaterialApp(home: DeleteContactScreen(database: database)),
    );

    final deleteButton = find.byTooltip('Usuń kontakt');
    await _pumpUntilFound(tester, deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    expect(find.text('Potwierdź usunięcie'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Usuń'));
    await _pumpUntilFound(tester, find.text('Brak osób do usunięcia'));

    expect(await database.getContacts(), isEmpty);
    expect(find.text('Kontakt został usunięty'), findsOneWidget);
    expect(find.text('Brak osób do usunięcia'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await database.close();
  });

  testWidgets('błąd usuwania jest pokazany użytkownikowi', (tester) async {
    final database = _FailingDeleteDatabase();
    await tester.pumpWidget(
      MaterialApp(home: DeleteContactScreen(database: database)),
    );

    final deleteButton = find.byTooltip('Usuń kontakt');
    await _pumpUntilFound(tester, deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Usuń'));
    await tester.pumpAndSettle();

    expect(find.text('Nie udało się usunąć kontaktu'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await database.close();
  });
}

Finder _field(String label) => find.widgetWithText(TextField, label);

Future<void> _pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (var attempt = 0; attempt < 20 && finder.evaluate().isEmpty; attempt++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsOneWidget);
}

ContactDatabase _testDatabase() {
  return _MemoryContactDatabase();
}

Contact _contact() {
  return const Contact(
    id: 1,
    firstName: 'Anna',
    lastName: 'Nowak',
    birthDate: '1992-03-14',
    phoneNumber: '+48 123 456 789',
    email: 'anna.nowak@example.com',
    address: 'ul. Testowa 1',
  );
}

class _MemoryContactDatabase extends ContactDatabase {
  _MemoryContactDatabase()
    : super(factory: databaseFactoryFfi, databasePath: inMemoryDatabasePath);

  final List<Contact> contacts = [];
  final StreamController<List<Contact>> _updates =
      StreamController<List<Contact>>.broadcast();
  int _nextId = 1;

  @override
  Future<int> addContact(Contact contact) async {
    final id = contact.id ?? _nextId++;
    contacts.add(Contact.fromMap({...contact.toMap(), 'id': id}));
    _updates.add(List.unmodifiable(contacts));
    return id;
  }

  @override
  Future<List<Contact>> getContacts() async => List.unmodifiable(contacts);

  @override
  Stream<List<Contact>> watchContacts() async* {
    yield List.unmodifiable(contacts);
    yield* _updates.stream;
  }

  @override
  Future<int> deleteContact(int id) async {
    final previousLength = contacts.length;
    contacts.removeWhere((contact) => contact.id == id);
    final deletedRows = previousLength - contacts.length;
    if (deletedRows > 0) {
      _updates.add(List.unmodifiable(contacts));
    }
    return deletedRows;
  }

  @override
  Future<void> close() => _updates.close();
}

class _FailingDeleteDatabase extends _MemoryContactDatabase {
  @override
  Stream<List<Contact>> watchContacts() => Stream.value([_contact()]);

  @override
  Future<int> deleteContact(int id) async {
    throw Exception('Błąd bazy');
  }
}
