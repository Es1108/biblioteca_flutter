import 'package:biblioteca/providers/auth_provider.dart';
import 'package:biblioteca/providers/loan_provider.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/loan.dart';
import '../utils/theme.dart';
import '../widgets/bottom_nav_bar.dart';

class MyLoansScreen extends StatefulWidget {
  const MyLoansScreen({super.key});

  @override
  State<MyLoansScreen> createState() => _MyLoansScreenState();
}

class _MyLoansScreenState extends State<MyLoansScreen> {
  @override
  void initState() {
    super.initState();
    _loadLoans();
  }

  Future<void> _loadLoans() async {
    final loanProvider = context.read<LoanProvider>();
    final authProvider = context.read<AuthProvider>();

    loanProvider.getLoanHistory(authProvider.currentUser!.id);
  }

  Future<void> _returnBook(Loan loan) async {
    final loanProvider = context.read<LoanProvider>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar devolución'),
        content: Text('¿Confirmas la devolución de "${loan.book?.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirmar'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      loanProvider.returnBook(loan.id, loan.bookId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Libro devuelto exitosamente'),
          backgroundColor: AppTheme.verdeLima,
        ),
      );
    }
  }

  Future<void> _renewLoan(Loan loan) async {
    final loanProvider = context.read<LoanProvider>();

    if (await loanProvider.renewLoan(loan.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Préstamo renovado por 15 días más'),
          backgroundColor: AppTheme.verdeLima,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            loanProvider.errorMessage ??
                'No se pueden renovar préstamos vencidos',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _getStatusColor(Loan loan) {
    if (loan.isOverdue) return Colors.red;
    if (loan.daysRemaining <= 3) return Colors.orange;
    return AppTheme.verdeLima;
  }

  String _getStatusText(Loan loan) {
    if (loan.isOverdue) {
      return 'Vencido hace ${loan.daysRemaining.abs()} días';
    } else if (loan.daysRemaining == 0) {
      return 'Vence hoy';
    } else if (loan.daysRemaining == 1) {
      return 'Vence mañana';
    } else {
      return 'Vence en ${loan.daysRemaining} días';
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Préstamos'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadLoans),
        ],
      ),
      body: Consumer<LoanProvider>(
        builder: (context, loanProvider, child) {
          if (loanProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          if (loanProvider.activeLoans.isEmpty) {
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.library_books_outlined,
                    size: 80,
                    color: AppTheme.grisClaro,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No tienes préstamos activos',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Explora el catálogo y solicita un libro',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/home');
                    },
                    icon: const Icon(Icons.search),
                    label: const Text('EXPLORAR CATÁLOGO'),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: _loadLoans,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Estadísticas
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.verdeBosque,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text(
                            '${loanProvider.activeLoans.length}',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.beigeClaro,
                            ),
                          ),
                          const Text(
                            'Préstamos\nActivos',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppTheme.beigeClaro,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: 1,
                        height: 50,
                        color: AppTheme.beigeClaro.withValues(alpha: 0.3),
                      ),
                      Column(
                        children: [
                          Text(
                            '${loanProvider.activeLoans.where((l) => l.isOverdue).length}',
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                          const Text(
                            'Vencidos',
                            style: TextStyle(
                              color: AppTheme.beigeClaro,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Lista de préstamos
                ...loanProvider.activeLoans.map((loan) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Portada del libro (miniatura)
                              Container(
                                width: 60,
                                height: 90,
                                decoration: BoxDecoration(
                                  color: Colors.grey[300],
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child:
                                    loan.book?.coverUrl != null &&
                                        loan.book!.coverUrl.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(4),
                                        child: Image.asset(
                                          loan.book!.coverUrl,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.book,
                                        size: 30,
                                        color: Colors.grey,
                                      ),
                              ),
                              const SizedBox(width: 16),

                              // Información del libro
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      loan.book?.title ?? 'Sin título',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.azulOscuro,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      loan.book?.author ?? 'Autor desconocido',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppTheme.grisTexto,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Información de fechas
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Préstamo:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.grisClaro,
                                      ),
                                    ),
                                    Text(
                                      dateFormat.format(loan.loanDate),
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Devolución:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.grisClaro,
                                      ),
                                    ),
                                    Text(
                                      dateFormat.format(loan.dueDate),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: _getStatusColor(loan),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Estado
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                loan,
                              ).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: _getStatusColor(loan)),
                            ),
                            child: Text(
                              _getStatusText(loan),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _getStatusColor(loan),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Botones de acción
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => _renewLoan(loan),
                                  icon: const Icon(Icons.refresh, size: 18),
                                  label: const Text('Renovar'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppTheme.verdeBosque,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _returnBook(loan),
                                  icon: const Icon(Icons.check, size: 18),
                                  label: const Text('Devolver'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/home');
          } else if (index == 1) {
            Navigator.pushReplacementNamed(context, '/search');
          } else if (index == 3) {
            Navigator.pushReplacementNamed(context, '/profile');
          }
        },
      ),
    );
  }
}
