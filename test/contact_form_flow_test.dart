import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ksiazka_kontaktow/database/contact_database.dart';
import 'package:ksiazka_kontaktow/models/contact.dart';
import 'package:ksiazka_kontaktow/screens/add_contact_screen.dart';
import 'package:ksiazka_kontaktow/screens/contact_list_screen.dart';
import 'package:ksiazka_kontaktow/screens/delete_contact_screen.dart';
import 'package:ksiazka_kontaktow/validation/birth_date_input_formatter.dart';
import 'package:ksiazka_kontaktow/widgets/contact_book_theme.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  testWidgets('formularz dodaje osobę do bazy', (tester) async {
    final database = _testDatabase();
    await tester.pumpWidget(_app(AddContactScreen(database: database)));

    await tester.enterText(_field('Imię'), 'Anna');
    await tester.enterText(_field('Nazwisko'), 'Nowak');
    await tester.enterText(_field('Data urodzenia (RRRR-MM-DD)'), '1992-03-14');
    await tester.enterText(_field('Numer telefonu'), '+48 123 456 789');
    await tester.enterText(_field('E-mail'), 'anna.nowak@example.com');
    await tester.enterText(_field('Adres'), 'ul. Testowa 1');
    await _tapSave(tester);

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
    await tester.pumpWidget(_app(DeleteContactScreen(database: database)));

    final deleteButton = find.byTooltip('Usuń kontakt');
    await _pumpUntilFound(tester, deleteButton);
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    expect(find.text('Potwierdź usunięcie'), findsOneWidget);
    expect(find.text('Imię i nazwisko: Anna Nowak'), findsOneWidget);
    expect(find.text('Data urodzenia: 1992-03-14'), findsOneWidget);
    expect(find.text('Telefon: +48 123 456 789'), findsOneWidget);
    expect(find.text('E-mail: anna.nowak@example.com'), findsOneWidget);
    expect(find.text('Adres: ul. Testowa 1'), findsOneWidget);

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
    await tester.pumpWidget(_app(DeleteContactScreen(database: database)));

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

  testWidgets('błąd pola znika po zmianie wartości', (tester) async {
    final database = _testDatabase();
    await tester.pumpWidget(_app(AddContactScreen(database: database)));

    await _tapSave(tester);
    expect(find.text('Imię jest wymagane'), findsOneWidget);

    await tester.enterText(_field('Imię'), 'Anna');
    await tester.pump();
    expect(find.text('Imię jest wymagane'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await database.close();
  });

  testWidgets('formatter daty wstawia myślniki', (tester) async {
    const formatter = BirthDateInputFormatter();
    final formatted = formatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: '19920314',
        selection: TextSelection.collapsed(offset: 8),
      ),
    );

    expect(formatted.text, '1992-03-14');
  });

  test('formatter daty zachowuje kursor przy edycji w środku i na końcu', () {
    const formatter = BirthDateInputFormatter();

    final inserted = formatter.formatEditUpdate(
      const TextEditingValue(
        text: '1992-03-14',
        selection: TextSelection.collapsed(offset: 6),
      ),
      const TextEditingValue(
        text: '1992-013-14',
        selection: TextSelection.collapsed(offset: 7),
      ),
    );
    expect(inserted.text, '1992-01-31');
    expect(inserted.selection.baseOffset, 7);

    final deletedMiddle = formatter.formatEditUpdate(
      const TextEditingValue(
        text: '1992-03-14',
        selection: TextSelection.collapsed(offset: 6),
      ),
      const TextEditingValue(
        text: '1992-3-14',
        selection: TextSelection.collapsed(offset: 5),
      ),
    );
    expect(deletedMiddle.text, '1992-31-4');
    expect(deletedMiddle.selection.baseOffset, 4);

    final deletedEnd = formatter.formatEditUpdate(
      const TextEditingValue(
        text: '1992-03-14',
        selection: TextSelection.collapsed(offset: 10),
      ),
      const TextEditingValue(
        text: '1992-03-1',
        selection: TextSelection.collapsed(offset: 9),
      ),
    );
    expect(deletedEnd.text, '1992-03-1');
    expect(deletedEnd.selection.baseOffset, 9);

    final pasted = formatter.formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(
        text: '19920314',
        selection: TextSelection.collapsed(offset: 8),
      ),
    );
    expect(pasted.text, '1992-03-14');
    expect(pasted.selection.baseOffset, 10);
  });

  testWidgets('duplikat wymaga potwierdzenia przed zapisem', (tester) async {
    final database = _testDatabase();
    await database.addContact(_contact());
    await tester.pumpWidget(_app(AddContactScreen(database: database)));

    await tester.enterText(_field('Imię'), 'Anna');
    await tester.enterText(_field('Nazwisko'), 'Nowak');
    await tester.enterText(_field('Data urodzenia (RRRR-MM-DD)'), '1992-03-14');
    await tester.enterText(_field('Numer telefonu'), '48123456789');
    await tester.enterText(_field('E-mail'), 'anna2@example.com');
    await tester.enterText(_field('Adres'), 'ul. Inna 2');

    await _tapSave(tester);

    expect(find.text('Znaleziono duplikat'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Anuluj'));
    await tester.pumpAndSettle();
    expect(await database.getContacts(), hasLength(1));

    await _tapSave(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Dodaj mimo to'));
    await tester.pumpAndSettle();

    expect(await database.getContacts(), hasLength(2));
    expect(find.text('Kontakt został zapisany'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await database.close();
  });

  testWidgets('podwójne kliknięcie zapisu tworzy jeden rekord', (tester) async {
    final database = _SlowAddDatabase();
    await tester.pumpWidget(_app(AddContactScreen(database: database)));

    await tester.enterText(_field('Imię'), 'Anna');
    await tester.enterText(_field('Nazwisko'), 'Nowak');
    await tester.enterText(_field('Data urodzenia (RRRR-MM-DD)'), '1992-03-14');
    await tester.enterText(_field('Numer telefonu'), '+48 123 456 789');
    await tester.enterText(_field('E-mail'), 'anna.nowak@example.com');
    await tester.enterText(_field('Adres'), 'ul. Testowa 1');

    final saveButton = find.widgetWithText(FilledButton, 'Zapisz');
    await tester.scrollUntilVisible(
      saveButton,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.tap(saveButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(await database.getContacts(), hasLength(1));
    expect(database.addCalls, 1);

    await tester.pumpWidget(const SizedBox());
    await database.close();
  });

  testWidgets('edycja: zmiana pola i zakładka pokazuje dialog odrzucenia', (
    tester,
  ) async {
    final database = _testDatabase();
    await database.addContact(_contact());
    await tester.pumpWidget(
      _appWithRoutes(
        database,
        home: AddContactScreen(database: database, contact: _contact()),
      ),
    );

    await tester.enterText(_field('Imię'), 'Ania');
    await tester.pump();
    await tester.tap(find.text('Usuń'));
    await tester.pumpAndSettle();

    expect(find.text('Odrzucić wprowadzone dane?'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Zostań'));
    await tester.pumpAndSettle();

    expect(find.text('Edytuj osobę'), findsOneWidget);
    expect(find.text('Ania'), findsOneWidget);
    expect(find.text('Odrzucić wprowadzone dane?'), findsNothing);

    await tester.tap(find.text('Usuń'));
    await tester.pumpAndSettle();
    expect(find.text('Odrzucić wprowadzone dane?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Odrzuć'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Usuń osobę'), findsOneWidget);
    expect((await database.getContacts()).single.firstName, 'Anna');

    await tester.pumpWidget(const SizedBox());
    await database.close();
  });

  testWidgets('edycja: bez zmian zakładka przełącza się bez dialogu', (
    tester,
  ) async {
    final database = _testDatabase();
    await database.addContact(_contact());
    await tester.pumpWidget(
      _appWithRoutes(
        database,
        home: AddContactScreen(database: database, contact: _contact()),
      ),
    );

    await tester.tap(find.text('Usuń'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Odrzucić wprowadzone dane?'), findsNothing);
    expect(find.text('Usuń osobę'), findsOneWidget);
    expect((await database.getContacts()).single.firstName, 'Anna');

    await tester.pumpWidget(const SizedBox());
    await database.close();
  });

  testWidgets('edycja: zapis aktualizuje rekord i nie zgłasza duplikatu', (
    tester,
  ) async {
    final database = _testDatabase();
    await database.addContact(_contact());
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) {
            return Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<Contact>(
                        builder: (context) => AddContactScreen(
                          database: database,
                          contact: _contact(),
                        ),
                      ),
                    );
                  },
                  child: const Text('Otwórz edycję'),
                ),
              ),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Otwórz edycję'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Adres'), 'ul. Nowa 7');
    await _tapSave(tester);

    expect(find.text('Znaleziono duplikat'), findsNothing);
    expect(find.text('Otwórz edycję'), findsOneWidget);
    final contacts = await database.getContacts();
    expect(contacts, hasLength(1));
    expect(contacts.single.address, 'ul. Nowa 7');
    expect(contacts.single.firstName, 'Anna');
    expect(contacts.single.lastName, 'Nowak');
    expect(contacts.single.phoneNumber, '+48 123 456 789');

    await tester.pumpWidget(const SizedBox());
    await database.close();
  });
}

Future<void> _tapSave(WidgetTester tester) async {
  final saveButton = find.widgetWithText(FilledButton, 'Zapisz');
  await tester.scrollUntilVisible(
    saveButton,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(saveButton);
  await tester.pumpAndSettle();
}

Widget _app(Widget home) {
  return MaterialApp(
    locale: const Locale('pl'),
    supportedLocales: const [Locale('pl')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: contactBookTheme(),
    home: home,
  );
}

Widget _appWithRoutes(ContactDatabase database, {required Widget home}) {
  return MaterialApp(
    locale: const Locale('pl'),
    supportedLocales: const [Locale('pl')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: contactBookTheme(),
    home: home,
    routes: {
      '/add': (context) => AddContactScreen(database: database),
      '/list': (context) => ContactListScreen(database: database),
      '/delete': (context) => DeleteContactScreen(database: database),
    },
  );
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
  Future<int> updateContact(Contact contact) async {
    final id = contact.id;
    if (id == null) {
      throw ArgumentError(
        'Do aktualizacji potrzebny jest identyfikator kontaktu',
      );
    }
    final index = contacts.indexWhere((item) => item.id == id);
    if (index < 0) {
      return 0;
    }
    contacts[index] = Contact.fromMap({...contact.toMap(), 'id': id});
    _updates.add(List.unmodifiable(contacts));
    return 1;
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

class _SlowAddDatabase extends _MemoryContactDatabase {
  int addCalls = 0;

  @override
  Future<int> addContact(Contact contact) async {
    addCalls += 1;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return super.addContact(contact);
  }
}

class _FailingDeleteDatabase extends _MemoryContactDatabase {
  @override
  Stream<List<Contact>> watchContacts() => Stream.value([_contact()]);

  @override
  Future<int> deleteContact(int id) async {
    throw Exception('Błąd bazy');
  }
}
