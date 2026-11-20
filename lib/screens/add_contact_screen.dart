import 'package:flutter/material.dart';

import '../database/contact_database.dart';
import '../models/contact.dart';
import '../validation/contact_validator.dart';
import '../widgets/contact_book_scaffold.dart';

class AddContactScreen extends StatefulWidget {
  const AddContactScreen({super.key, this.database});

  final ContactDatabase? database;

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

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _birthDateController.dispose();
    _phoneNumberController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _saveContact() async {
    final errors = ContactValidator.validate(
      firstName: _firstNameController.text,
      lastName: _lastNameController.text,
      birthDate: _birthDateController.text,
      phoneNumber: _phoneNumberController.text,
      email: _emailController.text,
      address: _addressController.text,
    );

    setState(() => _errors = errors);
    if (errors.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Popraw błędy w formularzu')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final contact = Contact(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      birthDate: _birthDateController.text.trim(),
      phoneNumber: _phoneNumberController.text.trim(),
      email: _emailController.text.trim(),
      address: _addressController.text.trim(),
    );

    try {
      await (widget.database ?? ContactDatabase.instance).addContact(contact);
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

  Future<void> _selectBirthDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 18, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (selected != null) {
      _birthDateController.text =
          '${selected.year.toString().padLeft(4, '0')}-'
          '${selected.month.toString().padLeft(2, '0')}-'
          '${selected.day.toString().padLeft(2, '0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContactBookScaffold(
      title: 'Dodaj osobę',
      currentIndex: 0,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildField(
            controller: _firstNameController,
            label: 'Imię',
            errorKey: 'firstName',
            textInputAction: TextInputAction.next,
          ),
          _buildField(
            controller: _lastNameController,
            label: 'Nazwisko',
            errorKey: 'lastName',
            textInputAction: TextInputAction.next,
          ),
          _buildField(
            controller: _birthDateController,
            label: 'Data urodzenia (RRRR-MM-DD)',
            errorKey: 'birthDate',
            suffixIcon: IconButton(
              onPressed: _selectBirthDate,
              icon: const Icon(Icons.calendar_month),
              tooltip: 'Wybierz datę',
            ),
            textInputAction: TextInputAction.next,
          ),
          _buildField(
            controller: _phoneNumberController,
            label: 'Numer telefonu',
            errorKey: 'phoneNumber',
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
          ),
          _buildField(
            controller: _emailController,
            label: 'E-mail',
            errorKey: 'email',
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          _buildField(
            controller: _addressController,
            label: 'Adres',
            errorKey: 'address',
            maxLines: 2,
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
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: label,
          errorText: _errors[errorKey],
          suffixIcon: suffixIcon,
        ),
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        maxLines: maxLines,
      ),
    );
  }
}
