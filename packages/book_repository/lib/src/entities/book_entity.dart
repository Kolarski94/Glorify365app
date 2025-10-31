class BookEntity {
  String bookId;
  String title;
  String author;
  String description;
  String coverImageUrl;
  List<String> summary;
  String? audioUrl;
  int? chapterCount;
  int? estimatedReadingTime;
  List<String> genres;
  String? aboutAuthor;
  List<String>? chapterTitles; // Added chapterTitles
  String? podcastUrl; // Added podcast URL
  String? lectureUrl; // Added lecture URL
  String? amazonUrl; // Added Amazon URL

  BookEntity({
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

  Map<String, Object?> toDocument() {
    return {
      'bookId': bookId,
      'title': title,
      'author': author,
      'description': description,
      'coverImageUrl': coverImageUrl,
      'summary': summary,
      'audioUrl': audioUrl,
      'chapterCount': chapterCount,
      'estimatedReadingTime': estimatedReadingTime,
      'genres': genres,
      'aboutAuthor': aboutAuthor,
      'chapterTitles': chapterTitles, // Added chapterTitles to document
      'podcastUrl': podcastUrl, // Added podcast URL to document
      'lectureUrl': lectureUrl, // Added lecture URL to document
      'amazonUrl': amazonUrl, // Added Amazon URL to document
    };
  }

  static BookEntity fromDocument(Map<String, dynamic> doc) {
    return BookEntity(
      bookId: doc['bookId'],
      title: doc['title'],
      author: doc['author'],
      description: doc['description'],
      coverImageUrl: doc['coverImageUrl'],
      summary: doc['summary'] != null ? List<String>.from(doc['summary']) : [],
      audioUrl: doc['audioUrl'],
      chapterCount: doc['chapterCount'],
      estimatedReadingTime: doc['estimatedReadingTime'],
      genres: doc['genres'] != null ? List<String>.from(doc['genres']) : [],
      aboutAuthor: doc['aboutAuthor'],
      chapterTitles: doc['chapterTitles'] != null
          ? List<String>.from(doc['chapterTitles'])
          : null, // Added chapterTitles from document
      podcastUrl: doc['podcastUrl'], // Added podcast URL from document
      lectureUrl: doc['lectureUrl'], // Added lecture URL from document
      amazonUrl: doc['amazonUrl'], // Added Amazon URL from document
    );
  }
}
