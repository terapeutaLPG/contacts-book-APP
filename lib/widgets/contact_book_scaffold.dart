import 'package:flutter/material.dart';

class ContactBookScaffold extends StatelessWidget {
  const ContactBookScaffold({
    super.key,
    required this.title,
    required this.body,
    this.currentIndex,
    this.confirmBeforeNavigate,
  });

  final String title;
  final Widget body;
  final int? currentIndex;
  final Future<bool> Function()? confirmBeforeNavigate;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final navigationBar = NavigationBar(
      selectedIndex: currentIndex ?? 0,
      indicatorColor: currentIndex == null ? Colors.transparent : null,
      onDestinationSelected: (index) async {
        final route = _routes[index];
        final currentRoute = ModalRoute.of(context)?.settings.name;
        if (index == currentIndex && currentRoute == route) {
          return;
        }
        if (confirmBeforeNavigate != null) {
          final allowed = await confirmBeforeNavigate!();
          if (!allowed || !context.mounted) {
            return;
          }
        }
        if (!context.mounted) {
          return;
        }
        Navigator.of(context).pushNamedAndRemoveUntil(
          route,
          (existingRoute) => existingRoute.isFirst,
        );
      },
      destinations: [
        NavigationDestination(
          icon: const Icon(Icons.person_add_outlined),
          selectedIcon: Icon(
            currentIndex == null ? Icons.person_add_outlined : Icons.person_add,
          ),
          label: 'Dodaj',
        ),
        NavigationDestination(
          icon: const Icon(Icons.list_outlined),
          selectedIcon: Icon(
            currentIndex == null ? Icons.list_outlined : Icons.list,
          ),
          label: 'Lista',
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_remove_outlined),
          selectedIcon: Icon(
            currentIndex == null
                ? Icons.person_remove_outlined
                : Icons.person_remove,
          ),
          label: 'Usuń',
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(child: body),
      bottomNavigationBar: currentIndex == null
          ? NavigationBarTheme(
              data: NavigationBarThemeData(
                indicatorColor: Colors.transparent,
                iconTheme: WidgetStatePropertyAll(
                  IconThemeData(color: colorScheme.onSurfaceVariant),
                ),
                labelTextStyle: WidgetStatePropertyAll(
                  TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              child: navigationBar,
            )
          : navigationBar,
    );
  }

  static const _routes = ['/add', '/list', '/delete'];
}
