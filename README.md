# Książka kontaktów

Prosta aplikacja Flutter na Androida przygotowana na ćwiczenia 4 i 5 z przedmiotu Testowanie Oprogramowania. Aplikacja działa lokalnie i nie wymaga połączenia z internetem podczas użytkowania.

## Funkcje

- dodawanie osoby z imieniem, nazwiskiem, datą urodzenia, numerem telefonu, adresem e-mail i adresem,
- walidacja wymaganych pól, adresu e-mail, numeru telefonu i daty urodzenia,
- odrzucanie przyszłych i nieprawidłowych dat,
- trwały zapis kontaktów w lokalnej bazie SQLite,
- lista zapisanych osób, ekran szczegółów i edycja wszystkich pól kontaktu,
- usuwanie osoby po potwierdzeniu,
- obsługa pustej listy,
- nawigacja przyciskami ekranu głównego, dolnym paskiem oraz przyciskiem cofania,
- komunikaty o błędach, poprawnym zapisie i usunięciu.

Każdy rekord otrzymuje automatycznie wygenerowany, unikalny identyfikator.

## Technologie

- Flutter i Dart,
- Material 3,
- standardowy Navigator Fluttera,
- SQLite z pakietem sqflite,
- flutter_test i sqflite_common_ffi do testów.

## Przygotowanie projektu

Wymagane są Flutter SDK, Android SDK oraz skonfigurowane narzędzia do budowania aplikacji na Androida.

```powershell
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

Gotowy plik APK znajduje się w:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

## Instalacja przez ADB

Po włączeniu debugowania USB i podłączeniu urządzenia wykonaj:

```powershell
adb install -r build\app\outputs\flutter-apk\app-debug.apk
```

## Testy

Testy obejmują walidację wszystkich wymaganych danych, obsługę daty, zapis, edycję i usuwanie kontaktów w SQLite oraz podstawową nawigację interfejsu.
