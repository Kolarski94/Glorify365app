import 'package:cloud_functions/cloud_functions.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminFunctionsService {
  final FirebaseFunctions _functions;
  final FirebaseFirestore _db;
  static final RegExp _urlRegex = RegExp(r'^(https?:)\/\/');

  /// region defaults to 'us-central1' which is the default deploy region
  /// for Firebase Functions when not explicitly set in code. Adjust if your
  /// backend is deployed elsewhere (e.g., 'europe-west1').
  AdminFunctionsService({
    FirebaseFunctions? functions,
    FirebaseFirestore? firestore,
    String region = 'us-central1',
  })  : _functions = functions ?? FirebaseFunctions.instanceFor(region: region),
        _db = firestore ?? FirebaseFirestore.instance;

  Future<String> upsertBook(Map<String, dynamic> payload) async {
    try {
      // Backend validation before calling cloud function
      final normalized = _normalizePayload(payload);
      _validatePayload(normalized);

      final res = await _functions.httpsCallable('upsertBook').call(normalized);
      final data = (res.data as Map?) ?? {};
      return (data['bookId'] as String?) ??
          normalized['bookId'] as String? ??
          '';
    } on FirebaseFunctionsException catch (e) {
      // Fallback for region mismatch, unavailable/internal errors,
      // or when Functions are not enabled on the current plan.
      if (e.code == 'unavailable' ||
          e.code == 'internal' ||
          e.code == 'failed-precondition' ||
          e.code == 'not-found') {
        return await _upsertDirect(payload);
      }
      rethrow;
    } catch (_) {
      // As a safety net, try direct write with validated payload.
      final normalized = _normalizePayload(payload);
      _validatePayload(normalized);
      return await _upsertDirect(normalized);
    }
  }

  Future<void> deleteBook(String bookId) async {
    try {
      await _functions.httpsCallable('deleteBook').call({'bookId': bookId});
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'unavailable' ||
          e.code == 'internal' ||
          e.code == 'failed-precondition' ||
          e.code == 'not-found') {
        await _deleteDirect(bookId);
        return;
      }
      rethrow;
    } catch (_) {
      await _deleteDirect(bookId);
    }
    return; // Optional return statement for delete if needed
  }

  Future<String> _upsertDirect(Map<String, dynamic> payload) async {
    String bookId = (payload['bookId'] ?? '').toString();
    if (bookId.isEmpty) {
      bookId = _db.collection('books').doc().id; // generate like Firestore
    }

    final data = <String, dynamic>{
      'bookId': bookId,
      'title': payload['title'],
      'author': payload['author'] ?? '',
      'description': payload['description'] ?? '',
      'coverImageUrl': payload['coverImageUrl'] ?? '',
      'genres': (payload['genres'] is List)
          ? List<String>.from(payload['genres'] as List)
          : <String>[],
      'summary': (payload['summary'] is List)
          ? List<String>.from(payload['summary'] as List)
          : <String>[],
      'audioUrl': payload['audioUrl'],
      'impressions': payload['impressions'],
      'chapterCount': payload['chapterCount'],
      'estimatedReadingTime': payload['estimatedReadingTime'],
      'aboutAuthor': payload['aboutAuthor'],
      'chapterTitles': (payload['chapterTitles'] is List)
          ? List<String>.from(payload['chapterTitles'] as List)
          : null,
      'podcastUrl': payload['podcastUrl'],
      'lectureUrl': payload['lectureUrl'],
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await _db
        .collection('books')
        .doc(bookId)
        .set(data, SetOptions(merge: true));

    // Best-effort audit log; ignore failures.
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      await _db.collection('audit_logs').add({
        'type': 'UPSERT_BOOK',
        'bookId': bookId,
        'adminUid': uid,
        'ts': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
    return bookId;
  }

  Future<void> _deleteDirect(String bookId) async {
    await _db.collection('books').doc(bookId).delete();
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      await _db.collection('audit_logs').add({
        'type': 'DELETE_BOOK',
        'bookId': bookId,
        'adminUid': uid,
        'ts': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  // --- Validation and normalization helpers ---
  Map<String, dynamic> _normalizePayload(Map<String, dynamic> payload) {
    String trimStr(dynamic v) =>
        (v is String) ? v.trim() : (v?.toString() ?? '').trim();
    List<String> toList(dynamic v) {
      if (v == null) return <String>[];
      if (v is List) {
        return v
            .map((e) => trimStr(e))
            .where((e) => e.isNotEmpty)
            .toList(growable: false);
      }
      return <String>[];
    }

    int? toInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is String) return int.tryParse(v.trim());
      return null;
    }

    final normalized = <String, dynamic>{
      if ((payload['bookId'] ?? '').toString().trim().isNotEmpty)
        'bookId': trimStr(payload['bookId']),
      'title': trimStr(payload['title']),
      'author': trimStr(payload['author']),
      'description': trimStr(payload['description']),
      'coverImageUrl': trimStr(payload['coverImageUrl']),
      'genres': toList(payload['genres']),
      'summary': toList(payload['summary']),
      'audioUrl': trimStr(payload['audioUrl']).isEmpty
          ? null
          : trimStr(payload['audioUrl']),
      'impressions': (payload['impressions'] == null)
          ? null
          : toList(payload['impressions']),
      'chapterCount': toInt(payload['chapterCount']),
      'estimatedReadingTime': toInt(payload['estimatedReadingTime']),
      'aboutAuthor': trimStr(payload['aboutAuthor']).isEmpty
          ? null
          : trimStr(payload['aboutAuthor']),
      'chapterTitles': (payload['chapterTitles'] == null)
          ? null
          : toList(payload['chapterTitles']),
      'podcastUrl': trimStr(payload['podcastUrl']).isEmpty
          ? null
          : trimStr(payload['podcastUrl']),
      'lectureUrl': trimStr(payload['lectureUrl']).isEmpty
          ? null
          : trimStr(payload['lectureUrl']),
    };

    return normalized;
  }

  void _validatePayload(Map<String, dynamic> payload) {
    final title = (payload['title'] ?? '').toString().trim();
    if (title.isEmpty) {
      throw ArgumentError('Title is required');
    }

    String? urlOrNull(String? v) {
      if (v == null || v.trim().isEmpty) return null;
      return _urlRegex.hasMatch(v) ? null : 'Invalid URL';
    }

    final coverErr = urlOrNull((payload['coverImageUrl'] ?? '').toString());
    if (coverErr != null) throw ArgumentError('Cover Image URL: $coverErr');

    final audioErr = urlOrNull((payload['audioUrl'] ?? '') as String?);
    if (audioErr != null) throw ArgumentError('Audio URL: $audioErr');

    final podcastErr = urlOrNull((payload['podcastUrl'] ?? '') as String?);
    if (podcastErr != null) throw ArgumentError('Podcast URL: $podcastErr');

    final lectureErr = urlOrNull((payload['lectureUrl'] ?? '') as String?);
    if (lectureErr != null) throw ArgumentError('Lecture URL: $lectureErr');

    int? checkNonNegative(dynamic v, String name) {
      if (v == null) return null;
      if (v is! int) throw ArgumentError('$name must be a number');
      if (v < 0) throw ArgumentError('$name cannot be negative');
      return v;
    }

    checkNonNegative(payload['chapterCount'], 'Chapter Count');
    checkNonNegative(payload['estimatedReadingTime'], 'Estimated Reading Time');
  }
}
