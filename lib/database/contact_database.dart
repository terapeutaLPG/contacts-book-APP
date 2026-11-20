import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/contact.dart';

class ContactDatabase {
  ContactDatabase({DatabaseFactory? factory, String? databasePath})
    : this._(factory ?? databaseFactory, databasePath);

  ContactDatabase._(this._factory, this._databasePath);

  static final ContactDatabase instance = ContactDatabase();

  final DatabaseFactory _factory;
  final String? _databasePath;
  Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    final resolvedPath =
        _databasePath ?? path.join(await getDatabasesPath(), 'contacts.db');
    _database = await _factory.openDatabase(
      resolvedPath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE contacts (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              first_name TEXT NOT NULL,
              last_name TEXT NOT NULL,
              birth_date TEXT NOT NULL,
              phone_number TEXT NOT NULL,
              email TEXT NOT NULL,
              address TEXT NOT NULL
            )
          ''');
        },
      ),
    );
    return _database!;
  }

  Future<int> addContact(Contact contact) async {
    final database = await this.database;
    return database.insert('contacts', contact.toMap());
  }

  Future<List<Contact>> getContacts() async {
    final database = await this.database;
    final rows = await database.query(
      'contacts',
      orderBy: 'last_name COLLATE NOCASE, first_name COLLATE NOCASE',
    );
    return rows.map(Contact.fromMap).toList();
  }

  Future<int> deleteContact(int id) async {
    final database = await this.database;
    return database.delete('contacts', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
