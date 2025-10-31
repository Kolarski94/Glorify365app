import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apk2/screens/home/blocs/get_books_bloc/get_books_bloc.dart';
import 'package:book_repository/book_repository.dart';
import 'package:apk2/screens/home/views/home_details_screen.dart';
import 'package:apk2/screens/home/views/search_screen.dart';
import 'package:user_repository/user_repository.dart'; // Added for MyUser
import 'package:apk2/blocs/authentication_bloc/authentication_bloc.dart'; // Added for AuthenticationBloc
import 'package:apk2/screens/home/views/category_details_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  // Removed _searchQuery, _filteredBooks, and _updateSearchQuery method

  void _navigateToSearchScreen(BuildContext context, List<Book> allBooks) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchScreen(allBooks: allBooks),
      ),
    );
  }

  // Helper za sekciju kategorija (premešteno iz HomeScreen)
  Widget _buildCategoriesSection(BuildContext context) {
    final categories = [
      {'name': 'Psychology', 'icon': Icons.psychology},
      {'name': 'Management & Leadership', 'icon': Icons.business_center},
      {'name': 'Career & Success', 'icon': Icons.trending_up},
      {'name': 'Philosophy', 'icon': Icons.auto_stories},
      {'name': 'Politics', 'icon': Icons.account_balance},
      {'name': 'Productivity', 'icon': Icons.timer},
      {'name': 'Motivation', 'icon': Icons.lightbulb},
      {'name': 'Communication', 'icon': Icons.chat},
      {'name': 'Self-Help', 'icon': Icons.self_improvement},
      {'name': 'Family', 'icon': Icons.family_restroom},
      {'name': 'Happiness', 'icon': Icons.sentiment_very_satisfied},
      {'name': 'Spiritual Growth', 'icon': Icons.spa},
      {'name': 'Health & Wellness', 'icon': Icons.favorite},
      {'name': 'Relationships', 'icon': Icons.people},
      {'name': 'Faith', 'icon': Icons.church},
      {'name': 'Prayer', 'icon': Icons.volunteer_activism},
      {'name': 'Bible Study', 'icon': Icons.menu_book},
      {'name': 'Forgiveness', 'icon': Icons.healing},
      {'name': 'Purpose', 'icon': Icons.my_location},
      {'name': 'Hope', 'icon': Icons.wb_sunny},
      {'name': 'Wisdom', 'icon': Icons.lightbulb_outline},
      {'name': 'Parenting', 'icon': Icons.child_care},
      {'name': 'Youth', 'icon': Icons.school},
      {'name': 'Marriage', 'icon': Icons.favorite_border},
      {'name': 'Peace', 'icon': Icons.nature_people},
      {'name': 'Kindness', 'icon': Icons.emoji_people},
      {'name': 'Gratitude', 'icon': Icons.thumb_up},
      {'name': 'Courage', 'icon': Icons.shield},
      {'name': 'Leadership', 'icon': Icons.flag},
      {'name': 'Community', 'icon': Icons.location_city},
    ];

    // Podeli kategorije u 3 reda
    final rows = <List<Map<String, Object>>>[];
    for (int i = 0; i < 3; i++) {
      rows.add([]);
    }
    // Rasporedi kategorije u redove
    for (int i = 0; i < categories.length; i++) {
      rows[i % 3].add(categories[i]);
    }

    // Kreiranje scroll controller-a za svaki red
    final scrollController1 = ScrollController();
    final scrollController2 = ScrollController();
    final scrollController3 = ScrollController();

    // Funkcija za sinhronizaciju skrolovanja
    void syncScroll(ScrollController source, List<ScrollController> targets,
        double offset) {
      for (final target in targets) {
        if (target.hasClients && target.offset != offset) {
          target.jumpTo(offset.clamp(
            target.position.minScrollExtent,
            target.position.maxScrollExtent,
          ));
        }
      }
    }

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

    Widget buildRow(List<Map<String, Object>> row, ScrollController controller,
        List<ScrollController> otherControllers) {
      return SizedBox(
        height: 50,
        child: NotificationListener<ScrollNotification>(
          onNotification: (ScrollNotification notification) {
            if (notification is ScrollUpdateNotification) {
              syncScroll(controller, otherControllers, controller.offset);
            }
            return false;
          },
          child: ListView.separated(
            controller: controller,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: row.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) => buildCategoryChip(row[index]),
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
            'Categories',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white, // Already white
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: buildRow(rows[0], scrollController1,
              [scrollController2, scrollController3]),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: buildRow(rows[1], scrollController2,
              [scrollController1, scrollController3]),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: buildRow(rows[2], scrollController3,
              [scrollController1, scrollController2]),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Explore', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
      ),
      body: BlocBuilder<AuthenticationBloc, AuthenticationState>(
        builder: (context, authState) {
          MyUser? currentUser;
          if (authState.status == AuthenticationStatus.authenticated) {
            currentUser = authState.user;
          }
          final MyUser effectiveUser = currentUser ?? MyUser.empty;

          return BlocBuilder<GetBooksBloc, GetBooksState>(
            builder: (context, bookState) {
              if (bookState is GetBooksLoading) {
                return const Center(
                    child: CircularProgressIndicator(color: Colors.white));
              } else if (bookState is GetBooksSuccess) {
                final List<Book> booksToDisplay = bookState.books;

                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: GestureDetector(
                        onTap: () =>
                            _navigateToSearchScreen(context, booksToDisplay),
                        child: AbsorbPointer(
                          child: TextField(
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              hintText: 'Search books by title or author...',
                              hintStyle: TextStyle(color: Colors.grey[400]),
                              prefixIcon:
                                  Icon(Icons.search, color: Colors.grey[400]),
                              filled: true,
                              fillColor: Colors.grey[850],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.0),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        // Outer ListView for combined scrolling
                        children: [
                          _buildCategoriesSection(context),
                          const SizedBox(
                              height:
                                  16), // Space between categories and book list
                          const Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 20, vertical: 8),
                            child: Text(
                              'Latest summaries',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          booksToDisplay.isEmpty
                              ? Container(
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.all(
                                      16.0), // Added padding for better appearance
                                  child: const Text(
                                    'No books available to explore.',
                                    style: TextStyle(
                                        color: Colors.white, fontSize: 16),
                                    textAlign: TextAlign.center,
                                  ),
                                )
                              : ListView.builder(
                                  shrinkWrap:
                                      true, // Required for nested ListView
                                  physics:
                                      const NeverScrollableScrollPhysics(), // Required for nested ListView
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0),
                                  itemCount: booksToDisplay.length,
                                  itemBuilder: (context, index) {
                                    final book = booksToDisplay[index];
                                    final double imageWidth =
                                        screenWidth * 0.25;
                                    final double imageHeight = imageWidth * 1.4;

                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => BlocProvider.value(
                                              value:
                                                  BlocProvider.of<GetBooksBloc>(
                                                      context),
                                              child:
                                                  HomeDetailsScreen(book: book),
                                            ),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 16),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              width: imageWidth,
                                              height: imageHeight,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(8.0),
                                                image: book.coverImageUrl
                                                        .isNotEmpty
                                                    ? DecorationImage(
                                                        image: NetworkImage(
                                                            book.coverImageUrl),
                                                        fit: BoxFit.cover,
                                                      )
                                                    : null,
                                                color:
                                                    book.coverImageUrl.isEmpty
                                                        ? Colors.grey[300]
                                                        : Colors.transparent,
                                              ),
                                              child: book.coverImageUrl.isEmpty
                                                  ? const Icon(Icons.book,
                                                      color: Colors.grey,
                                                      size: 30)
                                                  : null,
                                            ),
                                            const SizedBox(width: 16.0),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    book.title,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    book.author,
                                                    style: TextStyle(
                                                      color: Colors.grey[400],
                                                      fontSize: 14,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    book.description,
                                                    style: TextStyle(
                                                      color: Colors.grey[400],
                                                      fontSize: 13,
                                                      height: 1.4,
                                                    ),
                                                    maxLines:
                                                        3, // Adjusted from 2 to 3 for more context
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 12),
                                                  Row(
                                                    children: [
                                                      Icon(
                                                        Icons
                                                            .library_books_outlined,
                                                        size: 16,
                                                        color: Colors.grey[500],
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        '${book.chapterCount ?? "N/A"} chapters',
                                                        style: TextStyle(
                                                          color:
                                                              Colors.grey[500],
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Icon(
                                                        Icons.timer_outlined,
                                                        size: 16,
                                                        color: Colors.grey[500],
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        '${book.estimatedReadingTime?.toString() ?? "N/A"} min',
                                                        style: TextStyle(
                                                          color:
                                                              Colors.grey[500],
                                                          fontSize: 12,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const SizedBox(height: 8),
                                                GestureDetector(
                                                  onTap: () {
                                                    if (currentUser == null) {
                                                      ScaffoldMessenger.of(
                                                              context)
                                                          .showSnackBar(
                                                        const SnackBar(
                                                          content: Text(
                                                              'Please log in to bookmark books.'),
                                                        ),
                                                      );
                                                      return;
                                                    }

                                                    final bookId = book.bookId;
                                                    final updatedBookmarkedIds =
                                                        List<String>.from(
                                                            currentUser
                                                                .bookmarkedBookIds);

                                                    if (updatedBookmarkedIds
                                                        .contains(bookId)) {
                                                      updatedBookmarkedIds
                                                          .remove(bookId);
                                                    } else {
                                                      updatedBookmarkedIds
                                                          .add(bookId);
                                                    }

                                                    final updatedUser =
                                                        currentUser.copyWith(
                                                      bookmarkedBookIds:
                                                          updatedBookmarkedIds,
                                                    );

                                                    context
                                                        .read<
                                                            AuthenticationBloc>()
                                                        .add(UpdateUserData(
                                                            updatedUser));
                                                  },
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(8),
                                                    child: Icon(
                                                      effectiveUser
                                                              .bookmarkedBookIds
                                                              .contains(
                                                                  book.bookId)
                                                          ? Icons.bookmark
                                                          : Icons
                                                              .bookmark_border,
                                                      color: Colors.grey[400],
                                                      size: 24,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ],
                      ),
                    ),
                  ],
                );
              } else if (bookState is GetBooksFailure) {
                return const Center(
                    child: Text('Failed to load books.',
                        style: TextStyle(color: Colors.white)));
              }
              return const Center(
                  child: Text('Loading books...', // Updated placeholder
                      style: TextStyle(color: Colors.white)));
            },
          );
        },
      ),
    );
  }
}
