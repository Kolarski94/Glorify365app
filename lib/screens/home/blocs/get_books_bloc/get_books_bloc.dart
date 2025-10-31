import 'package:book_repository/book_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'get_books_event.dart';
part 'get_books_state.dart';

class GetBooksBloc extends Bloc<GetBooksEvent, GetBooksState> {
  final BookRepo _bookRepository;

  GetBooksBloc(this._bookRepository) : super(GetBooksInitial()) {
    on<FetchBooks>((event, emit) async {
      emit(GetBooksLoading());
      try {
        List<Book> books = await _bookRepository.getBooks();
        emit(GetBooksSuccess(books));
      } catch (e) {
        emit(GetBooksFailure());
      }
    });
  }
}
