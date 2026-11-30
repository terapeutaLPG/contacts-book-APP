import 'package:flutter/material.dart';

import '../models/contact.dart';
import 'contact_book_theme.dart';

class ContactTile extends StatelessWidget {
  const ContactTile({
    super.key,
    required this.contact,
    required this.trailing,
    this.onTap,
  });

  final Contact contact;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: ContactAvatar(contact: contact),
        title: Text(
          contact.fullName,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        subtitle: Text(
          contact.phoneNumber,
          style: const TextStyle(color: contactMuted),
        ),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}

class ContactAvatar extends StatelessWidget {
  const ContactAvatar({super.key, required this.contact});

  final Contact contact;

  @override
  Widget build(BuildContext context) {
    final name = contact.fullName.trim();
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: contactYellow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        name.isEmpty ? '?' : name.characters.first.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.clip,
        style: const TextStyle(
          color: contactYellowInk,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
