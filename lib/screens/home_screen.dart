import 'package:flutter/material.dart';

import '../widgets/contact_book_scaffold.dart';
import '../widgets/contact_book_theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ContactBookScaffold(
      title: 'Książka kontaktów',
      showHeader: false,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            decoration: const BoxDecoration(
              color: contactPurple,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(36)),
            ),
            padding: const EdgeInsets.fromLTRB(28, 20, 28, 36),
            child: const SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Książka kontaktów',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Zarządzaj swoimi kontaktami',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
            child: Column(
              children: [
                _HomeButton(
                  label: 'Dodaj osobę',
                  icon: Icons.person_add_outlined,
                  background: contactYellow,
                  foreground: contactYellowInk,
                  onPressed: () => Navigator.pushNamed(context, '/add'),
                ),
                const SizedBox(height: 16),
                _HomeButton(
                  label: 'Wyświetl listę osób',
                  icon: Icons.list_alt_outlined,
                  background: contactMint,
                  foreground: contactMintInk,
                  onPressed: () => Navigator.pushNamed(context, '/list'),
                ),
                const SizedBox(height: 16),
                _HomeButton(
                  label: 'Usuń osobę',
                  icon: Icons.person_remove_outlined,
                  background: contactPink,
                  foreground: contactPinkInk,
                  onPressed: () => Navigator.pushNamed(context, '/delete'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeButton extends StatelessWidget {
  const _HomeButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final Color background;
  final Color foreground;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          padding: const EdgeInsets.all(22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        onPressed: onPressed,
        child: Row(
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: 16),
            Expanded(child: Text(label)),
          ],
        ),
      ),
    );
  }
}
