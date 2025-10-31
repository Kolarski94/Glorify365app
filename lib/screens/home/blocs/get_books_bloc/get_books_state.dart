part of 'get_books_bloc.dart';

sealed class GetBooksState extends Equatable {
  const GetBooksState();

  @override
  List<Object> get props => [];
}

final class GetBooksInitial extends GetBooksState {}

final class GetBooksLoading extends GetBooksState {}

final class GetBooksFailure extends GetBooksState {}

final class GetBooksSuccess extends GetBooksState {
  final List<Book> books;

  const GetBooksSuccess(this.books);

  @override
  List<Object> get props => [books];
}
