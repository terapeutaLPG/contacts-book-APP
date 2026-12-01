import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'contact_book_theme.dart';

class ContactBookScaffold extends StatelessWidget {
  const ContactBookScaffold({
    super.key,
    required this.title,
    required this.body,
    this.currentIndex,
    this.confirmBeforeNavigate,
    this.showHeader = true,
  });

  final String title;
  final Widget body;
  final int? currentIndex;
  final Future<bool> Function()? confirmBeforeNavigate;
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    final canGoBack = ModalRoute.of(context)?.canPop ?? false;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        appBar: showHeader
            ? AppBar(
                title: Text(title),
                backgroundColor: contactPurple,
                foregroundColor: Colors.white,
                scrolledUnderElevation: 0,
                toolbarHeight: 76,
                titleTextStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
                leadingWidth: 68,
                leading: canGoBack
                    ? Center(
                        child: Material(
                          color: Colors.white,
                          shape: const CircleBorder(),
                          child: const BackButton(color: contactInk),
                        ),
                      )
                    : null,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(32),
                  ),
                ),
              )
            : null,
        body: SafeArea(top: showHeader, bottom: false, child: body),
        bottomNavigationBar: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: NavigationBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            indicatorColor: Colors.transparent,
            labelTextStyle: const WidgetStatePropertyAll(
              TextStyle(color: contactMuted, fontWeight: FontWeight.w700),
            ),
            selectedIndex: currentIndex ?? 0,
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
              navigator.pushNamedAndRemoveUntil(
                route,
                (existingRoute) => existingRoute.isFirst,
              );
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(
                  Icons.person_add_outlined,
                  color: contactMuted,
                ),
                selectedIcon: currentIndex == null
                    ? const Icon(Icons.person_add_outlined, color: contactMuted)
                    : const _TabIcon(
                        Icons.person_add,
                        contactYellow,
                        contactYellowInk,
                      ),
                label: 'Dodaj',
              ),
              NavigationDestination(
                icon: const Icon(Icons.list_outlined, color: contactMuted),
                selectedIcon: currentIndex == null
                    ? const Icon(Icons.list_outlined, color: contactMuted)
                    : const _TabIcon(Icons.list, contactMint, contactMintInk),
                label: 'Lista',
              ),
              NavigationDestination(
                icon: const Icon(
                  Icons.person_remove_outlined,
                  color: contactMuted,
                ),
                selectedIcon: currentIndex == null
                    ? const Icon(
                        Icons.person_remove_outlined,
                        color: contactMuted,
                      )
                    : const _TabIcon(
                        Icons.person_remove,
                        contactPink,
                        contactPinkInk,
                      ),
                label: 'Usuń',
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _routes = ['/add', '/list', '/delete'];
}

class _TabIcon extends StatelessWidget {
  const _TabIcon(this.icon, this.background, this.foreground);

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(icon, color: foreground),
    );
  }
}
