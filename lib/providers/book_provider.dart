import 'dart:convert';

import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/book.dart';

class BookProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Book> _books = [];
  List<Book> _searchResults = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Book> get books => _books;
  List<Book> get searchResults => _searchResults;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Obtener todos los libros
  Future<List<Book>> getAllBooks() async {
    _isLoading = true;
    _errorMessage = null;
    Future.microtask(notifyListeners);

    try {
      final db = await _dbHelper.database;
      final result = await db.query(DatabaseHelper.booksTable);

      _books = result.map((json) => Book.fromJson(json)).toList();
      _isLoading = false;
      Future.microtask(notifyListeners);
      return _books;
    } catch (e) {
      _errorMessage = 'Error obteniendo libros: $e';
      _isLoading = false;
      Future.microtask(notifyListeners);
      return [];
    }
  }

  // Obtener libro por ID
  Future<Book?> getBookById(String bookId) async {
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
      _errorMessage = 'Error obteniendo libro: $e';
      notifyListeners();
      return null;
    }
  }

  // Buscar libros
  Future<List<Book>> searchBooks({
    String? query,
    String? category,
    String? author,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    Future.microtask(notifyListeners);

    try {
      final db = await _dbHelper.database;

      // Construir la consulta WHERE dinámicamente
      final whereConditions = <String>[];
      final whereArgs = <dynamic>[];

      if (query != null && query.isNotEmpty) {
        whereConditions.add(
          '(${DatabaseHelper.bookTitle} LIKE ? OR ${DatabaseHelper.bookAuthor} LIKE ? OR ${DatabaseHelper.bookKeywords} LIKE ?)',
        );
        final searchTerm = '%$query%';
        whereArgs.addAll([searchTerm, searchTerm, searchTerm]);
      }

      if (category != null && category.isNotEmpty) {
        whereConditions.add('${DatabaseHelper.bookCategories} LIKE ?');
        whereArgs.add('%$category%');
      }

      if (author != null && author.isNotEmpty) {
        whereConditions.add('${DatabaseHelper.bookAuthor} LIKE ?');
        whereArgs.add('%$author%');
      }

      final where = whereConditions.isNotEmpty
          ? whereConditions.join(' AND ')
          : null;

      final result = await db.query(
        DatabaseHelper.booksTable,
        where: where,
        whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      );

      _searchResults = result.map((json) => Book.fromJson(json)).toList();
      _isLoading = false;
      Future.microtask(notifyListeners);
      return _searchResults;
    } catch (e) {
      _errorMessage = 'Error buscando libros: $e';
      _isLoading = false;
      Future.microtask(notifyListeners);
      return [];
    }
  }

  // Obtener libros destacados
  Future<List<Book>> getFeaturedBooks() async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query(DatabaseHelper.booksTable, limit: 5);

      return result.map((json) => Book.fromJson(json)).toList();
    } catch (e) {
      _errorMessage = 'Error obteniendo libros destacados: $e';
      notifyListeners();
      return [];
    }
  }

  // Obtener libros por categoría
  Future<List<Book>> getBooksByCategory(String category) async {
    try {
      final db = await _dbHelper.database;
      final result = await db.query(
        DatabaseHelper.booksTable,
        where: '${DatabaseHelper.bookCategories} LIKE ?',
        whereArgs: ['%$category%'],
      );

      return result.map((json) => Book.fromJson(json)).toList();
    } catch (e) {
      _errorMessage = 'Error obteniendo libros por categoría: $e';
      notifyListeners();
      return [];
    }
  }

  // Agregar un libro
  Future<bool> addBook(Book book) async {
    try {
      final db = await _dbHelper.database;
      await db.insert(DatabaseHelper.booksTable, {
        DatabaseHelper.bookId: book.id,
        DatabaseHelper.bookTitle: book.title,
        DatabaseHelper.bookAuthor: book.author,
        DatabaseHelper.bookPublisher: book.publisher,
        DatabaseHelper.bookYear: book.year,
        DatabaseHelper.bookSynopsis: book.synopsis,
        DatabaseHelper.bookCoverUrl: book.coverUrl,
        DatabaseHelper.bookAvailableCopies: book.availableCopies,
        DatabaseHelper.bookCategories: jsonEncode(book.categories),
        DatabaseHelper.bookKeywords: jsonEncode(book.keywords),
        DatabaseHelper.bookIsbn: book.isbn,
      });

      _books.add(book);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error agregando libro: $e';
      notifyListeners();
      return false;
    }
  }

  // Actualizar un libro
  Future<bool> updateBook(Book book) async {
    try {
      final db = await _dbHelper.database;
      await db.update(
        DatabaseHelper.booksTable,
        {
          DatabaseHelper.bookTitle: book.title,
          DatabaseHelper.bookAuthor: book.author,
          DatabaseHelper.bookPublisher: book.publisher,
          DatabaseHelper.bookYear: book.year,
          DatabaseHelper.bookSynopsis: book.synopsis,
          DatabaseHelper.bookCoverUrl: book.coverUrl,
          DatabaseHelper.bookAvailableCopies: book.availableCopies,
          DatabaseHelper.bookCategories: jsonEncode(book.categories),
          DatabaseHelper.bookKeywords: jsonEncode(book.keywords),
          DatabaseHelper.bookIsbn: book.isbn,
        },
        where: '${DatabaseHelper.bookId} = ?',
        whereArgs: [book.id],
      );

      final index = _books.indexWhere((b) => b.id == book.id);
      if (index != -1) {
        _books[index] = book;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Error actualizando libro: $e';
      notifyListeners();
      return false;
    }
  }

  // Eliminar un libro
  Future<bool> deleteBook(String bookId) async {
    try {
      final db = await _dbHelper.database;
      await db.delete(
        DatabaseHelper.booksTable,
        where: '${DatabaseHelper.bookId} = ?',
        whereArgs: [bookId],
      );

      _books.removeWhere((b) => b.id == bookId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error eliminando libro: $e';
      notifyListeners();
      return false;
    }
  }
}
