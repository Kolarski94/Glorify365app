import 'models/models.dart';

abstract class BookRepo {
    Future<List<Book>> getBooks();
    Future<void> addBookImpression(String bookId, String impression);
    Future<String> getBookAudioUrl(String bookId);
}