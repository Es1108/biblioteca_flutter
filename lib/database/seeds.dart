import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../database/database_helper.dart';

class DatabaseSeeds {
  static const String _userId = 'user-001';

  static Future<void> seedDatabase() async {
    final db = await DatabaseHelper().database;

    try {
      final userCount = await db.rawQuery('SELECT COUNT(*) FROM users');
      if ((userCount.first['COUNT(*)'] as int) > 0) {
        print('Base de datos ya contiene datos, saltando seeds');
        return;
      }

      print('Insertando datos iniciales...');

      await _seedUsers(db);

      await _seedBooks(db);

      await _seedLoans(db);

      print('✅ Datos iniciales insertados correctamente');
    } catch (e) {
      print('❌ Error al insertar datos iniciales: $e');
    }
  }

  static Future<void> _seedUsers(Database db) async {
    final users = [
      {
        'id': _userId,
        'name': 'Juan Pérez García',
        'email': 'juan.perez@upemor.edu.mx',
        'matricula': 'AGAO241496',
        'password': 'Password123',
        'photo_url': null,
        'total_loans': 2,
        'created_at': DateTime(2024, 1, 15).toIso8601String(),
      },
      {
        'id': 'user-002',
        'name': 'María López Rodríguez',
        'email': 'maria.lopez@upemor.edu.mx',
        'matricula': 'MLRO240502',
        'password': 'SecurePass456',
        'photo_url': null,
        'total_loans': 1,
        'created_at': DateTime(2024, 3, 10).toIso8601String(),
      },
      {
        'id': 'user-003',
        'name': 'Carlos Mendoza Torres',
        'email': 'carlos.mendoza@upemor.edu.mx',
        'matricula': 'CMTO241008',
        'password': 'MyPassword789',
        'photo_url': null,
        'total_loans': 0,
        'created_at': DateTime(2024, 6, 20).toIso8601String(),
      },
    ];

    for (var user in users) {
      await db.insert(
        DatabaseHelper.usersTable,
        user,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    print('✅ ${users.length} usuarios insertados');
  }

  static Future<void> _seedBooks(Database db) async {
    final books = [
      {
        'id': 'book-001',
        'title': 'Don Quijote de la Mancha',
        'author': 'Miguel de Cervantes',
        'publisher': 'Editorial Planeta',
        'year': 1605,
        'synopsis':
            'La historia de un hidalgo manchego que pierde la razón y se convierte en caballero andante.',
        'cover_url': 'assets/books/DonQuijoteMancha.jpg',
        'available_copies': 3,
        'categories': '["Literatura", "Clásicos"]',
        'keywords': '["aventura", "humor", "España"]',
        'isbn': '978-8408021469',
      },
      {
        'id': 'book-002',
        'title': 'Cien años de soledad',
        'author': 'Gabriel García Márquez',
        'publisher': 'Editorial Sudamericana',
        'year': 1967,
        'synopsis':
            'La historia de la familia Buendía a lo largo de cien años en el pueblo de Macondo.',
        'cover_url': 'assets/books/CienAnosSoledad.jpg',
        'available_copies': 2,
        'categories': '["Literatura", "Realismo Mágico"]',
        'keywords': '["familia", "tiempo", "magia", "Colombia"]',
        'isbn': '978-9501401837',
      },
      {
        'id': 'book-003',
        'title': 'El Quijote (Adaptación)',
        'author': 'Miguel de Cervantes',
        'publisher': 'Editorial Anaya',
        'year': 2010,
        'synopsis': 'Versión adaptada y resumida de la obra clásica.',
        'cover_url': 'assets/books/DonQuijote.jpg',
        'available_copies': 5,
        'categories': '["Literatura", "Adaptaciones"]',
        'keywords': '["aventura", "clásico"]',
        'isbn': '978-8469830246',
      },
      {
        'id': 'book-004',
        'title': 'Introducción a la Programación en Python',
        'author': 'Guido van Rossum',
        'publisher': 'O\'Reilly Media',
        'year': 2020,
        'synopsis':
            'Guía completa para aprender Python desde cero, cubriendo conceptos básicos hasta avanzados.',
        'cover_url': 'assets/books/IntoPython.jpg',
        'available_copies': 4,
        'categories': '["Tecnología", "Programación"]',
        'keywords': '["python", "programación", "código"]',
        'isbn': '978-1491961742',
      },
      {
        'id': 'book-005',
        'title': 'Estructuras de Datos y Algoritmos',
        'author': 'Mark Allen Weiss',
        'publisher': 'Addison-Wesley',
        'year': 2013,
        'synopsis':
            'Fundamentos esenciales para el desarrollo de software eficiente y escalable.',
        'cover_url': 'assets/books/EDyA.jpg',
        'available_copies': 2,
        'categories': '["Tecnología", "Informática"]',
        'keywords': '["algoritmos", "estructuras", "java", "c++"]',
        'isbn': '978-0133350685',
      },
      {
        'id': 'book-006',
        'title': 'Historía de México',
        'author': 'Enrique Krauze',
        'publisher': 'FCE (Fondo de Cultura Económica)',
        'year': 1997,
        'synopsis':
            'Análisis profundo de los momentos más importantes de la historia mexicana.',
        'cover_url': 'assets/books/HistoriaMexico.jpg',
        'available_copies': 3,
        'categories': '["Historia", "México"]',
        'keywords': '["méxico", "historia", "política"]',
        'isbn': '978-9681600457',
      },
      {
        'id': 'book-007',
        'title': 'Física Moderna',
        'author': 'Kenneth S. Krane',
        'publisher': 'John Wiley & Sons',
        'year': 2012,
        'synopsis':
            'Introducción a la física cuántica, relatividad y física nuclear para estudiantes de licenciatura.',
        'cover_url': 'assets/books/FisicaModerna.jpg',
        'available_copies': 1,
        'categories': '["Ciencia", "Física"]',
        'keywords': '["física", "cuántica", "relatividad"]',
        'isbn': '978-1119136484',
      },
      {
        'id': 'book-008',
        'title': 'Ecuaciones Diferenciales',
        'author': 'Dennis G. Zill',
        'publisher': 'Cengage Learning',
        'year': 2016,
        'synopsis':
            'Estudio completo de ecuaciones diferenciales ordinarias y parciales con aplicaciones.',
        'cover_url': 'assets/books/EcuacionesDiferenciales.jpg',
        'available_copies': 2,
        'categories': '["Matemáticas"]',
        'keywords': '["ecuaciones", "diferenciales", "cálculo"]',
        'isbn': '978-1305965720',
      },
      {
        'id': 'book-009',
        'title': 'El Principito',
        'author': 'Antoine de Saint-Exupéry',
        'publisher': 'Reynal & Company',
        'year': 1943,
        'synopsis':
            'Una fábula poética sobre un joven príncipe que viaja por el universo buscando sentido a la vida.',
        'cover_url': 'assets/books/ElPrincipito.jpg',
        'available_copies': 4,
        'categories': '["Literatura", "Infantil"]',
        'keywords': '["cuento", "filosofía", "amistad"]',
        'isbn': '978-1101652619',
      },
      {
        'id': 'book-010',
        'title': 'El Código Da Vinci',
        'author': 'Dan Brown',
        'publisher': 'Doubleday',
        'year': 2003,
        'synopsis':
            'Una emocionante novela de misterio y suspenso basada en símbolos históricos y religión.',
        'cover_url': 'assets/books/CodigoVinci.jpg',
        'available_copies': 3,
        'categories': '["Misterio", "Thriller"]',
        'keywords': '["suspenso", "misterio", "código"]',
        'isbn': '978-0385504209',
      },
      {
        'id': 'book-011',
        'title': 'Syndrome of a down',
        'author': 'Yo merenges',
        'publisher': 'Carlos Melos',
        'year': 1959,
        'synopsis':
            'Syndrome of a downSyndrome of a downSyndrome of a downSyndrome of a downSyndrome of a downSyndrome of a downSyndrome of a down.',
        'cover_url': 'assets/books/SyndromeOfADown.jpg',
        'available_copies': 21,
        'categories':
            '["Literatura", "Clásicos", "Realismo Mágico", "Adaptaciones", "Física"]',
        'keywords':
            '["Sindrome", "Down", "Carlos", "Alonso", "Esmeralda", "Ariana"]',
        'isbn': '978-0385504209',
      },
    ];

    for (var book in books) {
      await db.insert(
        DatabaseHelper.booksTable,
        book,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    print('✅ ${books.length} libros insertados');
  }

  static Future<void> _seedLoans(Database db) async {
    final now = DateTime.now();
    final loans = [
      {
        'id': const Uuid().v4(),
        'book_id': 'book-001',
        'user_id': _userId,
        'loan_date': now.subtract(const Duration(days: 10)).toIso8601String(),
        'due_date': now.add(const Duration(days: 5)).toIso8601String(),
        'return_date': null,
        'status': 'active',
      },
      {
        'id': const Uuid().v4(),
        'book_id': 'book-004',
        'user_id': _userId,
        'loan_date': now.subtract(const Duration(days: 5)).toIso8601String(),
        'due_date': now.add(const Duration(days: 10)).toIso8601String(),
        'return_date': null,
        'status': 'active',
      },
      {
        'id': const Uuid().v4(),
        'book_id': 'book-002',
        'user_id': 'user-002',
        'loan_date': now.subtract(const Duration(days: 20)).toIso8601String(),
        'due_date': now.subtract(const Duration(days: 5)).toIso8601String(),
        'return_date': now.toIso8601String(),
        'status': 'returned',
      },
    ];

    for (var loan in loans) {
      await db.insert(
        DatabaseHelper.loansTable,
        loan,
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }

    print('✅ ${loans.length} préstamos insertados');
  }
}
