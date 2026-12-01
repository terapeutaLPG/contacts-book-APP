# Książka kontaktów

Prosta aplikacja Flutter na Androida przygotowana na ćwiczenia 4 i 5 z przedmiotu Testowanie Oprogramowania. Aplikacja działa lokalnie i nie wymaga połączenia z internetem podczas użytkowania.

## Funkcje

- dodawanie osoby z imieniem, nazwiskiem, datą urodzenia, numerem telefonu, adresem e-mail i adresem,
- walidacja wymaganych pól, imienia, nazwiska, adresu, adresu e-mail, numeru telefonu i daty urodzenia,
- odrzucanie przyszłych, zbyt wczesnych (przed 1900) i nieprawidłowych dat,
- ostrzeżenie przed utratą niezapisanych danych w formularzu,
- wykrywanie duplikatów (to samo imię, nazwisko i numer telefonu) z możliwością dodania mimo to,
- trwały zapis kontaktów w lokalnej bazie SQLite,
- lista osób sortowana według polskiego alfabetu (najpierw nazwisko, potem imię),
- ekran szczegółów, edycja wszystkich pól kontaktu oraz usuwanie po potwierdzeniu z podglądem danych,
- obsługa pustej listy,
- nawigacja przyciskami ekranu głównego, dolnym paskiem oraz przyciskiem cofania,
- polska lokalizacja Material (kalendarz i podpowiedzi systemowe),
- komunikaty o błędach, poprawnym zapisie i usunięciu.

Każdy rekord otrzymuje automatycznie wygenerowany, unikalny identyfikator.

## Technologie

- Flutter i Dart,
- Material 3,
- flutter_localizations (locale `pl`),
- standardowy Navigator Fluttera,
- SQLite z pakietem sqflite,
- flutter_test i sqflite_common_ffi do testów.

## Przygotowanie projektu

Wymagane są Flutter SDK, Android SDK oraz skonfigurowane narzędzia do budowania aplikacji na Androida.

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

Gotowy plik APK znajduje się w:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Instalacja przez ADB

Po włączeniu debugowania USB i podłączeniu urządzenia wykonaj:

```powershell
adb install -r build\app\outputs\flutter-apk\app-release.apk
```

## Testy

Testy obejmują walidację wszystkich wymaganych danych, obsługę daty, sortowanie według polskiego alfabetu, ochronę przed utratą niezapisanych danych, duplikaty, zapis, edycję i usuwanie kontaktów w SQLite oraz podstawową nawigację interfejsu.


<img width="407" height="908" alt="image" src="https://github.com/user-attachments/assets/e364d823-a664-4641-b12a-d1dfb17eb60e" />
