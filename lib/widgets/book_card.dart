import 'package:flutter/material.dart';
import '../models/book.dart';
import '../utils/theme.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;

  const BookCard({super.key, required this.book, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen de portada
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                color: Colors.grey[300],
                child: book.coverUrl.isNotEmpty
                    ? Image.asset(
                        book.coverUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.book,
                            size: 50,
                            color: Colors.grey,
                          );
                        },
                      )
                    : const Icon(Icons.book, size: 50, color: Colors.grey),
              ),
            ),
            // Información del libro
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.azulOscuro,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      book.author,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.grisTexto,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(
                          book.isAvailable ? Icons.check_circle : Icons.cancel,
                          size: 14,
                          color: book.isAvailable
                              ? AppTheme.verdeLima
                              : Colors.red,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          book.isAvailable
                              ? '${book.availableCopies} disponible(s)'
                              : 'No disponible',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.grisClaro,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
