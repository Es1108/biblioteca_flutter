import 'package:biblioteca/providers/auth_provider.dart';
import 'package:biblioteca/providers/loan_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../utils/theme.dart';
import '../widgets/custom_button.dart';

class BookDetailScreen extends StatefulWidget {
  final Book book;

  const BookDetailScreen({super.key, required this.book});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  Future<void> _requestLoan() async {
    final authProvider = context.read<AuthProvider>();
    final loanProvider = context.read<LoanProvider>();

    if (await loanProvider.requestLoan(
      widget.book.id,
      authProvider.currentUser!.id,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Préstamo de "${widget.book.title}" solicitado exitosamente',
          ),
          backgroundColor: AppTheme.verdeLima,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            loanProvider.errorMessage ?? 'Este libro no está disponible',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del Libro')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen de portada
            Container(
              width: double.infinity,
              height: 300,
              color: AppTheme.grisCalido,
              child: widget.book.coverUrl.isNotEmpty
                  ? Image.asset(
                      widget.book.coverUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.book,
                            size: 150,
                            color: Colors.grey,
                          ),
                        );
                      },
                    )
                  : const Center(
                      child: Icon(Icons.book, size: 100, color: Colors.grey),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título
                  Text(
                    widget.book.title,
                    style: Theme.of(
                      context,
                    ).textTheme.displayLarge?.copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 8),

                  // Autor
                  Row(
                    children: [
                      const Icon(
                        Icons.person,
                        size: 16,
                        color: AppTheme.grisTexto,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        widget.book.author,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Editorial y año
                  Row(
                    children: [
                      const Icon(
                        Icons.business,
                        size: 16,
                        color: AppTheme.grisTexto,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.book.publisher} • ${widget.book.year}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // ISBN
                  Row(
                    children: [
                      const Icon(
                        Icons.qr_code,
                        size: 16,
                        color: AppTheme.grisTexto,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'ISBN: ${widget.book.isbn}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Disponibilidad
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: widget.book.isAvailable
                          ? AppTheme.verdeLima.withValues(alpha: 0.2)
                          : Colors.red.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: widget.book.isAvailable
                            ? AppTheme.verdeLima
                            : Colors.red,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          widget.book.isAvailable
                              ? Icons.check_circle
                              : Icons.cancel,
                          color: widget.book.isAvailable
                              ? AppTheme.verdeLima
                              : Colors.red,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.book.isAvailable
                              ? '${widget.book.availableCopies} copias disponibles'
                              : 'No disponible',
                          style: TextStyle(
                            color: widget.book.isAvailable
                                ? AppTheme.verdeBosque
                                : Colors.red[900],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Categorías
                  Text(
                    'Categorías',
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.book.categories.map((category) {
                      return Chip(
                        label: Text(category),
                        backgroundColor: AppTheme.grisCalido,
                        labelStyle: const TextStyle(
                          color: AppTheme.azulOscuro,
                          fontSize: 12,
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Sinopsis
                  Text(
                    'Sinopsis',
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.book.synopsis,
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.justify,
                  ),
                  const SizedBox(height: 20),

                  // Palabras clave
                  if (widget.book.keywords.isNotEmpty) ...[
                    Text(
                      'Palabras clave',
                      style: Theme.of(
                        context,
                      ).textTheme.titleLarge?.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: widget.book.keywords.map((keyword) {
                        return ActionChip(
                          label: Text(keyword),
                          backgroundColor: AppTheme.beigeClaro,
                          side: const BorderSide(color: AppTheme.grisCalido),
                          labelStyle: const TextStyle(
                            color: AppTheme.azulOscuro,
                            fontSize: 12,
                          ),
                          onPressed: () {
                            // Buscar libros con esta palabra clave
                            Navigator.pushNamed(
                              context,
                              '/search',
                              arguments: {'keyword': keyword},
                            );
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Botón de solicitar préstamo
                  Consumer<LoanProvider>(
                    builder: (context, loanProvider, child) {
                      return CustomButton(
                        text: 'Solicitar Préstamo',
                        onPressed: _requestLoan,
                        isLoading: loanProvider.isLoading,
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
