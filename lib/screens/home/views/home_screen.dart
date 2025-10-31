import 'package:apk2/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:apk2/screens/home/blocs/get_books_bloc/get_books_bloc.dart';
import 'package:apk2/screens/home/views/home_details_screen.dart';
import 'package:apk2/screens/home/views/category_details_screen.dart';
import 'package:apk2/screens/home/views/streak_screen.dart'; // Import for StreakScreen
import 'package:book_repository/book_repository.dart';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Helper za horizontalnu listu knjiga
  Widget _buildBookSection(
      BuildContext context, String title, List<Book> books) {
    // Prefer const only for compile-time constants
    final screenWidth = MediaQuery.of(context).size.width;
    const listViewHorizontalPadding =
        32.0; // 16px levo + 16px desno za ListView.separated padding
    const double spacingBetweenBooks = 8.0; // Eksplicitno definisan double

    // Izračunaj širinu za BookTile tako da 2.5 pločice budu vidljive
    final double bookTileWidth =
        (screenWidth - listViewHorizontalPadding - (2 * spacingBetweenBooks)) /
            2.5;

    // Izračunaj visinu BookTile-a na osnovu odnosa stranica slike 2:3 i prostora za tekst
    // Slika sada zauzima celu širinu bookTileWidth
    final double imageHeight = bookTileWidth * (3.0 / 2.0);
    const double textAndSpacingHeight =
        35.0; // Procenjena visina za naslov (2 reda) i razmak
    final double bookTileHeight = imageHeight + textAndSpacingHeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white, // Already white, good for dark theme
            ),
          ),
        ),
        SizedBox(
          height: bookTileHeight, // Koristi izračunatu visinu
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: books.length,
            separatorBuilder: (_, __) => const SizedBox(
                width:
                    spacingBetweenBooks), // Koristi definisan razmak, ne mora biti const
            itemBuilder: (context, index) {
              final book = books[index];
              return BookTile(
                book: book,
                tileWidth: bookTileWidth, // Prosledi izračunatu širinu
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BlocProvider.value(
                        value: BlocProvider.of<GetBooksBloc>(context),
                        child: HomeDetailsScreen(book: book),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // Helper za "You might also like" sekciju
  Widget _buildYouMightAlsoLikeSection(BuildContext context) {
    final categories = [
      {'name': 'Spiritual Growth', 'icon': Icons.spa},
      {'name': 'Health & Wellness', 'icon': Icons.favorite},
      {'name': 'Relationships', 'icon': Icons.people},
      {'name': 'Faith', 'icon': Icons.church},
      {'name': 'Prayer', 'icon': Icons.volunteer_activism},
      {'name': 'Bible Study', 'icon': Icons.menu_book},
    ];

    Widget buildCategoryChip(Map<String, Object> category) {
      return Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2A3441), // Dark background for chip
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                Colors.white.withOpacity(0.2), // Brighter border for dark theme
            width: 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (newContext) => BlocProvider.value(
                    value: BlocProvider.of<GetBooksBloc>(context),
                    child: CategoryDetailsScreen(
                      categoryName: category['name'] as String,
                      categoryIcon: category['icon'] as IconData,
                    ),
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    category['icon'] as IconData,
                    color: Colors.white, // Icon color white
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    category['name'] as String,
                    style: const TextStyle(
                      color: Colors.white, // Text color white
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Text(
            'You Might Also Like',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(
          height: 50,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) =>
                buildCategoryChip(categories[index]),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Adventist Hub',
            style: TextStyle(color: Colors.white)), // AppBar title white
        backgroundColor: Colors.black, // AppBar background black
        iconTheme:
            const IconThemeData(color: Colors.white), // For back button if any
        actions: [
          BlocBuilder<AuthenticationBloc, AuthenticationState>(
            builder: (context, state) {
              if (state.status == AuthenticationStatus.authenticated &&
                  state.user != null) {
                return IconButton(
                  icon: Row(
                    children: [
                      const Icon(Icons.local_fire_department,
                          color: Colors.orangeAccent), // Remains orange
                      const SizedBox(width: 4),
                      Text(
                        '${state.user!.currentStreak}',
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white), // Streak text white
                      ),
                    ],
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const StreakScreen()),
                    );
                  },
                );
              }
              return const SizedBox
                  .shrink(); // Return empty if not authenticated
            },
          ),
          const SizedBox(width: 16), // Add some padding to the right
        ],
      ),
      body: BlocProvider(
        create: (context) => GetBooksBloc(FirebaseBookRepository())
          ..add(FetchBooks()), // Corrected instantiation and event
        child: BlocBuilder<GetBooksBloc, GetBooksState>(
          builder: (context, state) {
            if (state is GetBooksLoading) {
              return const Center(
                  child: CircularProgressIndicator(
                      color:
                          Colors.orangeAccent)); // Adjusted loading indicator
            } else if (state is GetBooksSuccess) {
              if (state.books.isEmpty) {
                return const Center(
                    child: Text('No books found.',
                        style: TextStyle(
                            color:
                                Colors.grey))); // Adjusted empty message color
              } // Sekcije knjiga prilagođene Adventist Hub aplikaciji za summary i insight
              final books = state.books;
              final recommended = books.take(8).toList();
              final popular = books.length > 8
                  ? books.sublist(8, min(books.length, 16))
                  : books;
              final motivation = books.length > 16
                  ? books.sublist(16, min(books.length, 24))
                  : books;
              final spiritualGrowth = books.length > 24
                  ? books.sublist(24, min(books.length, 32))
                  : books;
              final bibleStudy = books.length > 32
                  ? books.sublist(32, min(books.length, 40))
                  : books;
              final prayerAndMeditation = books.length > 40
                  ? books.sublist(40, min(books.length, 48))
                  : books;
              final christianLiving = books.length > 48
                  ? books.sublist(48, min(books.length, 56))
                  : books;
              final propheticInsights = books.length > 56
                  ? books.sublist(56, min(books.length, 64))
                  : books;
              final healthAndWellness = books.length > 64
                  ? books.sublist(64, min(books.length, 72))
                  : books;
              final familyAndRelationships = books.length > 72
                  ? books.sublist(72, min(books.length, 80))
                  : books;
              final youthAndEducation = books.length > 80
                  ? books.sublist(80, min(books.length, 88))
                  : books;

              return ListView(
                padding: const EdgeInsets.only(top: 0, bottom: 24),
                children: [
                  // Recommended Books
                  _buildBookSection(
                      context, 'Recommended for You', recommended),
                  const SizedBox(height: 16),

                  // Popular
                  _buildBookSection(context, 'Most Popular', popular),
                  const SizedBox(height: 16),

                  // You Might Also Like Section
                  _buildYouMightAlsoLikeSection(context),
                  const SizedBox(height: 16),

                  // Spiritual Growth
                  _buildBookSection(
                      context, 'Spiritual Growth', spiritualGrowth),
                  const SizedBox(height: 16),

                  // Bible Study
                  _buildBookSection(
                      context, 'Bible Study & Insights', bibleStudy),
                  const SizedBox(height: 16),

                  // Prayer and Meditation
                  _buildBookSection(
                      context, 'Prayer & Meditation', prayerAndMeditation),
                  const SizedBox(height: 16),

                  // Christian Living
                  _buildBookSection(
                      context, 'Christian Living', christianLiving),
                  const SizedBox(height: 16),

                  // Motivation
                  _buildBookSection(
                      context, 'Motivation & Inspiration', motivation),
                  const SizedBox(height: 16),

                  // Prophetic Insights
                  _buildBookSection(
                      context, 'Prophetic Insights', propheticInsights),
                  const SizedBox(height: 16),

                  // Health and Wellness
                  _buildBookSection(
                      context, 'Health & Wellness', healthAndWellness),
                  const SizedBox(height: 16),

                  // Family and Relationships
                  _buildBookSection(context, 'Family & Relationships',
                      familyAndRelationships),
                  const SizedBox(height: 16),

                  // Youth and Education
                  _buildBookSection(
                      context, 'Youth & Education', youthAndEducation),
                ],
              );
            } else if (state is GetBooksFailure) {
              return const Center(
                  child: Text('Failed to load books.',
                      style: TextStyle(
                          color: Colors
                              .redAccent))); // Adjusted failure message color
            }
            return const Center(
                child: Text('Welcome! Fetching books...',
                    style: TextStyle(
                        color: Colors.grey))); // Adjusted welcome message color
          },
        ),
      ),
    );
  }
}
