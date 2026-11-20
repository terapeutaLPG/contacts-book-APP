import 'package:flutter/material.dart';

class ContactBookScaffold extends StatelessWidget {
  const ContactBookScaffold({
    super.key,
    required this.title,
    required this.body,
    this.currentIndex,
  });

  final String title;
  final Widget body;
  final int? currentIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(child: body),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex ?? 0,
        onDestinationSelected: (index) {
          final route = _routes[index];
          final currentRoute = ModalRoute.of(context)?.settings.name;
          if (index == currentIndex && currentRoute == route) {
            return;
          }
          Navigator.of(context).pushNamedAndRemoveUntil(
            route,
            (existingRoute) => existingRoute.isFirst,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.person_add_outlined),
            selectedIcon: Icon(Icons.person_add),
            label: 'Dodaj',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_outlined),
            selectedIcon: Icon(Icons.list),
            label: 'Lista',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_remove_outlined),
            selectedIcon: Icon(Icons.person_remove),
            label: 'Usuń',
          ),
        ],
      ),
    );
  }

  static const _routes = ['/add', '/list', '/delete'];
}
