import 'package:flutter/material.dart';

class AppTheme {
  static const Color verdeBosque = Color(0xFF355E3B);
  static const Color beigeClaro = Color(0xFFF5F5DC);
  static const Color grisCalido = Color(0xFFD1C7B7);
  static const Color azulOscuro = Color(0xFF000080);
  static const Color verdeLima = Color(0xFF9ACD32);
  static const Color grisTexto = Color(0xFF666666);
  static const Color grisClaro = Color(0xFF999999);

  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: verdeBosque,
      scaffoldBackgroundColor: beigeClaro,
      fontFamily: 'Roboto',

      appBarTheme: const AppBarTheme(
        backgroundColor: verdeBosque,
        foregroundColor: beigeClaro,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Roboto',
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: beigeClaro,
        ),
      ),

      // Configuración de botones
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: verdeLima,
          foregroundColor: Colors.white,
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),

      // Configuración de campos de texto
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: grisCalido, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: grisCalido, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: verdeBosque, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.red, width: 1.5),
        ),
        labelStyle: const TextStyle(color: grisTexto, fontSize: 14),
        hintStyle: const TextStyle(color: grisClaro, fontSize: 14),
      ),

      // Tipografía
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: azulOscuro,
        ),
        displayMedium: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: azulOscuro,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: azulOscuro,
        ),
        bodyLarge: TextStyle(fontSize: 16, color: Colors.black),
        bodyMedium: TextStyle(fontSize: 14, color: grisTexto),
        bodySmall: TextStyle(fontSize: 12, color: grisClaro),
      ),

      // Configuración de tarjetas
      cardTheme: CardThemeData(
        color: grisCalido,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // Bottom Navigation Bar
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: verdeBosque,
        selectedItemColor: verdeLima,
        unselectedItemColor: beigeClaro,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}
