class ContactValidator {
  static final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  static final RegExp _namePattern = RegExp(
    r"^[\p{L}]+(?:[ '\-][\p{L}]+)*$",
    unicode: true,
  );
  static final RegExp _letterPattern = RegExp(r'\p{L}', unicode: true);
  static final RegExp _phoneAllowedPattern = RegExp(r'^\+?[\d\s\-()]+$');
  static final RegExp _localPartPattern = RegExp(r'^[A-Za-z0-9+_.-]+$');
  static final RegExp _domainLabelPattern = RegExp(r'^[A-Za-z0-9-]+$');
  static final RegExp _tldPattern = RegExp(r'^[A-Za-z]{2,}$');

  static const int maxNameLength = 50;
  static const int maxPhoneLength = 25;
  static const int maxEmailLength = 254;
  static const int maxLocalPartLength = 64;
  static const int minAddressLength = 5;
  static const int maxAddressLength = 200;
  static const int minPhoneDigits = 9;
  static const int maxPhoneDigits = 15;

  static Map<String, String> validate({
    required String firstName,
    required String lastName,
    required String birthDate,
    required String phoneNumber,
    required String email,
    required String address,
    DateTime? today,
  }) {
    final errors = <String, String>{};

    final firstNameError = validateName(firstName, fieldLabel: 'Imię');
    if (firstNameError != null) {
      errors['firstName'] = firstNameError;
    }

    final lastNameError = validateName(lastName, fieldLabel: 'Nazwisko');
    if (lastNameError != null) {
      errors['lastName'] = lastNameError;
    }

    final birthDateError = validateBirthDate(birthDate, today: today);
    if (birthDateError != null) {
      errors['birthDate'] = birthDateError;
    }

    final phoneError = validatePhone(phoneNumber);
    if (phoneError != null) {
      errors['phoneNumber'] = phoneError;
    }

    final emailError = validateEmail(email);
    if (emailError != null) {
      errors['email'] = emailError;
    }

    final addressError = validateAddress(address);
    if (addressError != null) {
      errors['address'] = addressError;
    }

    return errors;
  }

  static String? validateName(String value, {required String fieldLabel}) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return '$fieldLabel jest wymagane';
    }
    if (trimmed.length > maxNameLength) {
      return '$fieldLabel może mieć maksymalnie $maxNameLength znaków';
    }
    if (!_namePattern.hasMatch(trimmed)) {
      return 'Podaj prawidłowe ${fieldLabel.toLowerCase()}';
    }
    return null;
  }

  static String? validatePhone(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Numer telefonu jest wymagany';
    }
    if (trimmed.length > maxPhoneLength) {
      return 'Podaj prawidłowy numer telefonu';
    }
    if (!_phoneAllowedPattern.hasMatch(trimmed)) {
      return 'Podaj prawidłowy numer telefonu';
    }
    if (trimmed.indexOf('+') > 0) {
      return 'Podaj prawidłowy numer telefonu';
    }

    final digits = phoneDigits(trimmed);
    if (digits.length < minPhoneDigits || digits.length > maxPhoneDigits) {
      return 'Podaj prawidłowy numer telefonu';
    }
    if (!_areParenthesesValid(trimmed)) {
      return 'Podaj prawidłowy numer telefonu';
    }
    return null;
  }

  static String? validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'E-mail jest wymagany';
    }
    if (trimmed.length > maxEmailLength) {
      return 'Podaj prawidłowy adres e-mail';
    }

    final atIndex = trimmed.indexOf('@');
    if (atIndex <= 0 || atIndex != trimmed.lastIndexOf('@')) {
      return 'Podaj prawidłowy adres e-mail';
    }

    final local = trimmed.substring(0, atIndex);
    final domain = trimmed.substring(atIndex + 1);
    if (local.isEmpty ||
        local.length > maxLocalPartLength ||
        !_localPartPattern.hasMatch(local) ||
        local.startsWith('.') ||
        local.endsWith('.') ||
        local.contains('..')) {
      return 'Podaj prawidłowy adres e-mail';
    }

    if (domain.isEmpty || domain.contains('..')) {
      return 'Podaj prawidłowy adres e-mail';
    }

    final labels = domain.split('.');
    if (labels.length < 2) {
      return 'Podaj prawidłowy adres e-mail';
    }

    for (final label in labels) {
      if (label.isEmpty ||
          label.startsWith('-') ||
          label.endsWith('-') ||
          !_domainLabelPattern.hasMatch(label)) {
        return 'Podaj prawidłowy adres e-mail';
      }
    }

    if (!_tldPattern.hasMatch(labels.last)) {
      return 'Podaj prawidłowy adres e-mail';
    }

    return null;
  }

  static String? validateAddress(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Adres jest wymagany';
    }
    if (trimmed.length < minAddressLength ||
        trimmed.length > maxAddressLength) {
      return 'Podaj prawidłowy adres';
    }
    if (!_letterPattern.hasMatch(trimmed)) {
      return 'Podaj prawidłowy adres';
    }
    return null;
  }

  static String? validateBirthDate(String value, {DateTime? today}) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Data urodzenia jest wymagana';
    }
    if (!_datePattern.hasMatch(trimmed)) {
      return 'Podaj datę w formacie RRRR-MM-DD';
    }

    final parts = trimmed.split('-').map(int.parse).toList();
    final parsed = DateTime(parts[0], parts[1], parts[2]);
    if (parsed.year != parts[0] ||
        parsed.month != parts[1] ||
        parsed.day != parts[2]) {
      return 'Podaj prawidłową datę';
    }

    final minDate = DateTime(1900, 1, 1);
    if (parsed.isBefore(minDate)) {
      return 'Podaj prawidłową datę';
    }

    final reference = today ?? DateTime.now();
    final currentDate = DateTime(
      reference.year,
      reference.month,
      reference.day,
    );
    if (parsed.isAfter(currentDate)) {
      return 'Data urodzenia nie może być przyszła';
    }
    return null;
  }

  static String phoneDigits(String value) {
    return value.replaceAll(RegExp(r'\D'), '');
  }

  static bool isDuplicateOf({
    required String firstName,
    required String lastName,
    required String phoneNumber,
    required String otherFirstName,
    required String otherLastName,
    required String otherPhoneNumber,
  }) {
    return firstName.trim().toLowerCase() ==
            otherFirstName.trim().toLowerCase() &&
        lastName.trim().toLowerCase() == otherLastName.trim().toLowerCase() &&
        phoneDigits(phoneNumber) == phoneDigits(otherPhoneNumber);
  }

  static DateTime? tryParseBirthDate(String value, {DateTime? today}) {
    if (validateBirthDate(value, today: today) != null) {
      return null;
    }
    final parts = value.trim().split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }

  static bool _areParenthesesValid(String input) {
    final openIndexes = <int>[];
    for (var i = 0; i < input.length; i++) {
      final character = input[i];
      if (character == '(') {
        openIndexes.add(i);
      } else if (character == ')') {
        if (openIndexes.isEmpty) {
          return false;
        }
        final start = openIndexes.removeLast();
        final inside = input.substring(start + 1, i);
        if (!RegExp(r'\d').hasMatch(inside)) {
          return false;
        }
      }
    }
    return openIndexes.isEmpty;
  }
}
