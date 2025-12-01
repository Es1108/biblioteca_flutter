// lib/utils/constants.dart

class AppConstants {
  // URLs y endpoints
  static const String apiBaseUrl = 'https://api.biblioteca.upemor.edu.mx';
  static const String booksEndpoint = '/api/books';
  static const String loansEndpoint = '/api/loans';
  static const String authEndpoint = '/api/auth';

  // Validaciones
  static const String emailDomain = '@upemor.edu.mx';
  static const int minPasswordLength = 8;
  static const int maxLoanDays = 15;

  // Mensajes
  static const String appName = 'Biblioteca UPEMOR';
  static const String welcomeMessage = 'Bienvenido a la Biblioteca Digital';
  static const String loginError = 'Credenciales incorrectas';
  static const String networkError = 'Error de conexión';
  static const String bookNotAvailable = 'Libro no disponible';
  static const String registrationSuccess = 'Registro exitoso';
  static const String registrationError = 'Error en el registro';

  // Keys para SharedPreferences
  static const String userTokenKey = 'user_token';
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';
  static const String userNameKey = 'user_name';

  // Límites
  static const int maxActiveLoans = 3;
  static const int searchResultsLimit = 20;

  // Categorías de libros
  static const List<String> bookCategories = [
    'Literatura',
    'Clásicos',
    'Realismo Mágico',
    'Adaptaciones',
    'Tecnología',
    'Programación',
    'Informática',
    'Historia',
    'México',
    'Ciencia',
    'Física',
    'Matemáticas',
    'Infantil',
    'Misterio',
    'Thriller',
  ];

  // Regex patterns
  static const String emailPattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
  static const String passwordPattern = r'^(?=.*[A-Z])(?=.*[0-9]).{8,}$';

  // Tiempos de espera
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration splashDuration = Duration(seconds: 2);

  // Paginación
  static const int itemsPerPage = 20;

  // Formato de fechas
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
}
