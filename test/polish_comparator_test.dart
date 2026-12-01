import 'package:flutter_test/flutter_test.dart';
import 'package:ksiazka_kontaktow/sorting/polish_comparator.dart';

void main() {
  test('sortuje nazwiska według polskiego alfabetu bez rozróżniania wielkości liter', () {
    final names = ['Zając', 'Śliwa', 'Adam', 'Łukasik', 'Kowal'];
    names.sort(PolishComparator.compare);

    expect(names, ['Adam', 'Kowal', 'Łukasik', 'Śliwa', 'Zając']);
  });

  test('przy tym samym nazwisku sortuje według imienia', () {
    final order = PolishComparator.compareContacts(
      leftLastName: 'Nowak',
      leftFirstName: 'Zofia',
      rightLastName: 'Nowak',
      rightFirstName: 'Anna',
    );

    expect(order > 0, isTrue);
  });
}
