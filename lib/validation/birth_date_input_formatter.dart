import 'package:flutter/services.dart';

class BirthDateInputFormatter extends TextInputFormatter {
  const BirthDateInputFormatter();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final selectionEnd = newValue.selection.baseOffset.clamp(
      0,
      newValue.text.length,
    );
    final digitsBeforeCursor = _countDigits(newValue.text, selectionEnd);

    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    final limited = digits.length > 8 ? digits.substring(0, 8) : digits;
    final buffer = StringBuffer();
    for (var i = 0; i < limited.length; i++) {
      if (i == 4 || i == 6) {
        buffer.write('-');
      }
      buffer.write(limited[i]);
    }
    final text = buffer.toString();
    final cursorDigits = digitsBeforeCursor > limited.length
        ? limited.length
        : digitsBeforeCursor;

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: _offsetAfterDigits(text, cursorDigits),
      ),
    );
  }

  static int _countDigits(String text, int end) {
    var count = 0;
    for (var i = 0; i < end; i++) {
      if (_isDigit(text.codeUnitAt(i))) {
        count++;
      }
    }
    return count;
  }

  static int _offsetAfterDigits(String text, int digitCount) {
    if (digitCount <= 0) {
      return 0;
    }
    var seen = 0;
    for (var i = 0; i < text.length; i++) {
      if (_isDigit(text.codeUnitAt(i))) {
        seen++;
        if (seen == digitCount) {
          return i + 1;
        }
      }
    }
    return text.length;
  }

  static bool _isDigit(int codeUnit) {
    return codeUnit >= 0x30 && codeUnit <= 0x39;
  }
}
