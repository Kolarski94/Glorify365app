part of 'get_books_bloc.dart';

sealed class GetBooksEvent extends Equatable {
  const GetBooksEvent();

  @override
  List<Object> get props => [];
}

class FetchBooks extends GetBooksEvent {}
