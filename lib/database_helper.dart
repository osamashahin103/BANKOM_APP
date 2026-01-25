import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/account.dart';
import '../models/loan.dart';
import '../models/card.dart' as model_card;
import '../models/deposits.dart';

class DatabaseHelper {
  // Singleton Pattern
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('bankom_v2.db');
    return _database!;
  }
// --- DELETE ALL USERS ---
  Future<int> deleteAllUsers() async {
    final db = await instance.database;
    // Deletes all rows in the 'users' table
    return await db.delete('users');
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    // Increment version number if you change table structures later
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // 1. Accounts Table
    await db.execute('''
      CREATE TABLE accounts (
        accId INTEGER PRIMARY KEY,
        accountType TEXT,
        accountNickname TEXT,
        bankName TEXT,
        balance REAL
      )
    ''');

    // 2. Loans Table
    await db.execute('''
      CREATE TABLE loans (
        loanId INTEGER PRIMARY KEY,
        loanType TEXT,
        amount REAL,
        remainingAmount REAL,
        bankName TEXT
      )
    ''');

    // 3. Cards Table
    await db.execute('''
      CREATE TABLE cards (
        cardNumber TEXT PRIMARY KEY,
        cardType TEXT,
        cardHolderName TEXT
      )
    ''');

    // 4. Deposits Table
    await db.execute('''
      CREATE TABLE deposits (
        depositId INTEGER PRIMARY KEY,
        depositAmount TEXT,
        rate REAL,
        endDate TEXT,
        bankName TEXT,
        depositAccountNumber TEXT
      )
    ''');

    // 5. Users Table (ADDED THIS FOR LOGIN/REGISTER)
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE,
        password TEXT,
        fullName TEXT
      )
    ''');
  }

  // --- GENERIC DATA METHODS ---

  // Helper to insert data into any table (Accounts, Loans, etc.)
  Future<void> insertData(String table, Map<String, dynamic> data) async {
    final db = await instance.database;
    await db.insert(
        table,
        data,
        conflictAlgorithm: ConflictAlgorithm.replace // Updates data if ID exists
    );
  }

  // --- FETCH METHODS (OFFLINE SYNC) ---

  Future<List<Account>> getLocalAccounts() async {
    final db = await instance.database;
    final result = await db.query('accounts');
    return result.map((json) => Account.fromJson(json)).toList();
  }

  Future<List<Loan>> getLocalLoans() async {
    final db = await instance.database;
    final result = await db.query('loans');
    return result.map((json) => Loan.fromJson(json)).toList();
  }

  Future<List<model_card.Card>> getLocalCards() async {
    final db = await instance.database;
    final result = await db.query('cards');
    return result.map((json) => model_card.Card.fromJson(json)).toList();
  }

  Future<List<Deposits>> getLocalDeposits() async {
    final db = await instance.database;
    final result = await db.query('deposits');
    return result.map((json) => Deposits.fromJson(json)).toList();
  }

  // --- AUTH METHODS (LOGIN/REGISTER) ---

  Future<int> registerUser(String email, String password, String name) async {
    final db = await instance.database;
    return await db.insert('users', {
      'email': email,
      'password': password,
      'fullName': name,
    });
  }

  Future<Map<String, dynamic>?> checkLogin(String email, String password) async {
    final db = await instance.database;
    final results = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );
    return results.isNotEmpty ? results.first : null;
  }
  // --- ADMIN METHODS ---

  // Fetch all users who signed up locally
  Future<List<Map<String, dynamic>>> getRegisteredUsers() async {
    final db = await instance.database;
    // Query the 'users' table, but DO NOT return the password field for security!
    return await db.query('users', columns: ['id', 'fullName', 'email']);
  }
}
