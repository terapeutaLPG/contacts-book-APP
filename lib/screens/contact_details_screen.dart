import 'package:flutter/material.dart';

import '../models/contact.dart';
import '../widgets/contact_book_scaffold.dart';

class ContactDetailsScreen extends StatelessWidget {
  const ContactDetailsScreen({super.key, required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    return ContactBookScaffold(
      title: 'Szczegóły osoby',
      currentIndex: 1,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            contact.fullName,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          const Divider(),
          _DetailTile(label: 'Identyfikator', value: '${contact.id}'),
          _DetailTile(label: 'Imię', value: contact.firstName),
          _DetailTile(label: 'Nazwisko', value: contact.lastName),
          _DetailTile(label: 'Data urodzenia', value: contact.birthDate),
          _DetailTile(label: 'Numer telefonu', value: contact.phoneNumber),
          _DetailTile(label: 'E-mail', value: contact.email),
          _DetailTile(label: 'Adres', value: contact.address),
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
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
