part of 'tracking_bloc.dart';

enum TrackingStatus { initial, loading, success, failure }

class TrackingState extends Equatable {
  final TrackingStatus status;
  final List<IssuedBookEntity> borrowedBooks;
  final String? errorMessage;

  const TrackingState({
    this.status = TrackingStatus.initial,
    this.borrowedBooks = const [],
    this.errorMessage,
  });

  TrackingState copyWith({
    TrackingStatus? status,
    List<IssuedBookEntity>? borrowedBooks,
    String? errorMessage,
  }) {
    return TrackingState(
      status: status ?? this.status,
      borrowedBooks: borrowedBooks ?? this.borrowedBooks,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, borrowedBooks, errorMessage];
}
