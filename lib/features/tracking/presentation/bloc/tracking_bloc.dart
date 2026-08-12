import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import 'package:library_app/core/usecase/usecase.dart';
import 'package:library_app/features/tracking/domain/entities/issued_book_entity.dart';
import 'package:library_app/features/tracking/domain/usecases/get_borrowed_books_usecase.dart';

part 'tracking_event.dart';
part 'tracking_state.dart';

class TrackingBloc extends Bloc<TrackingEvent, TrackingState> {
  final GetBorrowedBooksUseCase _getBorrowedBooksUseCase;

  TrackingBloc({required GetBorrowedBooksUseCase getBorrowedBooksUseCase})
      : _getBorrowedBooksUseCase = getBorrowedBooksUseCase,
        super(const TrackingState()) {
    on<BorrowedBooksRequested>(_onBorrowedBooksRequested);
  }

  Future<void> _onBorrowedBooksRequested(
    BorrowedBooksRequested event,
    Emitter<TrackingState> emit,
  ) async {
    emit(state.copyWith(status: TrackingStatus.loading));
    final result = await _getBorrowedBooksUseCase(const NoParams());
    result.when(
      success: (books) =>
          emit(state.copyWith(status: TrackingStatus.success, borrowedBooks: books)),
      failure: (f) =>
          emit(state.copyWith(status: TrackingStatus.failure, errorMessage: f.message)),
    );
  }
}
