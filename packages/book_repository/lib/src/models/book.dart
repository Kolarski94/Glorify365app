import 'package:book_repository/src/entities/book_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  final String bookId;
  final String title;
  final String author;
  final String description;
  final String coverImageUrl;
  final List<String> summary;
  final String? audioUrl;
  final int? chapterCount;
  final int? estimatedReadingTime;
  final List<String> genres;
  final String? aboutAuthor;
  final List<String>? chapterTitles; // Added chapterTitles
  final String? podcastUrl; // Added podcast URL
  final String? lectureUrl; // Added lecture URL
  final String? amazonUrl; // Added Amazon URL

  Book({
    required this.bookId,
    required this.title,
    required this.author,
    required this.description,
    required this.coverImageUrl,
    required this.summary,
    this.audioUrl,
    this.chapterCount,
    this.estimatedReadingTime,
    required this.genres,
    this.aboutAuthor,
    this.chapterTitles, // Added chapterTitles to constructor
    this.podcastUrl, // Added podcast URL to constructor
    this.lectureUrl, // Added lecture URL to constructor
    this.amazonUrl, // Added Amazon URL to constructor
  });

  BookEntity toEntity() {
    return BookEntity(
      bookId: bookId,
      title: title,
      author: author,
      description: description,
      coverImageUrl: coverImageUrl,
      summary: summary,
      audioUrl: audioUrl,
      chapterCount: chapterCount,
      estimatedReadingTime: estimatedReadingTime,
      genres: genres,
      aboutAuthor: aboutAuthor,
      chapterTitles: chapterTitles, // Pass chapterTitles to entity
      podcastUrl: podcastUrl, // Pass podcast URL to entity
      lectureUrl: lectureUrl, // Pass lecture URL to entity
      amazonUrl: amazonUrl, // Pass Amazon URL to entity
    );
  }

  static Book fromEntity(BookEntity entity) {
    return Book(
      bookId: entity.bookId,
      title: entity.title,
      author: entity.author,
      description: entity.description,
      coverImageUrl: entity.coverImageUrl,
      summary: entity.summary,
      audioUrl: entity.audioUrl,
      chapterCount: entity.chapterCount,
      estimatedReadingTime: entity.estimatedReadingTime,
      genres: entity.genres,
      aboutAuthor: entity.aboutAuthor,
      chapterTitles: entity.chapterTitles, // Get chapterTitles from entity
      podcastUrl: entity.podcastUrl, // Get podcast URL from entity
      lectureUrl: entity.lectureUrl, // Get lecture URL from entity
      amazonUrl: entity.amazonUrl, // Get Amazon URL from entity
    );
  }

  static Book fromSnapshot(DocumentSnapshot snap) {
    final data = snap.data() as Map<String, dynamic>;

    List<String> summaryList = [];
    final summaryData = data['summary'];
    if (summaryData is String) {
      summaryList = [summaryData];
    } else if (summaryData is List) {
      summaryList =
          List<String>.from(summaryData.map((item) => item.toString()));
    }

    return Book(
      bookId: data['bookId'] ?? snap.id,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      description: data['description'] ?? '',
      coverImageUrl: data['coverImageUrl'] ?? '',
      summary: summaryList,
      audioUrl: data['audioUrl'],
      chapterCount: data['chapterCount'],
      estimatedReadingTime: data['estimatedReadingTime'],
      genres: data['genres'] != null ? List<String>.from(data['genres']) : [],
      aboutAuthor: data['aboutAuthor'],
      chapterTitles: data['chapterTitles'] != null
          ? List<String>.from(data['chapterTitles'])
          : null, // Get chapterTitles from snapshot
      podcastUrl: data['podcastUrl'], // Get podcast URL from snapshot
      lectureUrl: data['lectureUrl'], // Get lecture URL from snapshot
      amazonUrl: data['amazonUrl'], // Get Amazon URL from snapshot
    );
  }

  Book copyWith({
    String? bookId,
    String? title,
    String? author,
    String? description,
    String? coverImageUrl,
    List<String>? summary,
    String? audioUrl,
    int? chapterCount,
    int? estimatedReadingTime,
    List<String>? genres,
    String? aboutAuthor,
    List<String>? chapterTitles, // Added chapterTitles to copyWith
    String? podcastUrl, // Added podcast URL to copyWith
    String? lectureUrl, // Added lecture URL to copyWith
    String? amazonUrl, // Added Amazon URL to copyWith
  }) {
    return Book(
      bookId: bookId ?? this.bookId,
      title: title ?? this.title,
      author: author ?? this.author,
      description: description ?? this.description,
      coverImageUrl: coverImageUrl ?? this.coverImageUrl,
      summary: summary ?? this.summary,
      audioUrl: audioUrl ?? this.audioUrl,
      chapterCount: chapterCount ?? this.chapterCount,
      estimatedReadingTime: estimatedReadingTime ?? this.estimatedReadingTime,
      genres: genres ?? this.genres,
      aboutAuthor: aboutAuthor ?? this.aboutAuthor,
      chapterTitles: chapterTitles ??
          this.chapterTitles, // Added chapterTitles to copyWith
      podcastUrl:
          podcastUrl ?? this.podcastUrl, // Added podcast URL to copyWith
      lectureUrl:
          lectureUrl ?? this.lectureUrl, // Added lecture URL to copyWith
      amazonUrl: amazonUrl ?? this.amazonUrl, // Added Amazon URL to copyWith
    );
  }

  List<Object?> get props => [
        bookId,
        title,
        author,
        description,
        coverImageUrl,
        summary,
        audioUrl,
        chapterCount,
        estimatedReadingTime,
        genres,
        aboutAuthor,
        chapterTitles, // Added chapterTitles to props
        podcastUrl, // Added podcast URL to props
        lectureUrl, // Added lecture URL to props
        amazonUrl, // Added Amazon URL to props
      ];
}
