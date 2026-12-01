import 'package:flutter/material.dart';

import '../database/contact_database.dart';
import '../models/contact.dart';
import '../widgets/contact_book_scaffold.dart';
import '../widgets/contact_book_theme.dart';
import '../widgets/contact_tile.dart';
import 'add_contact_screen.dart';

class ContactDetailsScreen extends StatefulWidget {
  const ContactDetailsScreen({super.key, required this.contact, this.database});

  final Contact contact;
  final ContactDatabase? database;

  @override
  State<ContactDetailsScreen> createState() => _ContactDetailsScreenState();
}

class _ContactDetailsScreenState extends State<ContactDetailsScreen> {
  late Contact _contact = widget.contact;

  Future<void> _editContact() async {
    final updated = await Navigator.of(context).push<Contact>(
      MaterialPageRoute<Contact>(
        builder: (context) =>
            AddContactScreen(database: widget.database, contact: _contact),
      ),
    );
    if (mounted && updated != null) {
      setState(() => _contact = updated);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Zmiany zostały zapisane')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContactBookScaffold(
      title: 'Szczegóły osoby',
      currentIndex: 1,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              ContactAvatar(contact: _contact),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  _contact.fullName,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _DetailTile(label: 'Imię', value: _contact.firstName),
          _DetailTile(label: 'Nazwisko', value: _contact.lastName),
          _DetailTile(label: 'Data urodzenia', value: _contact.birthDate),
          _DetailTile(label: 'Numer telefonu', value: _contact.phoneNumber),
          _DetailTile(label: 'E-mail', value: _contact.email),
          _DetailTile(label: 'Adres', value: _contact.address),
          const SizedBox(height: 8),
          if (_contact.id != null)
            FilledButton.icon(
              onPressed: _editContact,
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edytuj kontakt'),
            ),
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: contactPurple,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
