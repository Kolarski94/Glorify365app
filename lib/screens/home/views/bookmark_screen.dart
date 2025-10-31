import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apk2/screens/home/blocs/get_books_bloc/get_books_bloc.dart';
import 'package:apk2/screens/home/views/home_details_screen.dart';
import 'package:user_repository/user_repository.dart';
import 'package:apk2/blocs/authentication_bloc/authentication_bloc.dart';
import 'package:book_repository/book_repository.dart'; // Added for Book model
import 'package:apk2/screens/home/views/read_summary_screen.dart'; // Added for navigation

class BookmarkScreen extends StatefulWidget {
  const BookmarkScreen({super.key});

  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends State<BookmarkScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _getActualChapterTitle(Book book, int index) {
    if (book.chapterTitles != null &&
        index >= 0 &&
        index < book.chapterTitles!.length &&
        book.chapterTitles![index].isNotEmpty) {
      return book.chapterTitles![index];
    }
    return 'Chapter ${index + 1}';
  }

  Book? _findBookById(List<Book> books, String bookId) {
    for (final book in books) {
      if (book.bookId == bookId) {
        return book;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Saved Items', style: TextStyle(color: Colors.white)),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.grey[600],
          indicatorColor: Colors.deepPurpleAccent,
          tabs: const [
            Tab(text: 'Books'),
            Tab(text: 'Impressions'),
          ],
        ),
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
                final allBooks = bookState.books;

                return TabBarView(
                  controller: _tabController,
                  children: [
                    // Tab 1: Bookmarked Books
                    _buildBookmarkedBooksList(
                        effectiveUser, allBooks, currentUser),
                    // Tab 2: Bookmarked Impressions
                    _buildBookmarkedImpressionsList(
                        effectiveUser, allBooks, currentUser),
                  ],
                );
              } else if (bookState is GetBooksFailure) {
                return const Center(
                  child: Text(
                    'Failed to load data.',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                );
              }
              return const Center(
                child: Text(
                  'Loading data...',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildBookmarkedBooksList(
      MyUser effectiveUser, List<Book> allBooks, MyUser? currentUser) {
    final List<String> userBookBookmarks = effectiveUser.bookmarkedBookIds;
    final bookmarkedBooks = allBooks
        .where((book) => userBookBookmarks.contains(book.bookId))
        .toList();

    if (bookmarkedBooks.isEmpty) {
      return Center(
        child: Text(
          currentUser == null
              ? 'Please log in to see your bookmarked books.'
              : 'You haven\'t bookmarked any books yet.',
          style: const TextStyle(color: Colors.white, fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: bookmarkedBooks.length,
      itemBuilder: (context, index) {
        final book = bookmarkedBooks[index];
        final screenWidth = MediaQuery.of(context).size.width;
        final double imageWidth = screenWidth * 0.25;
        final double imageHeight = imageWidth * 1.4;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => HomeDetailsScreen(book: book),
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
                            image: NetworkImage(book.coverImageUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                    color: book.coverImageUrl.isEmpty
                        ? Colors.grey[800]
                        : Colors.transparent,
                  ),
                  child: book.coverImageUrl.isEmpty
                      ? Icon(Icons.book, color: Colors.grey[600], size: 40)
                      : null,
                ),
                const SizedBox(width: 16.0),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: const TextStyle(
                          color: Colors.white,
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
                          color: Colors.grey[400],
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        book.description,
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 13,
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // ... (other book details like chapter count, reading time can be added here if needed)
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
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Please log in to manage bookmarks.'),
                            ),
                          );
                          return;
                        }
                        final bookId = book.bookId;
                        final updatedBookmarkedIds =
                            List<String>.from(currentUser.bookmarkedBookIds);

                        if (updatedBookmarkedIds.contains(bookId)) {
                          updatedBookmarkedIds.remove(bookId);
                        } else {
                          updatedBookmarkedIds.add(bookId);
                        }
                        final updatedUser = currentUser.copyWith(
                          bookmarkedBookIds: updatedBookmarkedIds,
                        );
                        context
                            .read<AuthenticationBloc>()
                            .add(UpdateUserData(updatedUser));
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          effectiveUser.bookmarkedBookIds.contains(book.bookId)
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          color: Colors.deepPurpleAccent,
                          size: 26,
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
    );
  }

  Widget _buildBookmarkedImpressionsList(
      MyUser effectiveUser, List<Book> allBooks, MyUser? currentUser) {
    final List<BookmarkedImpressionEntity> userImpressionBookmarks =
        effectiveUser.bookmarkedImpressions;

    if (userImpressionBookmarks.isEmpty) {
      return Center(
        child: Text(
          currentUser == null
              ? 'Please log in to see your bookmarked impressions.'
              : 'You haven\'t bookmarked any impressions yet.',
          style: const TextStyle(color: Colors.white, fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: userImpressionBookmarks.length,
      itemBuilder: (context, index) {
        final impressionBookmark = userImpressionBookmarks[index];
        final Book? book = _findBookById(allBooks, impressionBookmark.bookId);

        if (book == null) {
          // If the book is not found, display a placeholder or an error message.
          // This prevents errors if a bookmarked impression refers to a deleted/missing book.
          return ListTile(
            title: Text(
                'Book not found for impression: "${impressionBookmark.impressionTextPreview}"'),
            subtitle: Text('Book ID: ${impressionBookmark.bookId}'),
          );
        }

        final chapterTitle =
            _getActualChapterTitle(book, impressionBookmark.chapterIndex);

        return Card(
          color: Colors.grey[900],
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            title: Text(
              book.title,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  chapterTitle,
                  style: TextStyle(color: Colors.grey[400], fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  '"${impressionBookmark.impressionTextPreview}"',
                  style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 14,
                      fontStyle: FontStyle.italic),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.clear, color: Colors.deepPurpleAccent),
              tooltip: 'Remove Bookmark',
              onPressed: () {
                if (currentUser == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please log in to manage bookmarks.'),
                    ),
                  );
                  return;
                }
                List<BookmarkedImpressionEntity> updatedImpressions =
                    List.from(currentUser.bookmarkedImpressions);

                updatedImpressions.removeWhere((bm) =>
                    bm.bookId == impressionBookmark.bookId &&
                    bm.chapterIndex == impressionBookmark.chapterIndex &&
                    bm.impressionIndexInChapter ==
                        impressionBookmark.impressionIndexInChapter);

                final updatedUser = currentUser.copyWith(
                    bookmarkedImpressions: updatedImpressions);
                context
                    .read<AuthenticationBloc>()
                    .add(UpdateUserData(updatedUser));
              },
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReadSummaryScreen(
                    book: book,
                    initialChapterIndex:
                        impressionBookmark.chapterIndex, // Pass chapter index
                    // Pass impressionIndexInChapter to ReadSummaryScreen
                    // ReadSummaryScreen needs to be adapted to use this
                  ),
                ),
              ).then((_) {
                // Optional: Refresh state if needed after returning from ReadSummaryScreen
                if (mounted) {
                  setState(() {});
                }
              });
            },
          ),
        );
      },
    );
  }
}
