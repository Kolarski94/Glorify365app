import 'package:flutter/material.dart';
import 'package:book_repository/book_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // Added import
import '../blocs/get_books_bloc/get_books_bloc.dart'; // Added import
import 'category_details_screen.dart'; // Added import
import 'read_summary_screen.dart';

class BookTile extends StatelessWidget {
  final Book book;
  final VoidCallback? onTap;
  final double? tileWidth; // Dodat parametar za širinu pločice

  const BookTile({
    super.key,
    required this.book,
    this.onTap,
    this.tileWidth, // Inicijalizuj parametar
  });

  @override
  Widget build(BuildContext context) {
    // Koristi prosleđenu širinu ako postoji, inače koristi podrazumevanu vrednost
    final double currentTileWidth = tileWidth ??
        (MediaQuery.of(context).size.width - 32 - 16) / 2.5; // Fallback širina

    // Izračunaj visinu slike i ukupnu visinu pločice na osnovu odnosa 2:3
    final double imageHeight =
        currentTileWidth * (3.0 / 2.0); // Slika zauzima punu širinu pločice
    const double textAndSpacingHeight =
        35.0; // Procenjena visina za naslov (2 reda) i razmak
    final double totalTileHeight = imageHeight + textAndSpacingHeight;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: currentTileWidth, // Koristi izračunatu ili prosleđenu širinu
        height: totalTileHeight, // Koristi izračunatu visinu
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: currentTileWidth, // Slika zauzima celu širinu pločice
              height: imageHeight,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                    4.0), // Slightly rounded corners for the image
                child: book.coverImageUrl.isNotEmpty
                    ? Image.network(
                        book.coverImageUrl,
                        width: currentTileWidth,
                        height: imageHeight,
                        fit: BoxFit
                            .cover, // Cover the area, cropping if necessary
                        loadingBuilder: (BuildContext context, Widget child,
                            ImageChunkEvent? loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              strokeWidth: 2.0,
                              color: Colors.white70,
                            ),
                          );
                        },
                        errorBuilder: (BuildContext context, Object exception,
                            StackTrace? stackTrace) {
                          return Container(
                            width: currentTileWidth,
                            height: imageHeight,
                            decoration: BoxDecoration(
                              color: Colors.grey[800],
                              borderRadius: BorderRadius.circular(4.0),
                            ),
                            child: const Icon(Icons.broken_image_outlined,
                                color: Colors.white54, size: 30),
                          );
                        },
                      )
                    : Container(
                        // Placeholder if no image URL
                        width: currentTileWidth,
                        height: imageHeight,
                        decoration: BoxDecoration(
                          color: Colors.grey[800],
                          borderRadius: BorderRadius.circular(4.0),
                        ),
                        child: const Icon(Icons.book_outlined,
                            color: Colors.white54, size: 30),
                      ),
              ),
            ),
            const SizedBox(height: 4), // Manji razmak između slike i naslova
            SizedBox(
              width:
                  currentTileWidth - 10, // Malo uvučen tekst u odnosu na sliku
              child: Text(
                book.title, // Prikaži naslov knjige
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12, // Font size for the title
                ),
                textAlign: TextAlign.center, // Center the title text
                maxLines: 2, // Allow up to two lines for the title
                overflow:
                    TextOverflow.ellipsis, // Add ellipsis if text overflows
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeDetailsScreen extends StatelessWidget {
  final Book book;
  const HomeDetailsScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    // Predefined category icons (can be expanded or moved to a utility)
    final Map<String, IconData> categoryIcons = {
      'Psychology': Icons.psychology,
      'Management & Leadership': Icons.business_center,
      'Career & Success': Icons.trending_up,
      'Philosophy': Icons.auto_stories,
      'Politics': Icons.account_balance,
      'Productivity': Icons.timer,
      'Motivation': Icons.lightbulb,
      'Communication': Icons.chat,
      'Self-Help': Icons.self_improvement,
      'Family': Icons.family_restroom,
      'Happiness': Icons.sentiment_very_satisfied,
      'Spiritual Growth': Icons.spa,
      'Health & Wellness': Icons.favorite,
      'Relationships': Icons.people,
      'Faith': Icons.church,
      'Prayer': Icons.volunteer_activism,
      'Bible Study': Icons.menu_book,
      'Forgiveness': Icons.healing,
      'Purpose': Icons.my_location,
      'Hope': Icons.wb_sunny,
      'Wisdom': Icons.lightbulb_outline,
      'Parenting': Icons.child_care,
      'Youth': Icons.school,
      'Marriage': Icons.favorite_border,
      'Peace': Icons.nature_people,
      'Kindness': Icons.emoji_people,
      'Gratitude': Icons.thumb_up,
      'Courage': Icons.shield,
      'Leadership': Icons.flag,
      'Community': Icons.location_city,
    };

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 20, vertical: 0), // Remove vertical padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Book cover
              const SizedBox(height: 16), // Add a small space at the top
              Center(
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: book.coverImageUrl.isNotEmpty
                          ? Image.network(
                              book.coverImageUrl,
                              width: 180,
                              height: 240,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 180,
                              height: 240,
                              color: Colors.grey[900],
                              child: const Icon(Icons.book,
                                  color: Colors.white, size: 60),
                            ),
                    ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Material(
                        color: Colors.deepPurpleAccent,
                        shape: const CircleBorder(),
                        elevation: 4,
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    ReadSummaryScreen(book: book),
                              ),
                            );
                          },
                          child: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(Icons.play_arrow_rounded,
                                color: Colors.white, size: 28),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Book title
              Text(
                book.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              // Author
              Text(
                book.author,
                style: TextStyle(
                  color: Colors.grey[400],
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 12),
              // Chapter count and estimated reading time
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.menu_book,
                      color: Colors.deepPurpleAccent, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    'Chapters: ${book.chapterCount ?? '-'}',
                    style: TextStyle(color: Colors.grey[300], fontSize: 15),
                  ),
                  const SizedBox(width: 18),
                  const Icon(Icons.access_time,
                      color: Colors.deepPurpleAccent, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    'Estimated: ${book.estimatedReadingTime ?? '-'} min',
                    style: TextStyle(color: Colors.grey[300], fontSize: 15),
                  ),
                ],
              ),
              const SizedBox(height: 20), // Existing space before genres

              // Genres Section
              if (book.genres.isNotEmpty) ...[
                // Align and Text widget for "Genres" title removed
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: book.genres.map((genre) {
                      IconData genreIcon = categoryIcons[genre] ??
                          Icons.label_outline; // Default icon if not found

                      // Add some spacing between chips if it's not the first chip
                      Widget chipWidget = ActionChip(
                        avatar: Icon(genreIcon,
                            color: Colors.white.withOpacity(0.8), size: 18),
                        label: Text(genre,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 13)),
                        backgroundColor:
                            const Color(0xFF2A3441), // Dark chip background
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (newContext) => BlocProvider.value(
                                value: BlocProvider.of<GetBooksBloc>(
                                    context), // Get bloc from HomeDetailsScreen's context
                                child: CategoryDetailsScreen(
                                  categoryName: genre,
                                  categoryIcon: genreIcon,
                                ),
                              ),
                            ), // Closes MaterialPageRoute
                          ); // Closes Navigator.push
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          side: BorderSide(
                              color: Colors.white
                                  .withOpacity(0.2)), // Subtle border
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10.0, vertical: 6.0),
                      );

                      // Add spacing before each chip except the first one
                      if (book.genres.indexOf(genre) > 0) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 8.0),
                          child: chipWidget,
                        );
                      }
                      return chipWidget;
                    }).toList(),
                  ),
                ),
                const SizedBox(
                    height:
                        12), // Adjusted spacing before description for minimal separation
              ],

              // Description
              if (book.description.isNotEmpty)
                Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start, // Ensure left alignment
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "What's it about?",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      book.description,
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 16),
                    if (book.aboutAuthor != null &&
                        book.aboutAuthor!.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'About ${book.author}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            book.aboutAuthor!,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: Colors.white70),
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
