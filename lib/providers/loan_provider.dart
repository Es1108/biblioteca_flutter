import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../database/database_helper.dart';
import '../models/book.dart';
import '../models/loan.dart';

class LoanProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Loan> _activeLoans = [];
  List<Loan> _loanHistory = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Loan> get activeLoans => _activeLoans;
  List<Loan> get loanHistory => _loanHistory;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Solicitar préstamo
  Future<bool> requestLoan(String bookId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final db = await _dbHelper.database;

      // Verificar que el libro existe y hay copias disponibles
      final bookResult = await db.query(
        DatabaseHelper.booksTable,
        where: '${DatabaseHelper.bookId} = ?',
        whereArgs: [bookId],
      );

      if (bookResult.isEmpty) {
        _errorMessage = 'Libro no encontrado';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final book = Book.fromJson(bookResult.first);
      if (book.availableCopies <= 0) {
        _errorMessage = 'No hay copias disponibles';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Crear el préstamo
      final loanId = const Uuid().v4();
      final now = DateTime.now();
      final dueDate = now.add(const Duration(days: 15));

      await db.insert(DatabaseHelper.loansTable, {
        DatabaseHelper.loanId: loanId,
        DatabaseHelper.loanBookId: bookId,
        DatabaseHelper.loanUserId: userId,
        DatabaseHelper.loanDate: now.toIso8601String(),
        DatabaseHelper.loanDueDate: dueDate.toIso8601String(),
        DatabaseHelper.loanStatus: 'active',
      });

      // Reducir copias disponibles
      final newAvailableCopies = book.availableCopies - 1;
      await db.update(
        DatabaseHelper.booksTable,
        {DatabaseHelper.bookAvailableCopies: newAvailableCopies},
        where: '${DatabaseHelper.bookId} = ?',
        whereArgs: [bookId],
      );

      // Recargar préstamos activos
      await getActiveLoans(userId);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error solicitando préstamo: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Obtener préstamos activos del usuario
  Future<List<Loan>> getActiveLoans(String userId) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query(
        DatabaseHelper.loansTable,
        where:
            '${DatabaseHelper.loanUserId} = ? AND ${DatabaseHelper.loanStatus} = ?',
        whereArgs: [userId, 'active'],
      );

      _activeLoans = await _loansWithBooks(result);
      notifyListeners();
      return _activeLoans;
    } catch (e) {
      _errorMessage = 'Error obteniendo préstamos activos: $e';
      notifyListeners();
      return [];
    }
  }

  // Obtener historial de préstamos
  Future<List<Loan>> getLoanHistory(String userId) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query(
        DatabaseHelper.loansTable,
        where: '${DatabaseHelper.loanUserId} = ?',
        whereArgs: [userId],
      );

      _loanHistory = await _loansWithBooks(result);
      notifyListeners();
      return _loanHistory;
    } catch (e) {
      _errorMessage = 'Error obteniendo historial: $e';
      notifyListeners();
      return [];
    }
  }

  // Devolver libro
  Future<bool> returnBook(String loanId, String bookId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final db = await _dbHelper.database;

      // Actualizar estado del préstamo
      await db.update(
        DatabaseHelper.loansTable,
        {
          DatabaseHelper.loanStatus: 'returned',
          DatabaseHelper.loanReturnDate: DateTime.now().toIso8601String(),
        },
        where: '${DatabaseHelper.loanId} = ?',
        whereArgs: [loanId],
      );

      // Obtener el libro
      final bookResult = await db.query(
        DatabaseHelper.booksTable,
        where: '${DatabaseHelper.bookId} = ?',
        whereArgs: [bookId],
      );

      if (bookResult.isNotEmpty) {
        final book = Book.fromJson(bookResult.first);
        // Incrementar copias disponibles
        await db.update(
          DatabaseHelper.booksTable,
          {DatabaseHelper.bookAvailableCopies: book.availableCopies + 1},
          where: '${DatabaseHelper.bookId} = ?',
          whereArgs: [bookId],
        );
      }

      _activeLoans.removeWhere((l) => l.id == loanId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error devolviendo libro: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Renovar préstamo
  Future<bool> renewLoan(String loanId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final db = await _dbHelper.database;

      // Obtener el préstamo actual
      final loanResult = await db.query(
        DatabaseHelper.loansTable,
        where: '${DatabaseHelper.loanId} = ?',
        whereArgs: [loanId],
      );

      if (loanResult.isEmpty) {
        _errorMessage = 'Préstamo no encontrado';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final loan = Loan.fromJson(loanResult.first);
      final newDueDate = loan.dueDate.add(const Duration(days: 15));

      // Actualizar fecha de vencimiento
      await db.update(
        DatabaseHelper.loansTable,
        {DatabaseHelper.loanDueDate: newDueDate.toIso8601String()},
        where: '${DatabaseHelper.loanId} = ?',
        whereArgs: [loanId],
      );

      // Actualizar en la lista local
      final index = _activeLoans.indexWhere((l) => l.id == loanId);
      if (index != -1) {
        _activeLoans[index] = _activeLoans[index].copyWith(dueDate: newDueDate);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error renovando préstamo: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Obtener detalles de un préstamo
  Future<Loan?> getLoanById(String loanId) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query(
        DatabaseHelper.loansTable,
        where: '${DatabaseHelper.loanId} = ?',
        whereArgs: [loanId],
      );

      if (result.isEmpty) return null;

      final loanData = result.first;
      final book = await _getBook(
        loanData[DatabaseHelper.loanBookId] as String,
      );

      return Loan.fromJson({...loanData, 'book': book?.toJson()});
    } catch (e) {
      _errorMessage = 'Error obteniendo préstamo: $e';
      notifyListeners();
      return null;
    }
  }

  // Helper: obtener préstamos con información de libros
  Future<List<Loan>> _loansWithBooks(
    List<Map<String, dynamic>> loanResults,
  ) async {
    final loans = <Loan>[];

    for (final loanData in loanResults) {
      final bookId = loanData[DatabaseHelper.loanBookId] as String;
      final book = await _getBook(bookId);

      loans.add(Loan.fromJson({...loanData, 'book': book?.toJson()}));
    }

    return loans;
  }

  // Helper: obtener libro por ID
  Future<Book?> _getBook(String bookId) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query(
        DatabaseHelper.booksTable,
        where: '${DatabaseHelper.bookId} = ?',
        whereArgs: [bookId],
      );

      if (result.isEmpty) return null;
      return Book.fromJson(result.first);
    } catch (e) {
      return null;
    }
  }
}
