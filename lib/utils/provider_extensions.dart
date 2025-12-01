import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Extensión para acceder fácilmente a los providers
extension ProviderExtensions on BuildContext {
  /// Acceso rápido a AuthProvider
  T getProvider<T>() => read<T>();

  /// Mostrar SnackBar con mensaje de error
  void showError(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Mostrar SnackBar con mensaje de éxito
  void showSuccess(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Mostrar SnackBar con mensaje de info
  void showInfo(String message) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Mostrar diálogo de carga
  void showLoadingDialog({String message = 'Cargando...'}) {
    showDialog(
      context: this,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Text(message),
          ],
        ),
      ),
    );
  }

  /// Cerrar diálogo de carga
  void hideLoadingDialog() {
    Navigator.of(this).pop();
  }
}

/// Clase para estados comunes
class AppState {
  static const String loading = 'loading';
  static const String success = 'success';
  static const String error = 'error';
  static const String empty = 'empty';
}

/// Wrapper para manejar resultados de operaciones
class Result<T> {
  final T? data;
  final String? error;
  final bool isSuccess;

  Result.success(this.data) : error = null, isSuccess = true;

  Result.error(this.error) : data = null, isSuccess = false;
}

/// Clase para manejar paginación
class PaginatedList<T> {
  final List<T> items;
  final int currentPage;
  final int totalPages;
  final int totalItems;

  PaginatedList({
    required this.items,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
  });

  bool get hasNextPage => currentPage < totalPages;
  bool get hasPreviousPage => currentPage > 1;
}
