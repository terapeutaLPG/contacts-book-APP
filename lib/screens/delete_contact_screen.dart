import 'package:flutter/material.dart';

import '../database/contact_database.dart';
import '../models/contact.dart';
import '../widgets/contact_book_scaffold.dart';
import '../widgets/contact_book_theme.dart';
import '../widgets/contact_tile.dart';

class DeleteContactScreen extends StatefulWidget {
  const DeleteContactScreen({super.key, this.database});

  final ContactDatabase? database;

  @override
  State<DeleteContactScreen> createState() => _DeleteContactScreenState();
}

class _DeleteContactScreenState extends State<DeleteContactScreen> {
  late final ContactDatabase _database;
  late final Stream<List<Contact>> _contacts;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _database = widget.database ?? ContactDatabase.instance;
    _contacts = _database.watchContacts();
  }

  Future<void> _askToDelete(Contact contact) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Potwierdź usunięcie'),
          content: SizedBox(
            width: double.maxFinite,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Imię i nazwisko: ${contact.fullName}'),
                  const SizedBox(height: 8),
                  Text('Data urodzenia: ${contact.birthDate}'),
                  const SizedBox(height: 8),
                  Text('Telefon: ${contact.phoneNumber}'),
                  const SizedBox(height: 8),
                  Text('E-mail: ${contact.email}'),
                  const SizedBox(height: 8),
                  Text('Adres: ${contact.address}'),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Anuluj'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(
                backgroundColor: contactRed,
                foregroundColor: Colors.white,
              ),
              child: const Text('Usuń'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true || contact.id == null) {
      return;
    }

    setState(() => _isDeleting = true);
    try {
      final deletedRows = await _database.deleteContact(contact.id!);
      if (!mounted) {
        return;
      }
      final message = deletedRows == 0
          ? 'Kontakt nie istnieje'
          : 'Kontakt został usunięty';
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nie udało się usunąć kontaktu')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ContactBookScaffold(
      title: 'Usuń osobę',
      currentIndex: 2,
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
            return const Center(child: Text('Brak osób do usunięcia'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: contacts.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final contact = contacts[index];
              return ContactTile(
                contact: contact,
                trailing: IconButton.filled(
                  onPressed: _isDeleting ? null : () => _askToDelete(contact),
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Usuń kontakt',
                  style: IconButton.styleFrom(
                    backgroundColor: contactRed,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.square(48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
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
