part of 'tracking_bloc.dart';

sealed class TrackingEvent extends Equatable {
  const TrackingEvent();

  @override
  List<Object?> get props => [];
}

/// Load (or reload) the logged-in user's borrowed books.
class BorrowedBooksRequested extends TrackingEvent {
  const BorrowedBooksRequested();
}
