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

  test('uwzględnia litery q, v, x oraz znaki przed literami', () {
    expect(PolishComparator.compare('Vega', 'Zając'), lessThan(0));
    expect(PolishComparator.compare('Quinn', 'Rak'), lessThan(0));
    expect(
      PolishComparator.compare('Nowak-Kowalska', 'Nowakowska'),
      lessThan(0),
    );
  });
}
