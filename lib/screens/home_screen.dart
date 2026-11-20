import 'package:flutter/material.dart';

import '../widgets/contact_book_scaffold.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ContactBookScaffold(
      title: 'Książka kontaktów',
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Zarządzaj swoimi kontaktami',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              _HomeButton(
                label: 'Dodaj osobę',
                icon: Icons.person_add,
                onPressed: () => Navigator.pushNamed(context, '/add'),
              ),
              const SizedBox(height: 12),
              _HomeButton(
                label: 'Wyświetl listę osób',
                icon: Icons.list,
                onPressed: () => Navigator.pushNamed(context, '/list'),
              ),
              const SizedBox(height: 12),
              _HomeButton(
                label: 'Usuń osobę',
                icon: Icons.person_remove,
                onPressed: () => Navigator.pushNamed(context, '/delete'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeButton extends StatelessWidget {
  const _HomeButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(label),
        ),
      ),
    );
  }
}
