import 'package:flutter/material.dart';

import '../database/contact_database.dart';
import '../models/contact.dart';
import '../widgets/contact_book_scaffold.dart';

class DeleteContactScreen extends StatefulWidget {
  const DeleteContactScreen({super.key});

  @override
  State<DeleteContactScreen> createState() => _DeleteContactScreenState();
}

class _DeleteContactScreenState extends State<DeleteContactScreen> {
  late Future<List<Contact>> _contacts;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  void _loadContacts() {
    _contacts = ContactDatabase.instance.getContacts();
  }

  Future<void> _askToDelete(Contact contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Potwierdź usunięcie'),
          content: Text('Czy usunąć ${contact.fullName}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Anuluj'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Usuń'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || contact.id == null) {
      return;
    }

    await ContactDatabase.instance.deleteContact(contact.id!);
    if (!mounted) {
      return;
    }
    setState(_loadContacts);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Kontakt został usunięty')));
  }

  @override
  Widget build(BuildContext context) {
    return ContactBookScaffold(
      title: 'Usuń osobę',
      currentIndex: 2,
      body: FutureBuilder<List<Contact>>(
        future: _contacts,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Nie udało się wczytać kontaktów'));
          }

          final contacts = snapshot.data ?? [];
          if (contacts.isEmpty) {
            return const Center(child: Text('Brak osób do usunięcia'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: contacts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final contact = contacts[index];
              return Card(
                child: ListTile(
                  title: Text(contact.fullName),
                  subtitle: Text(contact.phoneNumber),
                  trailing: IconButton(
                    onPressed: () => _askToDelete(contact),
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Usuń kontakt',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
