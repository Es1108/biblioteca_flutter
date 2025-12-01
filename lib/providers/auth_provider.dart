import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../database/database_helper.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    await _loadUserFromPreferences();
  }

  // Login
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final db = await _dbHelper.database;

      // Buscar usuario en la base de datos
      final result = await db.query(
        DatabaseHelper.usersTable,
        where:
            '${DatabaseHelper.userEmail} = ? AND ${DatabaseHelper.userPassword} = ?',
        whereArgs: [email, password],
      );

      if (result.isEmpty) {
        _errorMessage = 'Credenciales incorrectas';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentUser = User.fromJson(result.first);
      await _saveUserToPreferences(_currentUser!);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error en login: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Registro
  Future<bool> register({
    required String name,
    required String email,
    required String matricula,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final db = await _dbHelper.database;

      // Verificar si el email o matrícula ya existen
      final emailExists = await db.query(
        DatabaseHelper.usersTable,
        where: '${DatabaseHelper.userEmail} = ?',
        whereArgs: [email],
      );

      if (emailExists.isNotEmpty) {
        _errorMessage = 'El email ya está registrado';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final matriculaExists = await db.query(
        DatabaseHelper.usersTable,
        where: '${DatabaseHelper.userMatricula} = ?',
        whereArgs: [matricula],
      );

      if (matriculaExists.isNotEmpty) {
        _errorMessage = 'La matrícula ya está registrada';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Crear nuevo usuario
      final userId = const Uuid().v4();
      final now = DateTime.now().toIso8601String();

      final newUser = User(
        id: userId,
        name: name,
        email: email,
        matricula: matricula,
        photoUrl: null,
        totalLoans: 0,
        createdAt: DateTime.now(),
        password: password,
      );

      await db.insert(DatabaseHelper.usersTable, {
        DatabaseHelper.userId: userId,
        DatabaseHelper.userName: name,
        DatabaseHelper.userEmail: email,
        DatabaseHelper.userMatricula: matricula,
        DatabaseHelper.userPassword: password,
        DatabaseHelper.userPhotoUrl: null,
        DatabaseHelper.userTotalLoans: 0,
        DatabaseHelper.userCreatedAt: now,
      });

      _currentUser = newUser;
      await _saveUserToPreferences(_currentUser!);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error en registro: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Obtener usuario actual
  Future<User?> getCurrentUser() async {
    if (_currentUser != null) {
      return _currentUser;
    }

    try {
      await _loadUserFromPreferences();
      return _currentUser;
    } catch (e) {
      _errorMessage = 'Error obteniendo usuario: $e';
      notifyListeners();
      return null;
    }
  }

  // Logout
  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('current_user_id');
    await prefs.remove('current_user_email');
    notifyListeners();
  }

  // Verificar si está autenticado
  Future<bool> isAuthenticated() async {
    if (_currentUser != null) {
      return true;
    }

    await _loadUserFromPreferences();
    return _currentUser != null;
  }

  // Guardar usuario en SharedPreferences
  Future<void> _saveUserToPreferences(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_user_id', user.id);
    await prefs.setString('current_user_email', user.email);
  }

  // Cargar usuario desde SharedPreferences
  Future<void> _loadUserFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString('current_user_id');
    final email = prefs.getString('current_user_email');

    if (userId != null && email != null) {
      try {
        final db = await _dbHelper.database;
        final result = await db.query(
          DatabaseHelper.usersTable,
          where: '${DatabaseHelper.userId} = ?',
          whereArgs: [userId],
        );

        if (result.isNotEmpty) {
          _currentUser = User.fromJson(result.first);
          notifyListeners();
        }
      } catch (e) {
        _errorMessage = 'Error cargando usuario: $e';
        notifyListeners();
      }
    }
  }
}
