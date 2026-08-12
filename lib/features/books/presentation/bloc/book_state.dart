part of 'book_bloc.dart';

enum BookStatus { initial, loading, success, failure }

class BookState extends Equatable {
  final BookStatus status;
  final List<BookEntity> books;
  final String query;

  /// IDs with an issue/return request currently in flight — lets the UI
  /// show a per-row spinner without blocking the whole list.
  final Set<int> inFlightIds;

  /// One-shot action feedback consumed by a BlocListener (SnackBar), then
  /// cleared. Kept separate from [status] so it doesn't trigger a rebuild.
  final String? actionMessage;
  final bool actionSuccess;

  const BookState({
    this.status = BookStatus.initial,
    this.books = const [],
    this.query = '',
    this.inFlightIds = const {},
    this.actionMessage,
    this.actionSuccess = false,
  });

  BookState copyWith({
    BookStatus? status,
    List<BookEntity>? books,
    String? query,
    Set<int>? inFlightIds,
    String? actionMessage,
    bool? actionSuccess,
    bool clearActionMessage = false,
  }) {
    return BookState(
      status: status ?? this.status,
      books: books ?? this.books,
      query: query ?? this.query,
      inFlightIds: inFlightIds ?? this.inFlightIds,
      actionMessage: clearActionMessage ? null : (actionMessage ?? this.actionMessage),
      actionSuccess: actionSuccess ?? this.actionSuccess,
    );
  }

  @override
  List<Object?> get props => [status, books, query, inFlightIds, actionMessage, actionSuccess];
}
