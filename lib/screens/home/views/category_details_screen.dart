import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../blocs/authentication_bloc/authentication_bloc.dart'; // Imports AuthenticationState and AuthenticationEvent too
import '../blocs/get_books_bloc/get_books_bloc.dart'; // Imports GetBooksState, GetBooksLoading, GetBooksSuccess, GetBooksFailure too
import 'home_details_screen.dart';
import 'package:user_repository/user_repository.dart'; // Imports MyUser

class CategoryDetailsScreen extends StatelessWidget {
  final String categoryName;
  final IconData categoryIcon;

  const CategoryDetailsScreen({
    super.key,
    required this.categoryName,
    required this.categoryIcon,
  });

  String _getCategoryDescription(String name) {
    switch (name) {
      case 'Psychology':
        return 'Explore the depths of the human mind and behavior. Understand motivations, emotions, and the science behind how we think and act, all through a lens of faith and well-being.';
      case 'Spiritual Growth':
        return 'Embark on a transformative journey to deepen your connection with God. Discover practices, insights, and wisdom to nurture your spirit and live a more fulfilling, faith-centered life.';
      case 'Health & Wellness':
        return 'Learn how to care for your body as a temple of the Holy Spirit. Find guidance on nutrition, fitness, mental well-being, and holistic health principles for a vibrant life.';
      case 'Bible Study':
        return 'Dive deep into the scriptures and uncover timeless truths. Enhance your understanding of God\'s word with insightful studies and resources designed for spiritual enlightenment.';
      case 'Family':
        return 'Strengthen family bonds and navigate the joys and challenges of family life with faith-based guidance. Discover resources for building a loving and supportive home environment.';
      default:
        return 'Discover insights and resources related to $name. Deepen your understanding and grow in your journey.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final String description = _getCategoryDescription(categoryName);

    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocBuilder<AuthenticationBloc, AuthenticationState>(
        // Outer BlocBuilder for Authentication
        builder: (context, authState) {
          final MyUser currentUser =
              authState.user ?? MyUser.empty; // Get currentUser from authState

          return BlocBuilder<GetBooksBloc, GetBooksState>(
            // Inner BlocBuilder for GetBooks
            builder: (context, getBooksState) {
              if (getBooksState is GetBooksLoading) {
                return const Center(
                    child: CircularProgressIndicator(color: Colors.white));
              } else if (getBooksState is GetBooksSuccess) {
                final allBooks = getBooksState.books;
                final categoryBooks = allBooks
                    .where((book) => book.genres.contains(categoryName))
                    .toList();

                return CustomScrollView(
                  slivers: <Widget>[
                    SliverAppBar(
                      expandedHeight: 250.0,
                      pinned: true,
                      floating: false,
                      backgroundColor: Colors.black,
                      iconTheme: const IconThemeData(color: Colors.white),
                      flexibleSpace: FlexibleSpaceBar(
                        centerTitle: true,
                        title: Text(
                          categoryName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 22.0,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        titlePadding: const EdgeInsets.only(
                            left: 16.0, bottom: 16.0, right: 16.0),
                        background: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.grey[900]!,
                                Colors.black,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(height: 40),
                                Icon(
                                  categoryIcon,
                                  size: 80.0,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                                const SizedBox(height: 10),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'About $categoryName',
                              style: TextStyle(
                                fontSize: 24.0,
                                fontWeight: FontWeight.bold,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                            const SizedBox(height: 12.0),
                            Divider(color: Colors.grey[700], thickness: 1),
                            const SizedBox(height: 12.0),
                            Text(
                              description,
                              style: TextStyle(
                                fontSize: 16.0,
                                color: Colors.white.withOpacity(0.7),
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 24.0),
                            if (categoryBooks.isNotEmpty)
                              Text(
                                'Books in $categoryName',
                                style: TextStyle(
                                  fontSize: 22.0, // Adjusted font size
                                  fontWeight: FontWeight.bold, // Added bold
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                            const SizedBox(height: 16.0),
                          ],
                        ),
                      ),
                    ),
                    if (categoryBooks.isNotEmpty)
                      SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (BuildContext context, int index) {
                            final book = categoryBooks[index];
                            // Use currentUser from the outer AuthenticationBloc builder
                            final isBookmarked = currentUser.bookmarkedBookIds
                                .contains(book.bookId);

                            final screenWidth =
                                MediaQuery.of(context).size.width;
                            final double imageWidth = screenWidth * 0.25;
                            final double imageHeight = imageWidth * 1.4;

                            return GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BlocProvider.value(
                                      value: BlocProvider.of<GetBooksBloc>(
                                          context),
                                      child: HomeDetailsScreen(book: book),
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                margin: const EdgeInsets.only(
                                    bottom: 16,
                                    left: 24,
                                    right:
                                        24), // Matched padding from SliverToBoxAdapter
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: imageWidth,
                                      height: imageHeight,
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                        image: book.coverImageUrl.isNotEmpty
                                            ? DecorationImage(
                                                image: NetworkImage(
                                                    book.coverImageUrl),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                        color: book.coverImageUrl.isEmpty
                                            ? Colors.grey[
                                                800] // Darker placeholder for dark theme
                                            : Colors.transparent,
                                      ),
                                      child: book.coverImageUrl.isEmpty
                                          ? Icon(Icons.book_outlined,
                                              color: Colors.grey[600], size: 40)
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
                                              fontWeight: FontWeight.bold,
                                              fontSize: 17.0,
                                              color: Colors.white,
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            book.author,
                                            style: TextStyle(
                                              fontSize: 14.0,
                                              color: Colors.grey[400],
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            book.description,
                                            style: TextStyle(
                                              fontSize: 13.0,
                                              color: Colors.grey[500],
                                            ),
                                            maxLines:
                                                2, // Consistent with explore screen if it has this limit
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 12),
                                          Row(
                                            children: [
                                              Icon(Icons.menu_book,
                                                  color: Colors.grey[600],
                                                  size: 16),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${book.chapterCount ?? 'N/A'} Chapters',
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey[600]),
                                              ),
                                              const SizedBox(width: 12),
                                              Icon(Icons.timer_outlined,
                                                  color: Colors.grey[600],
                                                  size: 16),
                                              const SizedBox(width: 4),
                                              Text(
                                                book.estimatedReadingTime !=
                                                        null
                                                    ? '${book.estimatedReadingTime} min read'
                                                    : 'N/A',
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey[600]),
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
                                        const SizedBox(
                                            height:
                                                4), // Adjust spacing if needed
                                        GestureDetector(
                                          onTap: () {
                                            if (currentUser != MyUser.empty) {
                                              List<String>
                                                  updatedBookmarkedIds =
                                                  List.from(currentUser
                                                      .bookmarkedBookIds);
                                              if (isBookmarked) {
                                                updatedBookmarkedIds
                                                    .remove(book.bookId);
                                              } else {
                                                updatedBookmarkedIds
                                                    .add(book.bookId);
                                              }
                                              context
                                                  .read<AuthenticationBloc>()
                                                  .add(
                                                    UpdateUserData(
                                                      // Use currentUser from the outer AuthenticationBloc builder
                                                      currentUser.copyWith(
                                                        bookmarkedBookIds:
                                                            updatedBookmarkedIds,
                                                      ),
                                                    ),
                                                  );
                                            }
                                          },
                                          child: Icon(
                                            isBookmarked
                                                ? Icons.bookmark
                                                : Icons.bookmark_border,
                                            color: isBookmarked
                                                ? Colors.blueAccent
                                                : Colors.grey[600],
                                            size: 28,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                          childCount: categoryBooks.length,
                        ),
                      )
                    else if (categoryBooks.isEmpty)
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 50.0, horizontal: 24.0),
                          child: Center(
                            child: Text(
                              'No books found in the "$categoryName" category yet. Check back later!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 16.0,
                                color: Colors.white
                                    .withOpacity(0.7), // Adjusted color
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              } else if (getBooksState is GetBooksFailure) {
                return const Center(
                    // Generic error message as GetBooksFailure doesn't carry specific error details
                    child: Text('Failed to load books. Please try again later.',
                        style: TextStyle(color: Colors.red)));
              }
              // Fallback for any other unhandled state, or if GetBooksInitial is the state
              return const Center(
                  child: Text('Loading category details...',
                      style: TextStyle(color: Colors.white)));
            },
          );
        },
      ),
    );
  }
}
