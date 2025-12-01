class User {
  final String id;
  final String name;
  final String email;
  final String matricula;
  final String password;
  final String? photoUrl;
  final int totalLoans;
  final DateTime createdAt;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.matricula,
    required this.password,
    this.photoUrl,
    this.totalLoans = 0,
    required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      matricula: json['matricula'] ?? '',
      password: json['password'] ?? '',
      photoUrl: json['photo_url'],
      totalLoans: json['total_loans'] ?? 0,
      createdAt: DateTime.parse(
        json['created_at'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'matricula': matricula,
      'password': password,
      'photo_url': photoUrl,
      'total_loans': totalLoans,
      'created_at': createdAt.toIso8601String(),
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? matricula,
    String? password,
    String? photoUrl,
    int? totalLoans,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      matricula: matricula ?? this.matricula,
      password: password ?? this.password,
      photoUrl: photoUrl ?? this.photoUrl,
      totalLoans: totalLoans ?? this.totalLoans,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, name: $name, email: $email, matricula: $matricula)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
