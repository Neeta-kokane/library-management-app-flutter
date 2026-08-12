part of 'book_bloc.dart';

sealed class BookEvent extends Equatable {
  const BookEvent();

  @override
  List<Object?> get props => [];
}

class BooksSearched extends BookEvent {
  final String query;
  const BooksSearched(this.query);

  @override
  List<Object?> get props => [query];
}

class BookIssueRequested extends BookEvent {
  final BookEntity book;
  const BookIssueRequested(this.book);

  @override
  List<Object?> get props => [book.id];
}

class BookReturnRequested extends BookEvent {
  final int bookId;
  const BookReturnRequested(this.bookId);

  @override
  List<Object?> get props => [bookId];
}
