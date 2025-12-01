import 'dart:io';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static const String _databaseName = 'biblioteca.db';
  static const int _databaseVersion = 1;

  // Tablas
  static const String usersTable = 'users';
  static const String booksTable = 'books';
  static const String loansTable = 'loans';

  // Columnas de usuarios
  static const String userId = 'id';
  static const String userName = 'name';
  static const String userEmail = 'email';
  static const String userMatricula = 'matricula';
  static const String userPassword = 'password';
  static const String userPhotoUrl = 'photo_url';
  static const String userTotalLoans = 'total_loans';
  static const String userCreatedAt = 'created_at';

  // Columnas de libros
  static const String bookId = 'id';
  static const String bookTitle = 'title';
  static const String bookAuthor = 'author';
  static const String bookPublisher = 'publisher';
  static const String bookYear = 'year';
  static const String bookSynopsis = 'synopsis';
  static const String bookCoverUrl = 'cover_url';
  static const String bookAvailableCopies = 'available_copies';
  static const String bookCategories = 'categories';
  static const String bookKeywords = 'keywords';
  static const String bookIsbn = 'isbn';

  // Columnas de préstamos
  static const String loanId = 'id';
  static const String loanBookId = 'book_id';
  static const String loanUserId = 'user_id';
  static const String loanDate = 'loan_date';
  static const String loanDueDate = 'due_date';
  static const String loanReturnDate = 'return_date';
  static const String loanStatus = 'status';

  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initializeDatabase();
    return _database!;
  }

  Future<Database> _initializeDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _createDatabase,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDatabase(Database db, int version) async {
    // Tabla de usuarios
    await db.execute('''
      CREATE TABLE $usersTable(
        $userId TEXT PRIMARY KEY,
        $userName TEXT NOT NULL,
        $userEmail TEXT NOT NULL UNIQUE,
        $userMatricula TEXT NOT NULL UNIQUE,
        $userPassword TEXT NOT NULL,
        $userPhotoUrl TEXT,
        $userTotalLoans INTEGER DEFAULT 0,
        $userCreatedAt TEXT NOT NULL
      )
    ''');

    // Tabla de libros
    await db.execute('''
      CREATE TABLE $booksTable(
        $bookId TEXT PRIMARY KEY,
        $bookTitle TEXT NOT NULL,
        $bookAuthor TEXT NOT NULL,
        $bookPublisher TEXT,
        $bookYear INTEGER,
        $bookSynopsis TEXT,
        $bookCoverUrl TEXT,
        $bookAvailableCopies INTEGER DEFAULT 0,
        $bookCategories TEXT,
        $bookKeywords TEXT,
        $bookIsbn TEXT
      )
    ''');

    // Tabla de préstamos
    await db.execute('''
      CREATE TABLE $loansTable(
        $loanId TEXT PRIMARY KEY,
        $loanBookId TEXT NOT NULL,
        $loanUserId TEXT NOT NULL,
        $loanDate TEXT NOT NULL,
        $loanDueDate TEXT NOT NULL,
        $loanReturnDate TEXT,
        $loanStatus TEXT NOT NULL DEFAULT 'active',
        FOREIGN KEY($loanBookId) REFERENCES $booksTable($bookId),
        FOREIGN KEY($loanUserId) REFERENCES $usersTable($userId)
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Aquí irían las migraciones de versiones futuras
  }

  // Cerrar base de datos
  Future<void> close() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  // Limpiar todo
  Future<void> deleteDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, _databaseName);
    await File(path).delete();
    _database = null;
  }
}
