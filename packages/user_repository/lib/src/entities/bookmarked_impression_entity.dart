import 'package:cloud_firestore/cloud_firestore.dart';

class BookmarkedImpressionEntity {
  final String bookId;
  final int chapterIndex;
  final int impressionIndexInChapter;
  final String impressionTextPreview;
  final Timestamp timestamp;

  BookmarkedImpressionEntity({
    required this.bookId,
    required this.chapterIndex,
    required this.impressionIndexInChapter,
    required this.impressionTextPreview,
    required this.timestamp,
  });

  Map<String, Object?> toDocument() {
    return {
      'bookId': bookId,
      'chapterIndex': chapterIndex,
      'impressionIndexInChapter': impressionIndexInChapter,
      'impressionTextPreview': impressionTextPreview,
      'timestamp': timestamp,
    };
  }

  static BookmarkedImpressionEntity fromDocument(Map<String, dynamic> doc) {
    return BookmarkedImpressionEntity(
      bookId: doc['bookId'] as String,
      chapterIndex: doc['chapterIndex'] as int,
      impressionIndexInChapter: doc['impressionIndexInChapter'] as int,
      impressionTextPreview: doc['impressionTextPreview'] as String,
      timestamp: doc['timestamp'] as Timestamp,
    );
  }
}
