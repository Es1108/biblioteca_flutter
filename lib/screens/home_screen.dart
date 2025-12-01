import 'package:biblioteca/models/user.dart';
import 'package:biblioteca/providers/auth_provider.dart';
import 'package:biblioteca/providers/book_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../utils/constants.dart';
import '../utils/theme.dart';
import '../widgets/book_card.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/drawer_menu.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  User? user;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final bookProvider = context.read<BookProvider>();
    final authProvider = context.read<AuthProvider>();

    await bookProvider.getAllBooks();
    user = await authProvider.getCurrentUser();
  }

  void _onNavBarTap(int index) {
    setState(() => _currentIndex = index);

    switch (index) {
      case 0:
        // Ya estamos en Home
        break;
      case 1:
        Navigator.pushNamed(context, '/search');
        break;
      case 2:
        Navigator.pushNamed(context, '/my-loans');
        break;
      case 3:
        Navigator.pushNamed(context, '/profile');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Biblioteca UPEMOR')),
      drawer: DrawerMenu(
        userName: user != null ? user!.name : '',
        userEmail: user != null ? user!.email : '',
      ),
      body: Consumer<BookProvider>(
        builder: (context, bookProvider, _) {
          if (bookProvider.errorMessage != null) {
            return Center(child: Text(bookProvider.errorMessage!));
          }

          return RefreshIndicator(
            onRefresh: _loadBooks,
            child: bookProvider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Bienvenida
                          Text(
                            '¡Bienvenido!',
                            style: Theme.of(context).textTheme.displayMedium,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Explora nuestro catálogo de libros',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 24),

                          // Barra de búsqueda rápida
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: TextField(
                              decoration: InputDecoration(
                                hintText: 'Buscar libros, autores...',
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: AppTheme.verdeBosque,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                              ),
                              onTap: () {
                                Navigator.pushNamed(context, '/search');
                              },
                              readOnly: true,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Categorías rápidas
                          Text(
                            'Categorías',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 40,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: AppConstants.bookCategories.length,
                              itemBuilder: (context, index) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: ActionChip(
                                    label: Text(
                                      AppConstants.bookCategories[index],
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    backgroundColor: AppTheme.grisCalido,
                                    labelStyle: const TextStyle(
                                      color: AppTheme.azulOscuro,
                                    ),
                                    onPressed: () {
                                      Navigator.pushNamed(
                                        context,
                                        '/search',
                                        arguments: {
                                          'category': AppConstants
                                              .bookCategories[index],
                                        },
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Libros destacados
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Libros Destacados',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.pushNamed(context, '/search');
                                },
                                child: const Text(
                                  'Ver todos',
                                  style: TextStyle(color: AppTheme.verdeLima),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Grid de libros
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.65,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                            itemCount: bookProvider.books.length,
                            itemBuilder: (context, index) {
                              return BookCard(
                                book: bookProvider.books[index],
                                onTap: () {
                                  Navigator.pushNamed(
                                    context,
                                    '/book-detail',
                                    arguments: bookProvider.books[index],
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
          );
        },
      ),

      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavBarTap,
      ),
    );
  }
}
