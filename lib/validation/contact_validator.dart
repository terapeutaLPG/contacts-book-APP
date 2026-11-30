class ContactValidator {
  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9+_.-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _phonePattern = RegExp(r'^[+]?[0-9][0-9 ()-]{5,19}$');
  static final RegExp _digits = RegExp(r'[0-9]');
  static final RegExp _datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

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

    if (firstName.trim().isEmpty) {
      errors['firstName'] = 'Imię jest wymagane';
    }
    if (lastName.trim().isEmpty) {
      errors['lastName'] = 'Nazwisko jest wymagane';
    }

    final birthDateError = validateBirthDate(birthDate, today: today);
    if (birthDateError != null) {
      errors['birthDate'] = birthDateError;
    }

    if (phoneNumber.trim().isEmpty) {
      errors['phoneNumber'] = 'Numer telefonu jest wymagany';
    } else if (!_phonePattern.hasMatch(phoneNumber.trim()) ||
        _digits.allMatches(phoneNumber).length < 6) {
      errors['phoneNumber'] = 'Podaj prawidłowy numer telefonu';
    }

    if (email.trim().isEmpty) {
      errors['email'] = 'E-mail jest wymagany';
    } else if (!_emailPattern.hasMatch(email.trim())) {
      errors['email'] = 'Podaj prawidłowy adres e-mail';
    }

    if (address.trim().isEmpty) {
      errors['address'] = 'Adres jest wymagany';
    }

    return errors;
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
}
