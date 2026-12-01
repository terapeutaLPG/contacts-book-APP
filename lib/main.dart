import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'database/contact_database.dart';
import 'screens/add_contact_screen.dart';
import 'screens/contact_list_screen.dart';
import 'screens/delete_contact_screen.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ContactBookApp());
}

class ContactBookApp extends StatelessWidget {
  const ContactBookApp({super.key, this.database});

  final ContactDatabase? database;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Książka kontaktów',
      debugShowCheckedModeBanner: false,
      locale: const Locale('pl'),
      supportedLocales: const [Locale('pl')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF405D72)),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/add': (context) => AddContactScreen(database: database),
        '/list': (context) => ContactListScreen(database: database),
        '/delete': (context) => DeleteContactScreen(database: database),
      },
    );
  }
}
