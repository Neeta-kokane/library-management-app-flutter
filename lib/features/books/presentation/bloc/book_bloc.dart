import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:library_app/features/books/domain/entities/book_entity.dart';
import 'package:library_app/features/books/domain/usecases/issue_book_usecase.dart';
import 'package:library_app/features/books/domain/usecases/return_book_usecase.dart';
import 'package:library_app/features/books/domain/usecases/search_books_usecase.dart';

part 'book_event.dart';
part 'book_state.dart';

/// Owns the catalog list plus issue/return actions. After a successful
/// issue/return it re-runs the last search so available_copies stays
/// in sync with the server. The dashboard (TrackingBloc) is refreshed
/// separately by the screen listening to this bloc.
class BookBloc extends Bloc<BookEvent, BookState> {
  final SearchBooksUseCase _searchBooksUseCase;
  final IssueBookUseCase _issueBookUseCase;
  final ReturnBookUseCase _returnBookUseCase;

  BookBloc({
    required SearchBooksUseCase searchBooksUseCase,
    required IssueBookUseCase issueBookUseCase,
    required ReturnBookUseCase returnBookUseCase,
  })  : _searchBooksUseCase = searchBooksUseCase,
        _issueBookUseCase = issueBookUseCase,
        _returnBookUseCase = returnBookUseCase,
        super(const BookState()) {
    on<BooksSearched>(_onBooksSearched);
    on<BookIssueRequested>(_onIssueRequested);
    on<BookReturnRequested>(_onReturnRequested);
  }

  Future<void> _onBooksSearched(BooksSearched event, Emitter<BookState> emit) async {
    emit(state.copyWith(status: BookStatus.loading, query: event.query));
    final result = await _searchBooksUseCase(SearchBooksParams(event.query));
    result.when(
      success: (books) => emit(state.copyWith(status: BookStatus.success, books: books)),
      failure: (f) => emit(state.copyWith(
        status: BookStatus.failure,
        actionMessage: f.message,
        actionSuccess: false,
      )),
    );
  }

  Future<void> _onIssueRequested(BookIssueRequested event, Emitter<BookState> emit) async {
    emit(state.copyWith(inFlightIds: {...state.inFlightIds, event.book.id}));
    final result = await _issueBookUseCase(IssueBookParams(event.book));

    final remaining = {...state.inFlightIds}..remove(event.book.id);
    result.when(
      success: (issued) {
        emit(state.copyWith(
          inFlightIds: remaining,
          actionMessage: '"${issued.bookTitle}" issued successfully',
          actionSuccess: true,
        ));
        add(BooksSearched(state.query)); // refresh availability
      },
      failure: (f) => emit(state.copyWith(
        inFlightIds: remaining,
        actionMessage: f.message, // e.g. "Not Available"
        actionSuccess: false,
      )),
    );
  }

  Future<void> _onReturnRequested(BookReturnRequested event, Emitter<BookState> emit) async {
    emit(state.copyWith(inFlightIds: {...state.inFlightIds, event.bookId}));
    final result = await _returnBookUseCase(ReturnBookParams(event.bookId));

    final remaining = {...state.inFlightIds}..remove(event.bookId);
    result.when(
      success: (_) {
        emit(state.copyWith(
          inFlightIds: remaining,
          actionMessage: 'Book returned successfully',
          actionSuccess: true,
        ));
        add(BooksSearched(state.query));
      },
      failure: (f) => emit(state.copyWith(
        inFlightIds: remaining,
        actionMessage: f.message,
        actionSuccess: false,
      )),
    );
  }
}
