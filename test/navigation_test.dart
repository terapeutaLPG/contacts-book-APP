import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ksiazka_kontaktow/main.dart';

void main() {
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
}
