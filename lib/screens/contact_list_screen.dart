import 'package:flutter/material.dart';

import '../database/contact_database.dart';
import '../models/contact.dart';
import '../widgets/contact_book_scaffold.dart';
import 'contact_details_screen.dart';

class ContactListScreen extends StatefulWidget {
  const ContactListScreen({super.key, this.database});

  final ContactDatabase? database;

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  late final Stream<List<Contact>> _contacts;

  @override
  void initState() {
    super.initState();
    _contacts = (widget.database ?? ContactDatabase.instance).watchContacts();
  }

  @override
  Widget build(BuildContext context) {
    return ContactBookScaffold(
      title: 'Lista osób',
      currentIndex: 1,
      body: StreamBuilder<List<Contact>>(
        stream: _contacts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Nie udało się wczytać kontaktów'));
          }

          final contacts = snapshot.data ?? [];
          if (contacts.isEmpty) {
            return const Center(child: Text('Brak zapisanych osób'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: contacts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final contact = contacts[index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(
                      contact.firstName.characters.first.toUpperCase(),
                    ),
                  ),
                  title: Text(contact.fullName),
                  subtitle: Text(contact.phoneNumber),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) =>
                            ContactDetailsScreen(contact: contact),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
