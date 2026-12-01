import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ksiazka_kontaktow/database/contact_database.dart';
import 'package:ksiazka_kontaktow/main.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  testWidgets('ekran główny pokazuje wymagane opcje i dolną nawigację', (
    tester,
  ) async {
    await tester.pumpWidget(const ContactBookApp());

    expect(find.text('Dodaj osobę'), findsOneWidget);
    expect(find.text('Wyświetl listę osób'), findsOneWidget);
    expect(find.text('Usuń osobę'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Dodaj'), findsOneWidget);
    expect(find.text('Lista'), findsOneWidget);
    expect(find.text('Usuń'), findsOneWidget);
  });

  testWidgets('na ekranie głównym żadna zakładka nie jest zaznaczona', (
    tester,
  ) async {
    await tester.pumpWidget(const ContactBookApp());

    final navigationBar = tester.widget<NavigationBar>(
      find.byType(NavigationBar),
    );
    expect(navigationBar.indicatorColor, Colors.transparent);
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.person_add),
      ),
      findsNothing,
    );
  });

  testWidgets('przycisk otwiera ekran dodawania z możliwością cofnięcia', (
    tester,
  ) async {
    await tester.pumpWidget(const ContactBookApp());

    await tester.tap(find.text('Dodaj osobę'));
    await tester.pumpAndSettle();

    expect(find.text('Imię'), findsOneWidget);
    expect(find.text('Nazwisko'), findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Zarządzaj swoimi kontaktami'), findsOneWidget);
  });

  testWidgets('zmiana zakładek nie tworzy zbędnej historii', (tester) async {
    final database = ContactDatabase(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    await tester.pumpWidget(ContactBookApp(database: database));

    await tester.tap(find.text('Dodaj'));
    await _finishNavigation(tester);
    await tester.tap(find.text('Lista'));
    await _finishNavigation(tester);
    await tester.tap(find.text('Usuń'));
    await _finishNavigation(tester);

    await tester.binding.handlePopRoute();
    await _finishNavigation(tester);

    expect(find.text('Zarządzaj swoimi kontaktami'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await database.close();
  });

  testWidgets('niezapisane dane blokują wyjście z formularza', (tester) async {
    final database = ContactDatabase(
      factory: databaseFactoryFfi,
      databasePath: inMemoryDatabasePath,
    );
    await tester.pumpWidget(ContactBookApp(database: database));

    await tester.tap(find.text('Dodaj osobę'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Imię'), 'Anna');
    await tester.pump();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('Odrzucić wprowadzone dane?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Zostań'));
    await tester.pumpAndSettle();
    expect(find.text('Imię'), findsOneWidget);

    await tester.tap(find.text('Lista'));
    await tester.pumpAndSettle();
    expect(find.text('Odrzucić wprowadzone dane?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Odrzuć'));
    await _finishNavigation(tester);
    expect(find.text('Lista osób'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await database.close();
  });
}

Future<void> _finishNavigation(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
