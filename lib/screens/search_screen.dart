// lib/screens/search_screen.dart
import 'package:biblioteca/providers/book_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';
import '../widgets/book_card.dart';
import '../widgets/bottom_nav_bar.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  List<Book> _allBooks = [];
  List<Book> _filteredBooks = [];
  String? _selectedCategory;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadBooks() {
    setState(() {
      _loadAllBooks();
    });
  }

  Future<void> _loadAllBooks() async {
    final bookProvider = context.read<BookProvider>();
    _allBooks = await bookProvider.getAllBooks();
    _filteredBooks = _allBooks;
  }

  void _performSearch(String query) {
    setState(() {
      if (query.isEmpty && _selectedCategory == null) {
        _filteredBooks = _allBooks;
      } else {
        _filteredBooks = _allBooks.where((book) {
          bool matchesQuery =
              query.isEmpty ||
              book.title.toLowerCase().contains(query.toLowerCase()) ||
              book.author.toLowerCase().contains(query.toLowerCase()) ||
              book.keywords.any(
                (k) => k.toLowerCase().contains(query.toLowerCase()),
              );

          bool matchesCategory =
              _selectedCategory == null ||
              book.categories.contains(_selectedCategory);

          return matchesQuery && matchesCategory;
        }).toList();
      }
    });
  }

  void _filterByCategory(String? category) {
    setState(() {
      _selectedCategory = category;
      _performSearch(_searchController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buscar Libros'),
        actions: [
          IconButton(
            icon: Icon(
              _showFilters ? Icons.filter_alt : Icons.filter_alt_outlined,
            ),
            onPressed: () {
              setState(() => _showFilters = !_showFilters);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.verdeBosque,
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Buscar por título, autor o palabras clave...',
                hintStyle: TextStyle(
                  color: Colors.white.withValues(alpha: 0.7),
                ),
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white),
                        onPressed: () {
                          _searchController.clear();
                          _performSearch('');
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: _performSearch,
            ),
          ),

          // Filtros expandibles
          if (_showFilters) ...[
            Container(
              padding: const EdgeInsets.all(16),
              color: AppTheme.beigeClaro,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filtrar por categoría:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.azulOscuro,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('Todas'),
                        selected: _selectedCategory == null,
                        onSelected: (selected) => _filterByCategory(null),
                        selectedColor: AppTheme.verdeLima,
                        backgroundColor: AppTheme.grisCalido,
                      ),
                      ...AppConstants.bookCategories.map((category) {
                        return FilterChip(
                          label: Text(category),
                          selected: _selectedCategory == category,
                          onSelected: (selected) => _filterByCategory(category),
                          selectedColor: AppTheme.verdeLima,
                          backgroundColor: AppTheme.grisCalido,
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ],

          // Resultados
          Expanded(
            child: Consumer<BookProvider>(
              builder: (context, bookProvider, _) {
                if (bookProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (bookProvider.errorMessage != null) {
                  return Center(child: Text(bookProvider.errorMessage!));
                }

                if (_filteredBooks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.search_off,
                          size: 80,
                          color: AppTheme.grisClaro,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No se encontraron resultados',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Intenta con otros términos de búsqueda',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        '${_filteredBooks.length} resultado(s) encontrado(s)',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.65,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemCount: _filteredBooks.length,
                        itemBuilder: (context, index) {
                          return BookCard(
                            book: _filteredBooks[index],
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                '/book-detail',
                                arguments: _filteredBooks[index],
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/home');
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, '/my-loans');
          } else if (index == 3) {
            Navigator.pushReplacementNamed(context, '/profile');
          }
        },
      ),
    );
  }
}
