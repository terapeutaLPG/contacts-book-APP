import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/contact_database.dart';
import '../models/contact.dart';
import '../validation/birth_date_input_formatter.dart';
import '../validation/contact_validator.dart';
import '../widgets/contact_book_scaffold.dart';

class AddContactScreen extends StatefulWidget {
  const AddContactScreen({super.key, this.database, this.contact});

  final ContactDatabase? database;
  final Contact? contact;

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();

  Map<String, String> _errors = {};
  bool _isSaving = false;

  ContactDatabase get _database => widget.database ?? ContactDatabase.instance;

  bool get _isEditing => widget.contact != null;

  bool get _hasUnsavedData {
    final original = widget.contact;
    if (original == null) {
      return _firstNameController.text.isNotEmpty ||
          _lastNameController.text.isNotEmpty ||
          _birthDateController.text.isNotEmpty ||
          _phoneNumberController.text.isNotEmpty ||
          _emailController.text.isNotEmpty ||
          _addressController.text.isNotEmpty;
    }

    return _firstNameController.text != original.firstName ||
        _lastNameController.text != original.lastName ||
        _birthDateController.text != original.birthDate ||
        _phoneNumberController.text != original.phoneNumber ||
        _emailController.text != original.email ||
        _addressController.text != original.address;
  }

  @override
  void initState() {
    super.initState();
    final contact = widget.contact;
    if (contact != null) {
      _firstNameController.text = contact.firstName;
      _lastNameController.text = contact.lastName;
      _birthDateController.text = contact.birthDate;
      _phoneNumberController.text = contact.phoneNumber;
      _emailController.text = contact.email;
      _addressController.text = contact.address;
    }

    for (final controller in [
      _firstNameController,
      _lastNameController,
      _birthDateController,
      _phoneNumberController,
      _emailController,
      _addressController,
    ]) {
      controller.addListener(_onFormChanged);
    }
  }

  void _onFormChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _firstNameController,
      _lastNameController,
      _birthDateController,
      _phoneNumberController,
      _emailController,
      _addressController,
    ]) {
      controller.removeListener(_onFormChanged);
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _saveContact() async {
    if (_isSaving) {
      return;
    }

    setState(() => _isSaving = true);

    final errors = ContactValidator.validate(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      birthDate: _birthDateController.text,
      phoneNumber: _phoneNumberController.text,
      email: _emailController.text,
      address: _addressController.text,
    );

    if (errors.isNotEmpty) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errors = errors;
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Popraw błędy w formularzu')),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    final contact = Contact(
      id: widget.contact?.id,
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      birthDate: _birthDateController.text.trim(),
      phoneNumber: _phoneNumberController.text.trim(),
      email: _emailController.text.trim(),
      address: _addressController.text.trim(),
    );

    try {
      final isDuplicate = await _database.hasDuplicate(
        contact,
        excludingId: widget.contact?.id,
      );
      if (!mounted) {
        return;
      }

      if (isDuplicate) {
        final shouldAddAnyway = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Znaleziono duplikat'),
              content: const Text(
                'Kontakt o tym samym imieniu, nazwisku i numerze telefonu już istnieje.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Anuluj'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Dodaj mimo to'),
                ),
              ],
            );
          },
        );

        if (shouldAddAnyway != true) {
          if (mounted) {
            setState(() => _isSaving = false);
          }
          return;
        }
      }

      if (_isEditing) {
        final updatedRows = await _database.updateContact(contact);
        if (!mounted || ModalRoute.isCurrentOf(context) != true) {
          return;
        }

        if (updatedRows == 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kontakt już nie istnieje')),
          );
          return;
        }

        Navigator.of(context).pop(contact);
        return;
      }

      await _database.addContact(contact);
      if (!mounted) {
        return;
      }
      _clearForm();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Kontakt został zapisany')));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nie udało się zapisać kontaktu')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _clearForm() {
    _firstNameController.clear();
    _lastNameController.clear();
    _birthDateController.clear();
    _phoneNumberController.clear();
    _emailController.clear();
    _addressController.clear();
    setState(() => _errors = {});
  }

  void _clearError(String errorKey) {
    if (!_errors.containsKey(errorKey)) {
      return;
    }
    setState(() {
      _errors = Map<String, String>.from(_errors)..remove(errorKey);
    });
  }

  Future<bool> _confirmDiscard() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Odrzucić wprowadzone dane?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Zostań'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Odrzuć'),
            ),
          ],
        );
      },
    );
    return result == true;
  }

  Future<bool> _confirmBeforeNavigate() async {
    if (!_hasUnsavedData) {
      return true;
    }
    return _confirmDiscard();
  }

  Future<void> _selectBirthDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(1900);
    final lastDate = DateUtils.dateOnly(now);
    final parsed = ContactValidator.tryParseBirthDate(
      _birthDateController.text,
      today: now,
    );

    final selected = await showDatePicker(
      context: context,
      initialDate: parsed ?? DateTime(now.year - 18, now.month, now.day),
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (mounted && selected != null) {
      _birthDateController.text =
          '${selected.year.toString().padLeft(4, '0')}-'
          '${selected.month.toString().padLeft(2, '0')}-'
          '${selected.day.toString().padLeft(2, '0')}';
      _clearError('birthDate');
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasUnsavedData,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }
        final shouldDiscard = await _confirmDiscard();
        if (shouldDiscard && mounted) {
          Navigator.of(this.context).pop();
        }
      },
      child: ContactBookScaffold(
        title: _isEditing ? 'Edytuj osobę' : 'Dodaj osobę',
        currentIndex: _isEditing ? 1 : 0,
        confirmBeforeNavigate: _isEditing ? null : _confirmBeforeNavigate,
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildField(
              controller: _firstNameController,
              label: 'Imię',
              errorKey: 'firstName',
              textInputAction: TextInputAction.next,
              maxLength: ContactValidator.maxNameLength,
            ),
            _buildField(
              controller: _lastNameController,
              label: 'Nazwisko',
              errorKey: 'lastName',
              textInputAction: TextInputAction.next,
              maxLength: ContactValidator.maxNameLength,
            ),
            _buildField(
              controller: _birthDateController,
              label: 'Data urodzenia (RRRR-MM-DD)',
              errorKey: 'birthDate',
              keyboardType: TextInputType.datetime,
              inputFormatters: const [BirthDateInputFormatter()],
              suffixIcon: IconButton(
                onPressed: _isSaving ? null : _selectBirthDate,
                icon: const Icon(Icons.calendar_month),
                tooltip: 'Wybierz datę',
              ),
              textInputAction: TextInputAction.next,
              maxLength: 10,
            ),
            _buildField(
              controller: _phoneNumberController,
              label: 'Numer telefonu',
              errorKey: 'phoneNumber',
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              maxLength: ContactValidator.maxPhoneLength,
            ),
            _buildField(
              controller: _emailController,
              label: 'E-mail',
              errorKey: 'email',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              maxLength: ContactValidator.maxEmailLength,
            ),
            _buildField(
              controller: _addressController,
              label: 'Adres',
              errorKey: 'address',
              maxLines: 2,
              maxLength: ContactValidator.maxAddressLength,
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _isSaving ? null : _saveContact,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: Text(_isSaving ? 'Zapisywanie...' : 'Zapisz'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String errorKey,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    Widget? suffixIcon,
    int maxLines = 1,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        enabled: !_isSaving,
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          errorText: _errors[errorKey],
          suffixIcon: suffixIcon,
          counterText: '',
        ),
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        maxLines: maxLines,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        onChanged: (_) => _clearError(errorKey),
      ),
    );
  }
}
