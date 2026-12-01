class PolishComparator {
  static const String _alphabet = 'aąbcćdeęfghijklłmnńoópqrsśtuvwxyzźż';

  static final Map<String, int> _order = {
    for (var i = 0; i < _alphabet.length; i++) _alphabet[i]: i,
  };

  static int compare(String left, String right) {
    final a = left.toLowerCase();
    final b = right.toLowerCase();
    final minLength = a.length < b.length ? a.length : b.length;

    for (var i = 0; i < minLength; i++) {
      final leftOrder = _charOrder(a[i]);
      final rightOrder = _charOrder(b[i]);
      if (leftOrder != rightOrder) {
        return leftOrder.compareTo(rightOrder);
      }
    }

    return a.length.compareTo(b.length);
  }

  static int compareContacts({
    required String leftLastName,
    required String leftFirstName,
    required String rightLastName,
    required String rightFirstName,
  }) {
    final lastNameOrder = compare(leftLastName, rightLastName);
    if (lastNameOrder != 0) {
      return lastNameOrder;
    }
    return compare(leftFirstName, rightFirstName);
  }

  static int _charOrder(String character) {
    if (character == ' ' || character == '-' || character == "'") {
      return -1;
    }
    final mapped = _order[character];
    if (mapped != null) {
      return mapped;
    }
    return 1000 + character.codeUnitAt(0);
  }
}
