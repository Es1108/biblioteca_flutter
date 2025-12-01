import '../models/book.dart';

enum LoanStatus { active, returned, overdue, pending, cancelled }

class Loan {
  final String id;
  final String bookId;
  final String userId;
  final DateTime loanDate;
  final DateTime dueDate;
  final DateTime? returnDate;
  final LoanStatus status;
  final Book? book;

  Loan({
    required this.id,
    required this.bookId,
    required this.userId,
    required this.loanDate,
    required this.dueDate,
    this.returnDate,
    required this.status,
    this.book,
  });

  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      id: json['id'] ?? '',
      bookId: json['book_id'] ?? '',
      userId: json['user_id'] ?? '',
      loanDate: DateTime.parse(json['loan_date']),
      dueDate: DateTime.parse(json['due_date']),
      returnDate: json['return_date'] != null
          ? DateTime.parse(json['return_date'])
          : null,
      status: _statusFromString(json['status'] ?? 'active'),
      book: json['book'] != null ? Book.fromJson(json['book']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'book_id': bookId,
      'user_id': userId,
      'loan_date': loanDate.toIso8601String(),
      'due_date': dueDate.toIso8601String(),
      'return_date': returnDate?.toIso8601String(),
      'status': status.toString().split('.').last,
      'book': book?.toJson(),
    };
  }

  static LoanStatus _statusFromString(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return LoanStatus.active;
      case 'returned':
        return LoanStatus.returned;
      case 'overdue':
        return LoanStatus.overdue;
      case 'pending':
        return LoanStatus.pending;
      case 'cancelled':
        return LoanStatus.cancelled;
      default:
        return LoanStatus.active;
    }
  }

  bool get isOverdue {
    if (status == LoanStatus.returned) return false;
    return DateTime.now().isAfter(dueDate);
  }

  int get daysRemaining {
    if (status == LoanStatus.returned) return 0;
    return dueDate.difference(DateTime.now()).inDays;
  }

  Loan copyWith({
    String? id,
    String? bookId,
    String? userId,
    DateTime? loanDate,
    DateTime? dueDate,
    DateTime? returnDate,
    LoanStatus? status,
    Book? book,
  }) {
    return Loan(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      userId: userId ?? this.userId,
      loanDate: loanDate ?? this.loanDate,
      dueDate: dueDate ?? this.dueDate,
      returnDate: returnDate ?? this.returnDate,
      status: status ?? this.status,
      book: book ?? this.book,
    );
  }

  @override
  String toString() {
    return 'Loan(id: $id, bookId: $bookId, status: $status, dueDate: $dueDate)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Loan && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
