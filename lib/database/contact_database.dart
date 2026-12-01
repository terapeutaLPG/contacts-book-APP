import 'dart:async';

import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/contact.dart';
import '../sorting/polish_comparator.dart';
import '../validation/contact_validator.dart';

class ContactDatabase {
  ContactDatabase({DatabaseFactory? factory, String? databasePath})
    : this._(factory ?? databaseFactory, databasePath);

  ContactDatabase._(this._factory, this._databasePath);

  static final ContactDatabase instance = ContactDatabase();

  final DatabaseFactory _factory;
  final String? _databasePath;
  final StreamController<void> _changes = StreamController<void>.broadcast();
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
    final id = await database.insert('contacts', contact.toMap());
    _changes.add(null);
    return id;
  }

  Future<List<Contact>> getContacts() async {
    final database = await this.database;
    final rows = await database.query('contacts');
    final contacts = rows.map(Contact.fromMap).toList();
    contacts.sort((left, right) {
      return PolishComparator.compareContacts(
        leftLastName: left.lastName,
        leftFirstName: left.firstName,
        rightLastName: right.lastName,
        rightFirstName: right.firstName,
      );
    });
    return contacts;
  }

  Future<bool> hasDuplicate(Contact contact, {int? excludingId}) async {
    final contacts = await getContacts();
    return contacts.any((existing) {
      if (excludingId != null && existing.id == excludingId) {
        return false;
      }
      return ContactValidator.isDuplicateOf(
        firstName: contact.firstName,
        lastName: contact.lastName,
        phoneNumber: contact.phoneNumber,
        otherFirstName: existing.firstName,
        otherLastName: existing.lastName,
        otherPhoneNumber: existing.phoneNumber,
      );
    });
  }

  Future<int> updateContact(Contact contact) async {
    final id = contact.id;
    if (id == null) {
      throw ArgumentError(
        'Do aktualizacji potrzebny jest identyfikator kontaktu',
      );
    }

    final database = await this.database;
    final values = contact.toMap()..remove('id');
    final updatedRows = await database.update(
      'contacts',
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (updatedRows > 0) {
      _changes.add(null);
    }
    return updatedRows;
  }

  Future<int> deleteContact(int id) async {
    final database = await this.database;
    final deletedRows = await database.delete(
      'contacts',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (deletedRows > 0) {
      _changes.add(null);
    }
    return deletedRows;
  }

  Stream<List<Contact>> watchContacts() {
    return Stream<void>.multi((controller) {
      final subscription = _changes.stream.listen(
        controller.add,
        onDone: controller.close,
      );
      controller.onCancel = subscription.cancel;
      controller.add(null);
    }).asyncMap((_) => getContacts());
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
    await _changes.close();
  }
}
