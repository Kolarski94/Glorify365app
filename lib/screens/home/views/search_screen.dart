import 'package:flutter/material.dart';
import 'package:book_repository/book_repository.dart';
import 'package:apk2/screens/home/views/home_details_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:user_repository/user_repository.dart';
import 'package:apk2/blocs/authentication_bloc/authentication_bloc.dart';

class SearchScreen extends StatefulWidget {
  final List<Book> allBooks;

  const SearchScreen({super.key, required this.allBooks});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _searchQuery = '';
  List<Book> _filteredBooks = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredBooks = List.from(widget.allBooks);
    _searchController.addListener(() {
      _updateSearchQuery(_searchController.text);
    });
  }

  void _updateSearchQuery(String newQuery) {
    setState(() {
      _searchQuery = newQuery.trim();
      if (_searchQuery.isEmpty) {
        _filteredBooks = List.from(widget.allBooks);
      } else {
        _filteredBooks = widget.allBooks
            .where((book) =>
                book.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                book.author.toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(
            color: Colors.white), // Adjusted icon theme for dark background
        title: Container(
          decoration: BoxDecoration(
            color: Colors.grey[800], // Adjusted for dark theme
            borderRadius: BorderRadius.circular(25),
          ),
          child: TextField(
            controller: _searchController,
            autofocus: true,
            style: const TextStyle(
                color: Colors.white), // Adjusted text color for dark theme
            decoration: InputDecoration(
              hintText: 'Search by title or author...',
              hintStyle: TextStyle(
                  color: Colors.grey[400]), // Adjusted hint text color
              border: InputBorder.none,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: Icon(Icons.clear,
                          color: Colors
                              .grey[400]), // Adjusted icon color, removed const
                      onPressed: () {
                        _searchController.clear();
                      },
                    )
                  : null,
            ),
          ),
        ),
        actions: const [
          // TextButton(
          //   onPressed: () => Navigator.pop(context),
          //   child: const Text(
          //     'Cancel',
          //     style: TextStyle(color: Colors.blueAccent, fontSize: 16), // Adjusted for visibility
          //   ),
          // ),
        ],
      ),
      body: BlocBuilder<AuthenticationBloc, AuthenticationState>(
        builder: (context, authState) {
          MyUser? currentUser;
          if (authState.status == AuthenticationStatus.authenticated) {
            currentUser = authState.user;
          }
          final MyUser effectiveUser = currentUser ?? MyUser.empty;

          if (_searchQuery.isEmpty) {
            return const SizedBox.shrink(); // Show only search bar initially
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    const Text(
                      'Result',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.grey[700],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_filteredBooks.length}',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _filteredBooks.isEmpty
                    ? Center(
                        child: Text(
                          'No books found for "$_searchQuery"',
                          style:
                              const TextStyle(color: Colors.grey, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        itemCount: _filteredBooks.length,
                        itemBuilder: (context, index) {
                          final book = _filteredBooks[index];
                          final double imageWidth = screenWidth * 0.25;
                          final double imageHeight = imageWidth * 1.4;

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      HomeDetailsScreen(book: book),
                                ),
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: imageWidth,
                                    height: imageHeight,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(8.0),
                                      image: book.coverImageUrl.isNotEmpty
                                          ? DecorationImage(
                                              image: NetworkImage(
                                                  book.coverImageUrl),
                                              fit: BoxFit.cover,
                                            )
                                          : null,
                                      color: book.coverImageUrl.isEmpty
                                          ? Colors.grey[300]
                                          : Colors.transparent,
                                    ),
                                    child: book.coverImageUrl.isEmpty
                                        ? const Icon(Icons.book,
                                            color: Colors.grey, size: 30)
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
                                            color: Colors
                                                .white, // Adjusted text color
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          book.author,
                                          style: TextStyle(
                                            color: Colors.grey[
                                                400], // Adjusted text color
                                            fontSize: 14,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          book.description,
                                          style: TextStyle(
                                            color: Colors.grey[
                                                400], // Adjusted text color
                                            fontSize: 13,
                                            height: 1.4,
                                          ),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Icon(
                                              Icons.library_books_outlined,
                                              size: 16,
                                              color: Colors.grey[500],
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${book.chapterCount ?? "N/A"} chapters',
                                              style: TextStyle(
                                                color: Colors.grey[500],
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(
                                                width: 8), // Added spacing
                                            Icon(
                                              // Added icon for reading time
                                              Icons.timer_outlined,
                                              size: 16,
                                              color: Colors.grey[500],
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              // Added estimated reading time
                                              '${book.estimatedReadingTime?.toString() ?? "N/A"} min',
                                              style: TextStyle(
                                                color: Colors.grey[500],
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
                                          // currentUser is from the authState in the BlocBuilder
                                          if (currentUser == null) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                    'Please log in to bookmark books.'),
                                              ),
                                            );
                                            return;
                                          }

                                          // No need for setState here as BlocBuilder will handle UI updates
                                          final bookId = book.bookId;
                                          final updatedBookmarkedIds =
                                              List<String>.from(currentUser
                                                  .bookmarkedBookIds);

                                          if (updatedBookmarkedIds
                                              .contains(bookId)) {
                                            updatedBookmarkedIds.remove(bookId);
                                          } else {
                                            updatedBookmarkedIds.add(bookId);
                                          }

                                          final updatedUser =
                                              currentUser.copyWith(
                                            bookmarkedBookIds:
                                                updatedBookmarkedIds,
                                          );

                                          context
                                              .read<AuthenticationBloc>()
                                              .add(UpdateUserData(updatedUser));
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          child: Icon(
                                            effectiveUser.bookmarkedBookIds
                                                    .contains(book.bookId)
                                                ? Icons.bookmark
                                                : Icons.bookmark_border,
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
              ),
            ],
          );
        },
      ),
    );
  }
}
